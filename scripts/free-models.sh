#!/usr/bin/env bash
# Бесплатные модели OpenCode: проверка доступности и снятие блокировки.
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(cd -- "$SCRIPT_DIR/.." && pwd)"
source "$PROJECT_DIR/lib/common.sh"

DEFAULT_MODEL="opencode/deepseek-v4.1-flash-free"
MODE="check"

usage() {
    cat <<'EOF'
Бесплатные модели OpenCode.

Использование: scripts/free-models.sh [опции]

Опции:
  --check      Проверить, что модели opencode/* доступны (по умолчанию)
  --list       Показать доступные модели opencode/*
  --enable     Снять OPENCODE_DISABLE_FREE_MODELS в конфигурации службы
  -h, --help   Показать эту справку

Бесплатные модели не требуют API-ключа. Они пропадают, если служба
запущена с OPENCODE_DISABLE_FREE_MODELS=1 или эта переменная задана в
окружении.
EOF
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        --check)
            MODE="check"
            shift
            ;;
        --list)
            MODE="list"
            shift
            ;;
        --enable)
            MODE="enable"
            shift
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        *)
            die "Неизвестный аргумент: $1 (см. --help)"
            ;;
    esac
done

service_disables_free_models() {
    local value
    value="$(opencode service get env OPENCODE_DISABLE_FREE_MODELS 2>/dev/null || true)"
    [[ -n "$value" && "$value" != "0" && "$value" != "false" ]]
}

list_models() {
    opencode models 2>/dev/null | grep -E '^opencode/' || true
}

show_models() {
    local models
    models="$(list_models)"

    if [[ -z "$models" ]]; then
        log_error "Модели opencode/* не найдены. Проверьте, что служба не запущена с OPENCODE_DISABLE_FREE_MODELS=1."
        return 1
    fi

    printf '%s\n' "$models" | sed 's/^/  /'
}

check_models() {
    local models
    models="$(list_models)"

    if [[ -z "$models" ]]; then
        log_error "Бесплатные модели OpenCode недоступны."
        log_error "Выполните: ./scripts/free-models.sh --enable"
        return 1
    fi

    if ! grep -qx "$DEFAULT_MODEL" <<<"$models"; then
        log_warn "Модель по умолчанию $DEFAULT_MODEL отсутствует в каталоге."
        log_warn "Выберите другую в /models или обновите config/opencode.jsonc."
    fi

    log_ok "Бесплатные модели OpenCode доступны ($(wc -l <<<"$models") шт.):"
    show_models
}

enable_free_models() {
    if [[ -n "${OPENCODE_DISABLE_FREE_MODELS:-}" ]]; then
        log_warn "OPENCODE_DISABLE_FREE_MODELS задана в окружении: ${OPENCODE_DISABLE_FREE_MODELS}"
        log_warn "Уберите её из профиля shell (~/.zshrc, ~/.profile и т.п.)."
    fi

    if service_disables_free_models; then
        log_info "Снимаю OPENCODE_DISABLE_FREE_MODELS в конфигурации службы."
        opencode service unset env OPENCODE_DISABLE_FREE_MODELS
        opencode service restart
    else
        log_ok "В конфигурации службы бесплатные модели не отключены."
    fi

    check_models
}

main() {
    require_command opencode

    case "$MODE" in
        list)
            show_models
            ;;
        enable)
            enable_free_models
            ;;
        check)
            check_models
            ;;
    esac
}

main "$@"