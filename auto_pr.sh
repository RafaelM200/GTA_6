
#!/usr/bin/env bash

set -Eeuo pipefail

# ==========================================
# AUTO PR - GitHub Pull Request Automation
# ==========================================

BASE="main"
MAX_PRS=1024
DELAY=3

# Diretório e relatório
REPORT_DIR="reports"
mkdir -p "$REPORT_DIR"

DATE_ID=$(date +"%Y%m%d_%H%M%S")
REPORT="$REPORT_DIR/pr_report_$DATE_ID.csv"

# Contabilização
SUCCESS=0
FAILED=0
CURRENT_BRANCH=""

# ------------------------------------------
# Funções
# ------------------------------------------

log() {
    echo "[$(date '+%H:%M:%S')] $*"
}

restore_main() {
    if git show-ref --verify --quiet "refs/heads/$BASE"; then
        git checkout "$BASE" >/dev/null 2>&1 || true
    fi
}

on_error() {
    local code=$?
    trap - ERR

    FAILED=$((FAILED + 1))

    log "ERRO: execução interrompida (código $code)."

    if [[ -n "$CURRENT_BRANCH" ]]; then
        echo "Falha,$CURRENT_BRANCH,,Erro $code" >> "$REPORT"
    fi

    restore_main

    log "Relatório guardado em: $REPORT"
    log "Sucessos: $SUCCESS | Falhas: $FAILED"

    exit "$code"
}

trap on_error ERR

# ------------------------------------------
# Verificações iniciais
# ------------------------------------------

if ! command -v git >/dev/null || ! command -v gh >/dev/null; then
    echo "Erro: instala git e github-cli."
    exit 1
fi

if ! gh auth status >/dev/null 2>&1; then
    echo "Erro: inicia sessão com gh auth login."
    exit 1
fi

if ! git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    echo "Erro: não estás dentro de um repositório Git."
    exit 1
fi

if [[ -n "$(git status --porcelain)" ]]; then
    echo "Erro: tens alterações por guardar."
    echo "Guarda ou remove as alterações antes de continuar."
    exit 1
fi

# ------------------------------------------
# Quantidade de PRs
# ------------------------------------------

TOTAL_PRS="${1:-}"

if [[ -z "$TOTAL_PRS" ]]; then
    read -rp "Quantas Pull Requests queres criar? " TOTAL_PRS
fi

if [[ ! "$TOTAL_PRS" =~ ^[0-9]+$ ]] ||
   (( TOTAL_PRS < 1 || TOTAL_PRS > MAX_PRS )); then
    echo "Escolhe um número entre 1 e $MAX_PRS."
    exit 1
fi

# ------------------------------------------
# Preparar repositório
# ------------------------------------------

git checkout "$BASE"
git pull --ff-only origin "$BASE"

echo "PR,Branch,URL,Estado" > "$REPORT"

log "Repositório preparado."
log "Pull Requests a criar: $TOTAL_PRS"
log "Relatório: $REPORT"

# ------------------------------------------
# Ciclo principal
# ------------------------------------------

for ((i=1; i<=TOTAL_PRS; i++)); do

    CURRENT_BRANCH="pr-auto-${DATE_ID}-${i}"

    log "A criar PR $i de $TOTAL_PRS..."

    # Criar branch única
    git checkout -b "$CURRENT_BRANCH"

    # Criar alteração
    echo "Atualização automática $i - $(date -Is)" >> log_prs.txt

    git add log_prs.txt
    git commit -m "chore: atualização automática #$i"

    # Enviar para GitHub
    git push -u origin "$CURRENT_BRANCH"

    # Criar Pull Request
    PR_URL=$(gh pr create \
        --title "PR Automático #$i" \
        --body "Pull Request automática criada pelo auto_pr.sh." \
        --base "$BASE" \
        --head "$CURRENT_BRANCH")

    # Obter número da PR
    PR_NUMBER="${PR_URL##*/}"

    log "PR #$PR_NUMBER criada: $PR_URL"

    # Fazer merge e eliminar branch
    gh pr merge "$PR_NUMBER" --merge --delete-branch

    # Atualizar main
    git checkout "$BASE"
    git pull --ff-only origin "$BASE"

    # Registar sucesso
    SUCCESS=$((SUCCESS + 1))

    echo "$PR_NUMBER,$CURRENT_BRANCH,$PR_URL,Merged" >> "$REPORT"

    CURRENT_BRANCH=""

    log "PR $i integrada com sucesso."

    sleep "$DELAY"

done

# ------------------------------------------
# Resumo final
# ------------------------------------------

echo
echo "=========================================="
echo "           AUTO PR CONCLUÍDO"
echo "=========================================="
echo "Pull Requests previstas: $TOTAL_PRS"
echo "Pull Requests integradas: $SUCCESS"
echo "Falhas: $FAILED"
echo "Relatório: $REPORT"
echo "=========================================="

