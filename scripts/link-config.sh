#!/usr/bin/env bash
# Симлинки глобальной конфигурации из репозитория в ~/.config/opencode.
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(cd -- "$SCRIPT_DIR/.." && pwd)"
source "$PROJECT_DIR/lib/common.sh"

CONFIG_SRC="$PROJECT_DIR/config"
CONFIG_DST="${XDG_CONFIG_HOME:-$HOME/.config}/opencode"
MODE="link"

usage() {
    cat <<'EOF'
Симлинки глобальной конфигурации OpenCode.

Использование: scripts/link-config.sh [опции]

Опции:
  --unlink     Удалить ссылки, ведущие в этот репозиторий
  -h, --help   Показать эту справку

Каждый файл и каталог из config/ становится симлинком в ~/.config/opencode
(или $XDG_CONFIG_HOME/opencode). Существующие обычные файлы сохраняются
рядом с суффиксом .bak.<дата>-<время>.
EOF
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        --unlink)
            MODE="unlink"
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

[[ -d "$CONFIG_SRC" ]] || die "Нет каталога конфигурации: $CONFIG_SRC"

unlink_entry() {
    local dst="$1"

    if [[ -L "$dst" ]]; then
        local target
        target="$(readlink -f "$dst" 2>/dev/null || true)"

        if [[ "$target" == "$CONFIG_SRC/"* ]]; then
            rm -f -- "$dst"
            log_ok "Удалена ссылка: $dst"
        else
            log_warn "Пропуск (ссылка ведёт не в проект): $dst -> $target"
        fi
    elif [[ -e "$dst" ]]; then
        log_warn "Пропуск (обычный файл, не ссылка): $dst"
    fi
}

link_entry() {
    local src="$1"
    local name dst
    name="$(basename -- "$src")"
    dst="$CONFIG_DST/$name"

    if [[ -L "$dst" ]]; then
        local target
        target="$(readlink -f "$dst" 2>/dev/null || true)"

        if [[ "$target" == "$src" ]]; then
            log_ok "Уже настроено: $dst"
            return 0
        fi

        log_warn "Ссылка ведёт в другое место, перезаписываю: $dst"
        rm -f -- "$dst"
    elif [[ -e "$dst" ]]; then
        local backup
        backup="$(backup_path "$dst")"
        mv -- "$dst" "$backup"
        log_warn "Сохранён существующий файл: $backup"
    fi

    ln -s -- "$src" "$dst"
    log_ok "$dst -> $src"
}

main() {
    if [[ "$MODE" == "link" && -x "$SCRIPT_DIR/render-providers.sh" ]]; then
        "$SCRIPT_DIR/render-providers.sh"
    fi

    mkdir -p -- "$CONFIG_DST"

    local entries=()
    shopt -s nullglob dotglob
    entries=("$CONFIG_SRC"/*)
    shopt -u nullglob dotglob

    [[ ${#entries[@]} -gt 0 ]] || die "Каталог $CONFIG_SRC пуст."

    local src
    if [[ "$MODE" == "unlink" ]]; then
        for src in "${entries[@]}"; do
            unlink_entry "$CONFIG_DST/$(basename -- "$src")"
        done
        log_info "Ссылки удалены. Файлы в репозитории не тронуты."
    else
        for src in "${entries[@]}"; do
            link_entry "$src"
        done
        log_info "Глобальная конфигурация: $CONFIG_DST"
        log_info "Изменения подхватываются без перезапуска; при необходимости выполните /reload."
    fi
}

main "$@"