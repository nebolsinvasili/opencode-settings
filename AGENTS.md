# AGENTS.md

Проект для установки OpenCode v2 на Arch Linux и хранения глобальной
конфигурации. Bash без системы сборки и тестов; проверка — `make check`.

## Структура

- `install.sh` — точка входа: пакеты + подключение конфигурации, флаги
  `--link-only` и `--packages-only`.
- `scripts/install-packages.sh` — установка `opencode` (extra),
  `opencode-desktop-bin` и `openwork` (AUR); `--beta` переключает CLI на
  AUR-пакет `opencode-beta`, `--no-openwork` отключает OpenWork. Имена
  пакетов задаются здесь.
- `scripts/link-config.sh` — симлинки каждого элемента `config/` в
  `${XDG_CONFIG_HOME:-$HOME/.config}/opencode`; `--unlink` удаляет только
  ссылки, ведущие в этот репозиторий.
- `scripts/free-models.sh` — проверка бесплатных моделей `opencode/*`,
  список и снятие `OPENCODE_DISABLE_FREE_MODELS` в конфигурации службы
  (`--check`, `--list`, `--enable`). `install.sh` вызывает `--enable`
  после подключения конфигурации.
- `scripts/add-provider.sh` — интерактивное добавление провайдеров и
  моделей с API-ключом: встроенных из каталога (ключ в env службы) и
  кастомных OpenAI-совместимых (запись в `providers/providers.json`).
  Ключи сохраняются через `opencode service set env`, в конфиге —
  `{env:...}`; секреты в репозиторий не попадают.
  `opencode service set env` сам перезапускает службу; не вызывайте
  `service restart` повторно.
- `scripts/render-providers.sh` — переносит `providers/providers.json`
  в блок между маркерами `// providers:begin` и `// providers:end` в
  `config/opencode.jsonc`. Вызывается из `link-config.sh` и
  `add-provider.sh`; вручную — `make render`.
- `providers/providers.json` — реестр кастомных провайдеров (строгий JSON,
  без секретов), источник для блока провайдеров.
- `scripts/check.sh` — `bash -n` для всех скриптов, `jq` для `cli.json` и
  для `opencode.jsonc` после удаления строк-комментариев, проверка наличия
  глобальных инструкций, правил, агентов, команд и каталога скиллов.
- `lib/common.sh` — цвета, `log_*`, `die`, `require_command`, `aur_helper`,
  `backup_path`. Подключается через guard.
- `config/opencode.jsonc` — глобальные настройки OpenCode (JSONC,
  комментарии только целыми строками, без висячих запятых — так их
  проверяет `check.sh`). Модель по умолчанию —
  `apimira/deepseek/deepseek-v4.1-flash` (нужен `APIMIRA_API_KEY` в
  окружении службы); бесплатные модели `opencode/*` остаются включёнными.
  В файле также настроены `instructions`, permissions, policies, MCP и
  остальные глобальные параметры.
- `config/AGENTS.md` — глобальные инструкции (английский текст): строго
  русский язык размышлений и общения, проговаривание каждого шага, правила
  проектирования, логики и нэйминга.
- `config/rules.md` — жёсткие правила MUST/NEVER; подключается через
  `instructions` в `config/opencode.jsonc`.
- `config/agents/` — глобальные агенты (`reviewer.md`, `docs.md`).
- `config/commands/` — глобальные команды (`review.md`, `test.md`,
  `commit.md`).
- `config/skills/` — каталог для собственных скиллов (пока пустой).
- Блок между `// providers:begin` и `// providers:end` в
  `config/opencode.jsonc` генерируется `render-providers.sh`. Не
  редактируйте его вручную: меняйте `providers/providers.json`.
- Секреты и API-ключи не хранить в репозитории. Использовать
  `opencode service set env` и подстановку `{env:VAR}` в конфиге.
- `config/cli.json` — настройки TUI (строгий JSON).

## Соглашения

- Скрипты — только Bash, `set -euo pipefail`, комментарии, сообщения и
  справка на русском.
- Пути не хардкодить: `SCRIPT_DIR` от `BASH_SOURCE[0]`, корень проекта —
  `$SCRIPT_DIR/..`.
- Точки входа заканчиваются на `main "$@"`; общие функции — в `lib/common.sh`.
- Конфигурацию не копировать, а только симлинковать: источник истины —
  `config/` в репозитории.
- Глобальные инструкции и правила (`config/AGENTS.md`, `config/rules.md`)
  пишутся на английском; агент думает, рассуждает, общается и комментирует
  только на русском.
- Перед изменением конфигов сверяться с документацией
  <https://opencode.ai/docs/config/> и <https://opencode.ai/docs/cli/config/>;
  не добавлять поля, которых нет в схеме.
- Существующие файлы в приёмнике не удалять: `link-config.sh` делает
  резервную копию с суффиксом `.bak.<дата>-<время>`.

## Проверка

```bash
make check
```

Установка пакетов требует сети и `sudo`; в неинтерактивной среде её не
запускать. Проверить подключение конфигурации можно через `make link` и
`ls -l ~/.config/opencode`.