#!/usr/bin/env bash
# Добавление провайдеров и моделей с API-ключом.
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(cd -- "$SCRIPT_DIR/.." && pwd)"
source "$PROJECT_DIR/lib/common.sh"

REGISTRY="$PROJECT_DIR/providers/providers.json"
RENDER="$SCRIPT_DIR/render-providers.sh"

PROVIDER_TYPE=""
MODE="add"
PROVIDER_ID=""
PROVIDER_NAME=""
BASE_URL=""
MODELS=""
ENV_NAME=""
KEY_ENV=""

usage() {
    cat <<'EOF'
Добавление провайдера и моделей с API-ключом.

Использование: scripts/add-provider.sh [опции]

Интерактивно, без аргументов:
  выбрать встроенный провайдер или свой OpenAI-совместимый endpoint.

Опции:
  --builtin <id>     Встроенный провайдер из каталога (openai, anthropic, openrouter, ...)
  --custom <id>      Свой OpenAI-совместимый провайдер
  --id <id>          ID провайдера (аналог аргумента у --builtin/--custom)
  --name <name>      Отображаемое имя (для --custom)
  --base-url <url>   baseURL OpenAI-совместимого endpoint (для --custom)
  --models <list>    ID моделей через запятую (для --custom)
  --env <var>        Имя переменной окружения для ключа (по умолчанию из models.dev)
  --key-env <var>    Взять ключ из этой переменной окружения, не запрашивать ввод
  --list             Показать добавленные кастомные провайдеры
  --remove <id>      Удалить кастомного провайдера из конфигурации
  --render           Только применить providers.json к opencode.jsonc
  -h, --help         Показать эту справку

Ключи сохраняются в окружении службы OpenCode и не попадают в репозиторий.
В конфигурации используется подстановка {env:ИМЯ_ПЕРЕМЕННОЙ}.
Сохранение ключа перезапускает фоновую службу OpenCode.
EOF
}

prompt_value() {
    local __var="$1" __label="$2" __default="${3:-}" __input=""

    if [[ -n "$__default" ]]; then
        read -rp "$__label [$__default]: " __input || die "Ввод прерван."
        __input="${__input:-$__default}"
    else
        while [[ -z "$__input" ]]; do
            read -rp "$__label: " __input || die "Ввод прерван."
        done
    fi

    printf -v "$__var" '%s' "$__input"
}

prompt_secret() {
    local __var="$1" __label="$2" __input=""

    while [[ -z "$__input" ]]; do
        read -rsp "$__label: " __input || die "Ввод прерван."
        printf '\n'
    done

    printf -v "$__var" '%s' "$__input"
}

validate_id() {
    [[ "$1" =~ ^[a-z0-9][a-z0-9._-]*$ ]] || die "ID провайдера должен состоять из строчных латинских букв, цифр, '.', '_' и '-': $1"
}

resolve_env_name() {
    local id="$1" name=""

    if command -v curl >/dev/null 2>&1 && command -v jq >/dev/null 2>&1; then
        name="$(curl -fsSL --max-time 10 https://models.dev/api.json 2>/dev/null \
            | jq -r --arg id "$id" '.[$id].env[0] // empty' 2>/dev/null || true)"
    fi

    if [[ -z "$name" ]]; then
        name="$(printf '%s' "$id" | tr '[:lower:].-' '[:upper:]__')_API_KEY"
    fi

    printf '%s\n' "$name"
}

read_api_key() {
    local __var="$1"

    if [[ -n "$KEY_ENV" ]]; then
        [[ -n "${!KEY_ENV:-}" ]] || die "Переменная окружения $KEY_ENV пуста."
        printf -v "$__var" '%s' "${!KEY_ENV}"
    else
        prompt_secret "$__var" "API-ключ (ввод скрыт)"
    fi
}

save_service_env() {
    local name="$1" value="$2"

    require_command opencode
    log_info "Сохраняю ключ в окружении службы OpenCode: $name"
    log_info "Служба будет перезапущена, чтобы применить переменную."
    opencode service set env "$name" "$value"
}

wait_for_service() {
    local attempt

    for attempt in {1..20}; do
        if opencode models >/dev/null 2>&1; then
            return 0
        fi
        sleep 1
    done

    return 1
}

