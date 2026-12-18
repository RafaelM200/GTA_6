#!/usr/bin/env bash

set -Eeuo pipefail

# ==========================================
# AUTO PR 2.3 (FLUXO REAL COM 2 CONTAS)
# ==========================================

BASE_BRANCH="main"
MAX_RETRIES=5
RETRY_DELAY=5
REPORT_DIR="reports"
CO_AUTHOR="RafaelM200 <209488176+RafaelM200@users.noreply.github.com>"
DATE_ID="$(date +"%Y%m%d_%H%M%S")_$$"

SUCCESS=0
FAILURES=0
REPORT=""

timestamp() {
    date +"%Y-%m-%d %H:%M:%S"
}

csv_log() {
    local branch="$1" pr="$2" status="$3" message="$4"
    message="${message//\"/\"\"}"
    printf '"%s","%s","%s","%s","%s"\n' "$(timestamp)" "$branch" "$pr" "$status" "$message" >> "$REPORT"
}

retry() {
    local attempt=1
    until "$@"; do
        (( attempt >= MAX_RETRIES )) && return 1
        sleep "$RETRY_DELAY"
        attempt=$((attempt + 1))
    done
}

check_dependencies() {
    if [[ -z "${CO_TOKEN:-}" ]]; then
        echo "Erro: define primeiro o token com: export CO_TOKEN=\"ghp_...\""
        exit 1
    fi

    for command in git gh; do
        command -v "$command" >/dev/null 2>&1 || { echo "Erro: $command não instalado."; exit 1; }
    done

    gh auth status >/dev/null 2>&1 || { echo "Erro: inicia sessão no gh com a conta principal (RafaelM200)."; exit 1; }
    git rev-parse --is-inside-work-tree >/dev/null 2>&1 || { echo "Executa dentro do repositório."; exit 1; }

    local changes
    changes="$(git status --porcelain --untracked-files=all | awk '$1 == "??" && $2 ~ /^reports\/pr_report_.*\.csv$/ { next } { print }')"
    if [[ -n "$changes" ]]; then
        echo "Erro: existem alterações por guardar:"
        printf '%s\n' "$changes"
        exit 1
    fi
}

prepare_main() {
    git checkout "$BASE_BRANCH"
    retry git pull --ff-only origin "$BASE_BRANCH"
}

find_pr() {
    gh pr list --state all --head "$1" --json number,state --jq '.[0] | if . == null then "" else "\(.number)|\(.state)" end'
}

wait_for_merge() {
    local pr_number="$1" attempt state=""
    for ((attempt=1; attempt<=MAX_RETRIES; attempt++)); do
        state="$(gh pr view "$pr_number" --json state --jq '.state' 2>/dev/null || true)"
        [[ "$state" == "MERGED" ]] && return 0
        [[ "$state" == "CLOSED" ]] && return 1
        sleep "$RETRY_DELAY"
    done
    return 1
}

process_branch() {
    local branch="$1" pr_data="" pr_number="" pr_state="" create_out=""

    echo "A processar branch: $branch (Push e PR como LuisCoelho9)"

    # 1. Push autenticado como LuisCoelho9 usando o CO_TOKEN
    if ! retry git push -u "https://x-access-token:${CO_TOKEN}@github.com/RafaelM200/GTA_6.git" "$branch"; then
        csv_log "$branch" "" "FAILED" "Falha no push com CO_TOKEN"
        return 1
    fi

    # 2. Abrir a PR autenticado como LuisCoelho9 (usando GH_TOKEN temporário)
    create_out="$(
        GH_TOKEN="$CO_TOKEN" gh pr create \
            --title "PR Automático - $branch" \
            --body "Pull Request criada por LuisCoelho9 em coautoria com RafaelM200." \
            --base "$BASE_BRANCH" \
            --head "$branch" 2>&1 || true
    )"
    printf '%s\n' "$create_out"

    if [[ "$create_out" =~ /pull/([0-9]+) ]]; then
        pr_number="${BASH_REMATCH[1]}"
    else
        pr_data="$(find_pr "$branch")"
        IFS='|' read -r pr_number pr_state <<< "$pr_data"
    fi

    if [[ -z "$pr_number" ]]; then
        csv_log "$branch" "" "FAILED" "Não foi possível obter número da PR"
        return 1
    fi

    echo "PR #$pr_number criada por LuisCoelho9. A integrar como RafaelM200..."

    # 3. Merge feito pela tua conta principal (RafaelM200)
    if ! gh pr merge "$pr_number" --merge; then
        sleep "$RETRY_DELAY"
        gh pr merge "$pr_number" --merge || true
    fi

    if ! wait_for_merge "$pr_number"; then
        csv_log "$branch" "$pr_number" "FAILED" "Merge não confirmado"
        return 1
    fi

    echo "PR #$pr_number integrada e confirmada!"
    csv_log "$branch" "$pr_number" "MERGED" "Integração confirmada"
    git push origin --delete "$branch" 2>/dev/null || true
    return 0
}

create_prs() {
    local total="$1" i=1 branch=""
    while (( i <= total )); do
        echo "=========================================="
        echo "Pull Request $i de $total"
        echo "=========================================="
        prepare_main
        branch="pr-auto-${DATE_ID}-${i}"
        git checkout -b "$branch"

        echo "Automatização $DATE_ID - PR $i" >> log_prs.txt
        git add log_prs.txt

        local commit_msg=$'chore: atualização automática #'"$i"$'\n\nCo-authored-by: '"$CO_AUTHOR"
        GIT_COMMITTER_NAME="LuisCoelho9" \
        GIT_COMMITTER_EMAIL="369158275+LuisCoelho9@github.com" \
        git commit --author="LuisCoelho9 <369158275+LuisCoelho9@users.noreply.github.com>" -m "$commit_msg"

        if process_branch "$branch"; then
            SUCCESS=$((SUCCESS + 1))
            prepare_main
            git branch -d "$branch" || true
        else
            FAILURES=$((FAILURES + 1))
            break
        fi
        i=$((i + 1))
    done
}

check_dependencies
[[ "$(git branch --show-current)" != "$BASE_BRANCH" ]] && { echo "Muda primeiro para $BASE_BRANCH."; exit 1; }
prepare_main

mkdir -p "$REPORT_DIR"
REPORT="$REPORT_DIR/pr_report_${DATE_ID}.csv"
echo '"timestamp","branch","pr_number","status","message"' > "$REPORT"

if [[ "${1:-}" =~ ^[0-9]+$ ]] && (( 10#${1} > 0 )); then
    create_prs "$((10#${1}))"
else
    echo "Utilização: ./auto_pr.sh 1"
    exit 1
fi

echo "PRs integradas: $SUCCESS | Falhas: $FAILURES"
