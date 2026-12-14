
#!/usr/bin/env bash

set -Eeuo pipefail

# ==========================================
# AUTO PR 2.0
# ==========================================

BASE_BRANCH="main"
MAX_RETRIES=5
RETRY_DELAY=5
REPORT_DIR="reports"
DATE_ID="$(date +"%Y%m%d_%H%M%S")_$$"

SUCCESS=0
FAILURES=0

mkdir -p "$REPORT_DIR"

REPORT="$REPORT_DIR/pr_report_${DATE_ID}.csv"

echo '"timestamp","branch","pr_number","status","message"' > "$REPORT"

# ------------------------------------------
# Funções auxiliares
# ------------------------------------------

timestamp() {
    date +"%Y-%m-%d %H:%M:%S"
}

csv_log() {
    local branch="$1"
    local pr="$2"
    local status="$3"
    local message="$4"

    message="${message//\"/\"\"}"

    printf '"%s","%s","%s","%s","%s"\n' \
        "$(timestamp)" "$branch" "$pr" "$status" "$message" \
        >> "$REPORT"
}

retry() {
    local attempt=1

    until "$@"; do
        if (( attempt >= MAX_RETRIES )); then
            echo "Falhou após $MAX_RETRIES tentativas: $*"
            return 1
        fi

        echo "Tentativa $attempt/$MAX_RETRIES falhou."
        echo "Nova tentativa em ${RETRY_DELAY}s..."

        sleep "$RETRY_DELAY"
        ((attempt+=1))
    done
}

check_dependencies() {
    for command in git gh; do
        if ! command -v "$command" >/dev/null 2>&1; then
            echo "Erro: $command não está instalado."
            exit 1
        fi
    done

    gh auth status >/dev/null 2>&1 || {
        echo "Erro: não estás autenticado no GitHub."
        exit 1
    }

    git rev-parse --is-inside-work-tree >/dev/null 2>&1 || {
        echo "Executa o script dentro do repositório Git."
        exit 1
    }

    if [[ -n "$(git status --porcelain)" ]]; then
        echo "Erro: existem alterações por guardar."
        echo "Guarda ou organiza essas alterações antes de continuar."
        exit 1
    fi

    REPO_OWNER="$(gh repo view --json owner --jq '.owner.login')"

    if [[ -z "$REPO_OWNER" ]]; then
        echo "Não foi possível identificar o proprietário do repositório."
        exit 1
    fi
}

prepare_main() {
    git checkout "$BASE_BRANCH"
    retry git pull --ff-only origin "$BASE_BRANCH"
}

# ------------------------------------------
# Localizar PR existente
# ------------------------------------------

find_pr() {
    local branch="$1"

    gh pr list \
        --state all \
        --head "$REPO_OWNER:$branch" \
        --json number,state \
        --jq '.[0] | if . == null then "" else "\(.number)|\(.state)" end'
}

# ------------------------------------------
# Criar ou recuperar uma Pull Request
# ------------------------------------------

process_branch() {
    local branch="$1"
    local pr_data=""
    local pr_number=""
    local pr_state=""
    local attempt=1

    echo
    echo "A processar branch: $branch"

    # Enviar branch para GitHub
    if ! retry git push -u origin "$branch"; then
        csv_log "$branch" "" "FAILED" "Falha ao enviar branch"
        return 1
    fi

    # Verificar se já existe uma PR
    while (( attempt <= MAX_RETRIES )); do

        if pr_data="$(find_pr "$branch")"; then
            if [[ -n "$pr_data" ]]; then
                break
            fi
        else
            echo "Não foi possível consultar as PRs."
        fi

        # Criar PR se ainda não existir
        echo "A criar/verificar Pull Request..."

        gh pr create \
            --title "PR Automático - $branch" \
            --body "Pull Request criada automaticamente pelo auto_pr.sh 2.0." \
            --base "$BASE_BRANCH" \
            --head "$branch" || true

        sleep "$RETRY_DELAY"
        ((attempt+=1))
    done

    # Consultar novamente a PR
    pr_data="$(find_pr "$branch")" || return 1

    if [[ -z "$pr_data" ]]; then
        csv_log "$branch" "" "FAILED" "Não foi possível criar ou localizar PR"
        return 1
    fi

    IFS='|' read -r pr_number pr_state <<< "$pr_data"

    echo "Pull Request: #$pr_number"
    echo "Estado: $pr_state"

    if [[ "$pr_state" == "MERGED" ]]; then
        echo "Esta PR já estava integrada."
        csv_log "$branch" "$pr_number" "MERGED" "PR já integrada anteriormente"
        return 0
    fi

    if [[ "$pr_state" != "OPEN" ]]; then
        echo "A PR não está aberta. É necessária verificação manual."
        csv_log "$branch" "$pr_number" "FAILED" "PR fechada sem merge"
        return 1
    fi

    # Integrar PR
    echo "A integrar PR #$pr_number..."

    retry gh pr merge "$pr_number" --merge --delete-branch || true

    # Confirmar que foi realmente integrada
    local final_state=""

    for attempt in 1 2 3 4 5; do
        final_state="$(gh pr view "$pr_number" --json state --jq '.state' 2>/dev/null || true)"

        if [[ "$final_state" == "MERGED" ]]; then
            break
        fi

        sleep "$RETRY_DELAY"
    done

    if [[ "$final_state" != "MERGED" ]]; then
        csv_log "$branch" "$pr_number" "FAILED" "Merge não confirmado"
        return 1
    fi

    echo "PR #$pr_number integrada com sucesso!"

    csv_log "$branch" "$pr_number" "MERGED" "Integração concluída"

    return 0
}