show_provider_models() {
    local id="$1" found

    found="$(opencode models 2>/dev/null | grep -E "^${id}/" | head -20 || true)"
    if [[ -z "$found" ]]; then
        log_warn "Модели провайдера '$id' пока не видны в каталоге."
        log_warn "Проверьте ключ и имя переменной, затем: opencode models | grep '^${id}/'"
        return 0
    fi

    log_ok "Доступные модели провайдера '$id':"
    printf '%s\n' "$found" | sed 's/^/  /'
}

add_builtin() {
    [[ -n "$PROVIDER_ID" ]] || prompt_value PROVIDER_ID "ID провайдера (openai, anthropic, openrouter, ...)"
    validate_id "$PROVIDER_ID"

    [[ -n "$ENV_NAME" ]] || ENV_NAME="$(resolve_env_name "$PROVIDER_ID")"
    log_info "Переменная окружения для ключа: $ENV_NAME"

    local api_key
    read_api_key api_key

    save_service_env "$ENV_NAME" "$api_key"
    wait_for_service || log_warn "Служба ещё запускается; проверьте модели чуть позже."
    show_provider_models "$PROVIDER_ID"

    log_info "Выберите модель в /models или укажите её в config/opencode.jsonc."
    log_info "Формат: ${PROVIDER_ID}/<model>. Для OAuth-провайдеров используйте /connect."
}

