#!/usr/bin/env bash

set -Eeuo pipefail

# ==========================================
# AUTO PR 2.2
# ==========================================

BASE_BRANCH="main"
MAX_RETRIES=5
RETRY_DELAY=5
REPORT_DIR="reports"
CO_AUTHOR="RafaelM200 <209488176+RafaelM200@users.noreply.github.com>"
DATE_ID="$(date +"%Y%m%d_%H%M%S")_$$"

SUCCESS=0
FAILURES=0
REPO_OWNER=""
REPORT=""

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
        sleep "$RETRY_DELAY"
        attempt=$((attempt + 1))
    done
}

check_dependencies() {
    local changes

    for command in git gh; do
        if ! command -v "$command" >/dev/null 2>&1; then
            echo "Erro: $command não está instalado."
            exit 1
        fi
    done

    gh auth status >/dev/null 2>&1 || {
        echo "Erro: autenticação GitHub necessária."
        exit 1
    }

    git rev-parse --is-inside-work-tree >/dev/null 2>&1 || {
        echo "Executa o script dentro do repositório."
        exit 1
    }

    # Permitir apenas os relatórios CSV gerados pelo programa.
    changes="$(
        git status --porcelain --untracked-files=all |
        awk '
            $1 == "??" && $2 ~ /^reports\/pr_report_.*\.csv$/ {
                next
            }
            { print }
        '
    )"

    if [[ -n "$changes" ]]; then
        echo "Erro: existem alterações por guardar:"
        printf '%s\n' "$changes"
        echo "Guarda ou organiza essas alterações antes de continuar."
        exit 1
    fi

    REPO_OWNER="$(gh repo view --json owner --jq '.owner.login')"

    if [[ -z "$REPO_OWNER" ]]; then
        echo "Não foi possível identificar o proprietário."
        exit 1
    fi
}

prepare_main() {
    git checkout "$BASE_BRANCH"
    retry git pull --ff-only origin "$BASE_BRANCH"
}

find_pr() {
    local branch="$1"

    gh pr list \
        --state all \
        --head "$branch" \
        --json number,state \
        --jq '.[0] | if . == null then "" else "\(.number)|\(.state)" end'
}

# Repetir consultas ao GitHub quando existir uma falha temporária.
find_pr_retry() {
    local branch="$1"
    local attempt
    local pr_data=""

    for ((attempt=1; attempt<=MAX_RETRIES; attempt++)); do
        if pr_data="$(find_pr "$branch")"; then
            printf '%s\n' "$pr_data"
            return 0
        fi

        echo "Aviso: falha ao consultar a PR (tentativa $attempt/$MAX_RETRIES)." >&2
        sleep "$RETRY_DELAY"
    done

    echo "Erro: não foi possível consultar o GitHub após várias tentativas." >&2
    return 1
}

get_pr_state() {
    gh pr view "$1" --json state --jq '.state'
}

wait_for_merge() {
    local pr_number="$1"
    local attempt
    local state=""

    for ((attempt=1; attempt<=MAX_RETRIES; attempt++)); do
        if state="$(get_pr_state "$pr_number")"; then
            if [[ "$state" == "MERGED" ]]; then
                return 0
            fi

            if [[ "$state" == "CLOSED" ]]; then
                echo "A PR #$pr_number foi fechada sem integração." >&2
                return 1
            fi
        else
            echo "Aviso: não foi possível consultar o estado da PR #$pr_number (tentativa $attempt/$MAX_RETRIES)." >&2
        fi

        sleep "$RETRY_DELAY"
    done

    echo "Erro: não foi possível confirmar a integração da PR #$pr_number." >&2
    return 1
}