# ------------------------------------------
# Recuperação de branches pendentes
# ------------------------------------------

recover_branches() {
    echo
    echo "=========================================="
    echo "       RECUPERAÇÃO DE BRANCHES"
    echo "=========================================="

    retry git fetch origin

    mapfile -t branches < <(
        {
            git for-each-ref --format='%(refname:short)' refs/heads/pr-auto-
            git for-each-ref --format='%(refname:short)' refs/remotes/origin/pr-auto- |
                sed 's#^origin/##'
        } | sort -u
    )

    if (( ${#branches[@]} == 0 )); then
        echo "Não foram encontradas branches pendentes."
        return 0
    fi

    for branch in "${branches[@]}"; do
        echo
        echo "Recuperação: $branch"

        if git show-ref --verify --quiet "refs/heads/$branch"; then
            git checkout "$branch"
        else
            git checkout -b "$branch" --track "origin/$branch"
        fi

        if process_branch "$branch"; then
            ((SUCCESS+=1))
        else
            ((FAILURES+=1))
        fi

        prepare_main
    done
}

# ------------------------------------------
# Criar novas Pull Requests
# ------------------------------------------

create_prs() {
    local total="$1"
    local i=1
    local branch=""

    while (( i <= total )); do

        echo
        echo "=========================================="
        echo "Pull Request $i de $total"
        echo "=========================================="

        prepare_main

        branch="pr-auto-${DATE_ID}-${i}"

        git checkout -b "$branch"

        echo "Automatização $DATE_ID - PR $i" >> log_prs.txt

        git add log_prs.txt

        if ! git commit -m "chore: atualização automática #$i"; then
            echo "Não foi possível criar o commit."
            git checkout "$BASE_BRANCH"
            ((FAILURES+=1))
            csv_log "$branch" "" "FAILED" "Falha no commit"
            ((i+=1))
            continue
        fi

        if process_branch "$branch"; then
            ((SUCCESS+=1))
        else
            ((FAILURES+=1))
        fi

        prepare_main

        if git show-ref --verify --quiet "refs/heads/$branch"; then
            git branch -D "$branch" 2>/dev/null || true
        fi

        ((i+=1))
    done
}

# ==========================================
# INÍCIO DO PROGRAMA
# ==========================================

echo
echo "=========================================="
echo "           AUTO PR 2.0"
echo "=========================================="

check_dependencies

CURRENT_BRANCH="$(git branch --show-current)"

if [[ "$CURRENT_BRANCH" != "$BASE_BRANCH" ]]; then
    echo "Muda primeiro para a branch $BASE_BRANCH."
    exit 1
fi

prepare_main

if [[ "${1:-}" == "--recover" ]]; then
    recover_branches

elif [[ "${1:-}" =~ ^[0-9]+$ ]] && (( 10#${1} > 0 )); then
    create_prs "$((10#$1))"

else
    echo "Utilização:"
    echo "./auto_pr.sh 10"
    echo "./auto_pr.sh --recover"
    exit 1
fi

# ==========================================
# RELATÓRIO FINAL
# ==========================================

echo
echo "=========================================="
echo "           AUTO PR CONCLUÍDO"
echo "=========================================="
echo "Pull Requests integradas: $SUCCESS"
echo "Falhas: $FAILURES"
echo "Relatório: $REPORT"
echo "=========================================="
