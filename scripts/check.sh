#!/usr/bin/env bash
# Проверка скриптов и файлов конфигурации.
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(cd -- "$SCRIPT_DIR/.." && pwd)"
source "$PROJECT_DIR/lib/common.sh"

main() {
    require_command jq

    log_info "Синтаксис Bash"
    local script
    while IFS= read -r -d '' script; do
        bash -n "$script"
        log_ok "${script#"$PROJECT_DIR/"}"
    done < <(find "$PROJECT_DIR" -maxdepth 2 -name '*.sh' -print0)

    log_info "Конфигурация OpenCode"
    [[ -f "$PROJECT_DIR/config/opencode.jsonc" ]] || die "Нет config/opencode.jsonc"
    [[ -f "$PROJECT_DIR/config/cli.json" ]] || die "Нет config/cli.json"
    [[ -f "$PROJECT_DIR/providers/providers.json" ]] || die "Нет providers/providers.json"

    jq empty "$PROJECT_DIR/config/cli.json"
    log_ok "config/cli.json"

    jq empty "$PROJECT_DIR/providers/providers.json"
    log_ok "providers/providers.json"

    # opencode.jsonc — JSONC: убираем строки-комментарии и проверяем как JSON.
    grep -v '^[[:space:]]*//' "$PROJECT_DIR/config/opencode.jsonc" | jq empty
    log_ok "config/opencode.jsonc"

    log_ok "Проверки пройдены."
}

main "$@"