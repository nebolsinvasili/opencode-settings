#!/usr/bin/env bash
# Общие функции и оформление вывода для скриптов проекта.

if [[ -n "${__OPENCODE_SETTINGS_COMMON_SH:-}" ]]; then
    return 0
fi
readonly __OPENCODE_SETTINGS_COMMON_SH=1

if [[ -t 1 ]]; then
    readonly C_RESET=$'\033[0m'
    readonly C_BOLD=$'\033[1m'
    readonly C_DIM=$'\033[2m'
    readonly C_RED=$'\033[31m'
    readonly C_GREEN=$'\033[32m'
    readonly C_YELLOW=$'\033[33m'
    readonly C_BLUE=$'\033[34m'
else
    readonly C_RESET='' C_BOLD='' C_DIM='' C_RED='' C_GREEN='' C_YELLOW='' C_BLUE=''
fi

log_info()  { printf '%s==>%s %s\n' "$C_BLUE" "$C_RESET" "$*"; }
log_ok()    { printf '%s✓%s %s\n' "$C_GREEN" "$C_RESET" "$*"; }
log_warn()  { printf '%s!%s %s\n' "$C_YELLOW" "$C_RESET" "$*" >&2; }
log_error() { printf '%s✗%s %s\n' "$C_RED" "$C_RESET" "$*" >&2; }

die() {
    log_error "$*"
    exit 1
}

require_command() {
    command -v "$1" >/dev/null 2>&1 || die "Не найдена команда '$1'. Установите её и повторите."
}

# Печатает доступный помощник для AUR (yay или paru).
aur_helper() {
    local helper
    for helper in yay paru; do
        if command -v "$helper" >/dev/null 2>&1; then
            printf '%s\n' "$helper"
            return 0
        fi
    done
    return 1
}

# Резервное имя для существующего файла: file -> file.bak.20261111-120000
backup_path() {
    printf '%s.bak.%s\n' "$1" "$(date +%Y%m%d-%H%M%S)"
}