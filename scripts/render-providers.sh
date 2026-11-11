#!/usr/bin/env bash
# Переносит кастомных провайдеров из providers/providers.json в opencode.jsonc.
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(cd -- "$SCRIPT_DIR/.." && pwd)"
source "$PROJECT_DIR/lib/common.sh"

REGISTRY="$PROJECT_DIR/providers/providers.json"
CONFIG="$PROJECT_DIR/config/opencode.jsonc"
BEGIN_MARK='  // providers:begin'
END_MARK='  // providers:end'

block_file="$(mktemp)"
tmp_file="$(mktemp)"
cleanup() { rm -f -- "$block_file" "$tmp_file"; }
trap cleanup EXIT

main() {
    require_command jq

    [[ -f "$REGISTRY" ]] || die "Нет реестра провайдеров: $REGISTRY"
    [[ -f "$CONFIG" ]] || die "Нет файла конфигурации: $CONFIG"

    jq empty "$REGISTRY" 2>/dev/null || die "Некорректный JSON: $REGISTRY"

    local count
    count="$(jq 'length' "$REGISTRY")"

    : >"$block_file"
    if [[ "$count" -gt 0 ]]; then
        jq -S . "$REGISTRY" | sed 's/^/  /' >"$block_file"
        sed -i '1s/^  {/  "providers": {/' "$block_file"
        sed -i '$s/^  }$/  },/' "$block_file"
    fi

    awk -v begin="$BEGIN_MARK" -v end="$END_MARK" -v blockfile="$block_file" '
        $0 == begin {
            print
            in_block = 1
            found_begin = 1
            next
        }
        in_block && $0 == end {
            while ((getline line < blockfile) > 0) print line
            close(blockfile)
            print
            in_block = 0
            found_end = 1
            next
        }
        !in_block { print }
        END {
            if (!found_begin || !found_end) exit 3
        }
    ' "$CONFIG" >"$tmp_file" || die "В $CONFIG не найдены маркеры providers:begin/end."

    mv -- "$tmp_file" "$CONFIG"

    if [[ "$count" -gt 0 ]]; then
        log_ok "Блок провайдеров обновлён: $count."
    else
        log_ok "Блок провайдеров пуст."
    fi
}

main "$@"