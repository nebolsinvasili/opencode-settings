#!/usr/bin/env bash
# Установка OpenCode и OpenWork на Arch Linux и подключение глобальной конфигурации.
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib/common.sh"

LINK_ONLY=false
PACKAGES_ONLY=false
PACKAGE_ARGS=()

usage() {
    cat <<'EOF'
Установка OpenCode и OpenWork на Arch Linux.

Использование: ./install.sh [опции]

Опции:
  --link-only      Только подключить глобальную конфигурацию (symlink)
  --packages-only  Только установить пакеты
  --beta           CLI из AUR (opencode-beta) вместо официального opencode
  --no-cli         Не устанавливать OpenCode CLI
  --no-desktop     Не устанавливать OpenCode Desktop
  --no-openwork    Не устанавливать OpenWork
  --desktop-only   Только OpenCode Desktop
  -h, --help       Показать эту справку

Без опций устанавливаются opencode (репозиторий extra),
opencode-desktop-bin (AUR) и openwork (AUR), затем конфигурация
подключается симлинками.
EOF
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        --link-only)
            LINK_ONLY=true
            shift
            ;;
        --packages-only)
            PACKAGES_ONLY=true
            shift
            ;;
        --beta|--no-cli|--no-desktop|--no-openwork|--desktop-only)
            PACKAGE_ARGS+=("$1")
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

main() {
    [[ "$LINK_ONLY" == true && "$PACKAGES_ONLY" == true ]] && die "--link-only и --packages-only взаимоисключающие."

    if [[ "$LINK_ONLY" != true ]]; then
        "$SCRIPT_DIR/scripts/install-packages.sh" "${PACKAGE_ARGS[@]}"
    fi

    if [[ "$PACKAGES_ONLY" != true ]]; then
        "$SCRIPT_DIR/scripts/link-config.sh"
        "$SCRIPT_DIR/scripts/free-models.sh" --enable
    fi

    log_ok "Готово."
}

main "$@"