create_pr_once() {
    local branch="$1"
    local pr_data=""
    local attempt

    # Consultar antes de criar: evita PRs duplicadas.
    pr_data="$(find_pr_retry "$branch")" || return 1

    if [[ -n "$pr_data" ]]; then
        printf '%s\n' "$pr_data"
        return 0
    fi

    echo "A criar Pull Request para $branch..." >&2

    local create_out=""
    local pr_number=""
    local pr_state=""

    # Uma única tentativa de criação, capturando o URL da PR se disponível.
    create_out="$(
        gh pr create \
            --title "PR Automático - $branch" \
            --body "Pull Request criada pelo auto_pr.sh 2.2." \
            --base "$BASE_BRANCH" \
            --head "$branch" 2>&1 || true
    )"
    printf '%s\n' "$create_out" >&2

    if [[ "$create_out" =~ /pull/([0-9]+) ]]; then
        pr_number="${BASH_REMATCH[1]}"
        for ((attempt=1; attempt<=MAX_RETRIES; attempt++)); do
            if pr_state="$(get_pr_state "$pr_number" 2>/dev/null)" && [[ -n "$pr_state" ]]; then
                printf '%s|%s\n' "$pr_number" "$pr_state"
                return 0
            fi
            sleep "$RETRY_DELAY"
        done
    fi

    # Fallback caso a resposta de rede tenha falhado antes de devolver o URL.
    for ((attempt=1; attempt<=MAX_RETRIES; attempt++)); do
        pr_data="$(find_pr "$branch")" || {
            sleep "$RETRY_DELAY"
            continue
        }

        if [[ -n "$pr_data" ]]; then
            printf '%s\n' "$pr_data"
            return 0
        fi

        sleep "$RETRY_DELAY"
    done

    return 1
}

process_branch() {
    local branch="$1"
    local pr_data=""
    local pr_number=""
    local pr_state=""

    echo
    echo "A processar branch: $branch"

    # Verificar primeiro se já existe uma PR.
    pr_data="$(find_pr_retry "$branch")" || {
        csv_log "$branch" "" "FAILED" "Falha ao consultar PR após várias tentativas"
        return 1
    }

    # Se já estiver integrada, não precisamos de fazer push.
    if [[ -n "$pr_data" ]]; then
        IFS='|' read -r pr_number pr_state <<< "$pr_data"

        if [[ "$pr_state" == "MERGED" ]]; then
            echo "PR #$pr_number já integrada."
            csv_log "$branch" "$pr_number" "MERGED" "Já integrada"
            git push origin --delete "$branch" 2>/dev/null || true
            return 0
        fi

        if [[ "$pr_state" == "CLOSED" ]]; then
            echo "PR #$pr_number fechada sem integração."
            csv_log "$branch" "$pr_number" "FAILED" "PR fechada sem merge"
            return 1
        fi
    fi

    # Enviar a branch para o GitHub.
    if ! retry git push -u origin "$branch"; then
        csv_log "$branch" "" "FAILED" "Falha no push"
        return 1
    fi

    # Criar ou localizar a PR.
    pr_data="$(create_pr_once "$branch")" || {
        csv_log "$branch" "" "FAILED" "Não foi possível localizar/criar PR"
        return 1
    }

    IFS='|' read -r pr_number pr_state <<< "$pr_data"

    echo "Pull Request: #$pr_number"
    echo "Estado: $pr_state"

    if [[ "$pr_state" == "MERGED" ]]; then
        csv_log "$branch" "$pr_number" "MERGED" "Já integrada"
        git push origin --delete "$branch" 2>/dev/null || true
        return 0
    fi

    if [[ "$pr_state" != "OPEN" ]]; then
        csv_log "$branch" "$pr_number" "FAILED" "Estado inesperado: $pr_state"
        return 1
    fi

    echo "A tentar integrar PR #$pr_number..."

    # Não repetir cegamente o merge: pode ter sido concluído
    # no GitHub mesmo que a ligação tenha falhado.
    if ! gh pr merge "$pr_number" --merge; then
        echo "Aviso: primeira tentativa de merge falhou. A aguardar ${RETRY_DELAY}s para confirmar ou repetir..."
        sleep "$RETRY_DELAY"
        gh pr merge "$pr_number" --merge || true
    fi

    if ! wait_for_merge "$pr_number"; then
        echo "Não foi possível confirmar a integração."
        echo "A branch será preservada para recuperação."
        csv_log "$branch" "$pr_number" "FAILED" "Merge não confirmado ou conflito"
        return 1
    fi

    echo "PR #$pr_number integrada e confirmada."
    csv_log "$branch" "$pr_number" "MERGED" "Integração confirmada"

    # Só apagar a branch remota depois de confirmar o merge.
    git push origin --delete "$branch" 2>/dev/null || true

    return 0
}

