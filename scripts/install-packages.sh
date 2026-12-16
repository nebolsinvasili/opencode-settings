#!/usr/bin/env bash
# Установка OpenCode CLI, OpenCode Desktop и OpenWork на Arch Linux.
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(cd -- "$SCRIPT_DIR/.." && pwd)"
source "$PROJECT_DIR/lib/common.sh"

CLI_PACKAGE="opencode"
WITH_CLI=true
WITH_DESKTOP=true
WITH_OPENWORK=true

DESKTOP_PACKAGE="opencode-desktop-bin"
OPENWORK_PACKAGE="openwork"

usage() {
    cat <<'EOF'
Установка OpenCode и OpenWork для Arch Linux.

Использование: scripts/install-packages.sh [опции]

Опции:
  --beta           Установить CLI из AUR (opencode-beta) вместо официального opencode
  --no-cli         Не устанавливать OpenCode CLI
  --no-desktop     Не устанавливать OpenCode Desktop
  --no-openwork    Не устанавливать OpenWork
  --desktop-only   Только OpenCode Desktop (то же, что --no-cli)
  -h, --help       Показать эту справку
EOF
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        --beta)
            CLI_PACKAGE="opencode-beta"
            shift
            ;;
        --no-cli)
            WITH_CLI=false
            shift
            ;;
        --no-desktop)
            WITH_DESKTOP=false
            shift
            ;;
        --no-openwork)
            WITH_OPENWORK=false
            shift
            ;;
        --desktop-only)
            WITH_CLI=false
            WITH_DESKTOP=true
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

install_pacman() {
    local package="$1"

    if pacman -Qq "$package" >/dev/null 2>&1; then
        log_ok "Уже установлен: $package"
        return 0
    fi

    log_info "Установка из официальных репозиториев: $package"
    sudo pacman -S --needed --noconfirm "$package"
}

install_aur() {
    local helper="$1"
    local package="$2"

    if pacman -Qq "$package" >/dev/null 2>&1; then
        log_ok "Уже установлен: $package"
        return 0
    fi

    log_info "Установка из AUR ($helper): $package"
    "$helper" -S --needed --noconfirm "$package"
}

main() {
    [[ "$WITH_CLI" == true || "$WITH_DESKTOP" == true || "$WITH_OPENWORK" == true ]] || die "Нечего устанавливать: CLI, Desktop и OpenWork отключены."

    require_command pacman
    (( EUID != 0 )) || die "Не запускайте скрипт от root: sudo вызывается внутри."

    local helper=""
    if [[ "$CLI_PACKAGE" != "opencode" || "$WITH_DESKTOP" == true || "$WITH_OPENWORK" == true ]]; then
        helper="$(aur_helper)" || die "Нужен помощник AUR: установите yay или paru."
    fi

    if [[ "$WITH_CLI" == true ]]; then
        if [[ "$CLI_PACKAGE" == "opencode" ]]; then
            install_pacman "$CLI_PACKAGE"
        else
            if pacman -Qq opencode >/dev/null 2>&1; then
                log_warn "Официальный opencode уже установлен; opencode-beta может его заменить."
                log_warn "При необходимости удалите его: sudo pacman -Rns opencode"
            fi
            install_aur "$helper" "$CLI_PACKAGE"
        fi
    fi

    if [[ "$WITH_DESKTOP" == true ]]; then
        install_aur "$helper" "$DESKTOP_PACKAGE"
    fi

    if [[ "$WITH_OPENWORK" == true ]]; then
        install_aur "$helper" "$OPENWORK_PACKAGE"
    fi

    log_ok "Пакеты установлены."
}

main "$@"