add_custom() {
    [[ -n "$PROVIDER_ID" ]] || prompt_value PROVIDER_ID "ID провайдера (например, acme)"
    validate_id "$PROVIDER_ID"

    jq -e --arg id "$PROVIDER_ID" 'has($id)' "$REGISTRY" >/dev/null 2>&1 \
        && die "Провайдер '$PROVIDER_ID' уже есть в $REGISTRY. Удалите его: --remove $PROVIDER_ID"

    [[ -n "$PROVIDER_NAME" ]] || prompt_value PROVIDER_NAME "Отображаемое имя" "$PROVIDER_ID"
    [[ -n "$BASE_URL" ]] || prompt_value BASE_URL "baseURL (например, https://api.example.com/v1)"
    [[ "$BASE_URL" =~ ^https?:// ]] || die "baseURL должен начинаться с http:// или https://"
    [[ -n "$MODELS" ]] || prompt_value MODELS "ID моделей через запятую"
    [[ -n "$ENV_NAME" ]] || ENV_NAME="$(resolve_env_name "$PROVIDER_ID")"

    local models_json models_count
    models_json="$(printf '%s' "$MODELS" | jq -R 'split(",") | map(gsub("^\\s+|\\s+$"; "")) | map(select(length > 0))')"
    models_count="$(printf '%s' "$models_json" | jq 'length')"
    (( models_count > 0 )) || die "Не указано ни одной модели."

    local api_key
    read_api_key api_key

    local definition
    definition="$(jq -n \
        --arg name "$PROVIDER_NAME" \
        --arg env "$ENV_NAME" \
        --arg base "$BASE_URL" \
        --argjson models "$models_json" \
        '{
            name: $name,
            env: [$env],
            package: "@opencode/ai/providers/openai-compatible",
            settings: { baseURL: $base },
            models: ($models | map({ key: ., value: {} }) | from_entries)
        }')"

    local tmp
    tmp="$(mktemp)"
    jq --arg id "$PROVIDER_ID" --argjson def "$definition" '.[$id] = $def' "$REGISTRY" >"$tmp"
    mv -- "$tmp" "$REGISTRY"

    "$RENDER"
    save_service_env "$ENV_NAME" "$api_key"
    wait_for_service || log_warn "Служба ещё запускается; проверьте модели чуть позже."
    show_provider_models "$PROVIDER_ID"

    log_info "Провайдер добавлен в providers/providers.json и config/opencode.jsonc."
    log_info "Пример запуска: opencode run --model ${PROVIDER_ID}/$(printf '%s' "$models_json" | jq -r '.[0]') \"...\""
}

remove_provider() {
    local id="$1"

    jq -e --arg id "$id" 'has($id)' "$REGISTRY" >/dev/null 2>&1 \
        || die "Провайдер '$id' не найден в $REGISTRY."

    local env_name
    env_name="$(jq -r --arg id "$id" '.[$id].env[0] // empty' "$REGISTRY")"

    local tmp
    tmp="$(mktemp)"
    jq --arg id "$id" 'del(.[$id])' "$REGISTRY" >"$tmp"
    mv -- "$tmp" "$REGISTRY"

    "$RENDER"
    log_ok "Провайдер '$id' удалён из конфигурации."

    if [[ -n "$env_name" ]]; then
        local env_value
        env_value="$(opencode service get env "$env_name" 2>/dev/null || true)"
        if [[ -n "$env_value" ]]; then
            log_info "Ключ остался в службе. Удалить: opencode service unset env $env_name"
        fi
    fi
}

list_providers() {
    local count
    count="$(jq 'length' "$REGISTRY")"

    if [[ "$count" -eq 0 ]]; then
        log_info "Кастомные провайдеры не добавлены."
        return 0
    fi

    log_info "Кастомные провайдеры:"
    jq -r 'to_entries[] | "\(.key)\t\(.value.name // .key)\t\(.value.settings.baseURL // "")\t\((.value.env // []) | join(","))"' "$REGISTRY" \
        | while IFS=$'\t' read -r id name base env; do
            printf '  %s — %s\n' "$id" "$name"
            printf '    baseURL: %s\n' "$base"
            printf '    env: %s\n' "$env"
        done
}

choose_type() {
    printf 'Что добавить?\n'
    printf '  1) Встроенный провайдер (OpenAI, Anthropic, OpenRouter, ...)\n'
    printf '  2) Свой OpenAI-совместимый провайдер\n'

    local choice
    while true; do
        read -rp "Выбор [1/2]: " choice || die "Ввод прерван."
        case "$choice" in
            1) PROVIDER_TYPE="builtin"; return 0 ;;
            2) PROVIDER_TYPE="custom"; return 0 ;;
        esac
    done
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        --builtin)
            [[ $# -ge 2 ]] || die "Для --builtin нужен ID провайдера."
            PROVIDER_TYPE="builtin"
            PROVIDER_ID="$2"
            shift 2
            ;;
        --custom)
            [[ $# -ge 2 ]] || die "Для --custom нужен ID провайдера."
            PROVIDER_TYPE="custom"
            PROVIDER_ID="$2"
            shift 2
            ;;
        --id)
            [[ $# -ge 2 ]] || die "Для --id нужен ID провайдера."
            PROVIDER_ID="$2"
            shift 2
            ;;
        --name)
            [[ $# -ge 2 ]] || die "Для --name нужно значение."
            PROVIDER_NAME="$2"
            shift 2
            ;;
        --base-url)
            [[ $# -ge 2 ]] || die "Для --base-url нужно значение."
            BASE_URL="$2"
            shift 2
            ;;
        --models)
            [[ $# -ge 2 ]] || die "Для --models нужно значение."
            MODELS="$2"
            shift 2
            ;;
        --env)
            [[ $# -ge 2 ]] || die "Для --env нужно значение."
            ENV_NAME="$2"
            shift 2
            ;;
        --key-env)
            [[ $# -ge 2 ]] || die "Для --key-env нужно значение."
            KEY_ENV="$2"
            shift 2
            ;;
        --list)
            MODE="list"
            shift
            ;;
        --remove)
            [[ $# -ge 2 ]] || die "Для --remove нужен ID провайдера."
            MODE="remove"
            PROVIDER_ID="$2"
            shift 2
            ;;
        --render)
            MODE="render"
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
    require_command jq

    if [[ "$MODE" == "render" ]]; then
        "$RENDER"
        return 0
    fi

    if [[ "$MODE" == "list" ]]; then
        list_providers
        return 0
    fi

    if [[ "$MODE" == "remove" ]]; then
        remove_provider "$PROVIDER_ID"
        return 0
    fi

    [[ -n "$PROVIDER_TYPE" ]] || choose_type

    case "$PROVIDER_TYPE" in
        builtin) add_builtin ;;
        custom) add_custom ;;
    esac
}

main "$@"