cleanup_local_branch() {
    local branch="$1"

    prepare_main

    if git show-ref --verify --quiet "refs/heads/$branch"; then
        git branch -d "$branch" || {
            echo "Aviso: não foi possível apagar a branch local $branch."
            return 1
        }
    fi

    return 0
}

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

        if git show-ref --verify --quiet "refs/heads/$branch"; then
            echo "A branch $branch já existe. A interromper."
            FAILURES=$((FAILURES + 1))
            break
        fi

        git checkout -b "$branch"

        echo "Automatização $DATE_ID - PR $i" >> log_prs.txt
        git add log_prs.txt

        local commit_msg="chore: atualização automática #$i"
        if [[ -n "$CO_AUTHOR" ]]; then
            commit_msg+=$'\n\nCo-authored-by: '"$CO_AUTHOR"
        fi

        if ! git commit --author="LuisCoelho9 <369158275+LuisCoelho9@users.noreply.github.com>" -m "$commit_msg"; then
            echo "Falha ao criar commit. A preservar a branch."
            csv_log "$branch" "" "FAILED" "Falha no commit"
            FAILURES=$((FAILURES + 1))
            break
        fi

        if process_branch "$branch"; then
            SUCCESS=$((SUCCESS + 1))

            if ! cleanup_local_branch "$branch"; then
                FAILURES=$((FAILURES + 1))
                break
            fi
        else
            FAILURES=$((FAILURES + 1))
            echo "Automatização interrompida para proteger a branch."
            break
        fi

        i=$((i + 1))
    done
}

recover_branches() {
    local branch
    local -a branches=()

    echo
    echo "=========================================="
    echo "RECUPERAÇÃO DE BRANCHES"
    echo "=========================================="

    retry git fetch --prune origin || {
        FAILURES=$((FAILURES + 1))
        return 1
    }

    mapfile -t branches < <(
        {
            git for-each-ref --format='%(refname:short)' 'refs/heads/pr-auto-*'
            git for-each-ref --format='%(refname:short)' 'refs/remotes/origin/pr-auto-*' |
                sed 's#^origin/##'
        } | sort -u
    )

    if (( ${#branches[@]} == 0 )); then
        echo "Não existem branches pr-auto para recuperar."
        return 0
    fi

    for branch in "${branches[@]}"; do
        echo
        echo "Recuperação: $branch"

        if git show-ref --verify --quiet "refs/heads/$branch"; then
            git checkout "$branch"
        elif git show-ref --verify --quiet "refs/remotes/origin/$branch"; then
            git checkout -b "$branch" --track "origin/$branch"
        else
            continue
        fi

        if [[ "$(git rev-list --count "origin/$BASE_BRANCH..HEAD")" -eq 0 ]]; then
            echo "A branch $branch já está integrada em $BASE_BRANCH (0 commits à frente). A limpar..."
            csv_log "$branch" "" "MERGED" "Já integrada em $BASE_BRANCH (sem commits pendentes)"
            git push origin --delete "$branch" 2>/dev/null || true
            if cleanup_local_branch "$branch"; then
                SUCCESS=$((SUCCESS + 1))
                continue
            else
                FAILURES=$((FAILURES + 1))
                break
            fi
        fi

        if process_branch "$branch"; then
            SUCCESS=$((SUCCESS + 1))

            if ! cleanup_local_branch "$branch"; then
                FAILURES=$((FAILURES + 1))
                break
            fi
        else
            FAILURES=$((FAILURES + 1))
            echo "Recuperação interrompida. Branch preservada."
            break
        fi
    done
}

# ==========================================
# INÍCIO
# ==========================================

echo
echo "=========================================="
echo "AUTO PR 2.2"
echo "=========================================="

check_dependencies

CURRENT_BRANCH="$(git branch --show-current)"

if [[ "$CURRENT_BRANCH" != "$BASE_BRANCH" ]]; then
    echo "Muda primeiro para a branch $BASE_BRANCH."
    exit 1
fi

prepare_main

mkdir -p "$REPORT_DIR"
REPORT="$REPORT_DIR/pr_report_${DATE_ID}.csv"
echo '"timestamp","branch","pr_number","status","message"' > "$REPORT"

if [[ "${1:-}" == "--recover" ]]; then
    recover_branches

elif [[ "${1:-}" =~ ^[0-9]+$ ]] && (( 10#${1} > 0 )); then
    create_prs "$((10#${1}))"

else
    echo "Utilização:"
    echo "./auto_pr.sh 10"
    echo "./auto_pr.sh --recover"
    exit 1
fi

echo
echo "=========================================="
echo "AUTO PR 2.2 - RESULTADO"
echo "=========================================="
echo "PRs integradas: $SUCCESS"
echo "Falhas: $FAILURES"
echo "Relatório: $REPORT"
echo "=========================================="

if (( FAILURES > 0 )); then
    exit 1
fi
