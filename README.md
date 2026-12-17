# opencode-settings

Установка и глобальная настройка OpenCode v2 на Arch Linux. В одном
репозитории: скрипты установки CLI, Desktop и OpenWork, а также глобальные
конфиги, которые подключаются в `~/.config/opencode` симлинками.

## Требования

- Arch Linux с доступом к официальным репозиториям и AUR;
- помощник AUR — `yay` или `paru`;
- `sudo` для установки пакетов;
- `jq` для `make check` (пакет `jq`);
- `pnpm` для Playwright MCP (пакет `pnpm`).

## Быстрый старт

```bash
cd ~/repo/opencode-settings
./install.sh
```

Скрипт установит `opencode` из репозитория `extra`, `opencode-desktop-bin`
и `openwork` из AUR и подключит конфигурацию.

## Что устанавливается

| Компонент       | Пакет                 | Источник          |
| --------------- | --------------------- | ----------------- |
| OpenCode CLI    | `opencode`            | extra             |
| OpenCode CLI β  | `opencode-beta`       | AUR (с `--beta`)  |
| OpenCode Desktop| `opencode-desktop-bin`| AUR               |
| OpenWork        | `openwork`            | AUR               |

OpenWork — десктопное приложение (Tauri), открытая альтернатива Claude
Cowork. Пакет собирается из исходников, поэтому первая установка может
занять время; зависимости подтянет AUR-помощник. Отключить установку
можно флагом `--no-openwork`.

Версия официального CLI может отставать от Desktop. Если нужна свежая
ветка 2.x для обоих, используйте `./install.sh --beta` (при установленном
`opencode` пакет может попросить его заменить).

## Глобальная конфигурация

Источник — каталог `config/`, приёмник — `~/.config/opencode` (или
`$XDG_CONFIG_HOME/opencode`). Каждый файл из `config/` становится
симлинком, поэтому правки в репозитории сразу видны OpenCode.

| Файл / каталог          | Назначение                                      |
| ----------------------- | ----------------------------------------------- |
| `config/opencode.jsonc` | Глобальные настройки сервера и проектов         |
| `config/cli.json`       | Настройки терминального интерфейса (тема, ввод) |
| `config/AGENTS.md`      | Глобальные инструкции для всех агентов          |
| `config/rules.md`       | Обязательные правила MUST/NEVER                 |
| `config/agents/`        | Глобальные агенты (`reviewer`, `docs`)          |
| `config/commands/`      | Глобальные slash-команды                        |
| `config/skills/`        | Каталог для собственных скиллов                 |

Если в приёмнике уже есть обычный файл, он сохраняется рядом с суффиксом
`.bak.<дата>-<время>`. Повторный запуск идемпотентен.

Каталоги `agents/`, `commands/`, `skills/` уже созданы и подключаются
симлинками. Добавляйте свои глобальные агенты, команды и скиллы прямо в
них. Файл `config/AGENTS.md` подхватывается как глобальный `AGENTS.md`,
а `config/rules.md` подключается через `instructions` в
`config/opencode.jsonc`.

### Инструкции, правила и MCP

- `config/AGENTS.md` задаёт стиль общения и работы: агент думает,
  рассуждает, общается и комментирует только на русском, проговаривает
  каждый шаг, следует правилам проектирования, логики и нэйминга.
- `config/rules.md` содержит жёсткие MUST/NEVER: безопасность, git,
  качество кода. Правила подключены автоматически.
- В `config/opencode.jsonc` настроены permissions и policies: shell по
  умолчанию спрашивает подтверждение, безопасные команды чтения, поиска
  (`find`, `fd`, `tree`, `yq`, `sed`, `git grep`) и git-инспекции разрешены,
  локальные скрипты (`./*.sh`, `scripts/*.sh`) запускаются без запроса,
  кроме опасных (`install.sh`, `install-packages.sh`, `add-provider.sh`,
  `free-models.sh --enable`, `link-config.sh`, `render-providers.sh`),
  опасные операции запрещены или требуют подтверждения, внешние каталоги
  запрещены (кроме `/tmp`), приватные ключи запрещены.
- MCP-серверы: `context7` (удалённый, при необходимости авторизуйтесь
  через `/mcps`) и `playwright` (локальный, запускается через
  `pnpm dlx @playwright/mcp@latest`; при первом запуске может скачать
  пакет и браузеры).

## Бесплатные модели OpenCode

Модель по умолчанию — `apimira/deepseek/deepseek-v4.1-flash`; для неё
нужен ключ `APIMIRA_API_KEY` в окружении службы OpenCode. Бесплатные
модели каталога `opencode/*` остаются доступными в `/models` без
API-ключа.

Бесплатные модели скрываются, только если служба запущена с
`OPENCODE_DISABLE_FREE_MODELS=1` (или переменная задана в окружении).
Проверить и снять эту настройку:

```bash
make free-models   # проверка + снятие блокировки в конфигурации службы
make models        # список доступных моделей opencode/*
```

Учтите: часть бесплатных моделей может использовать запросы для обучения
или иметь ограничения по регионам — подробности в
[документации Console](https://opencode.ai/docs/console/models/#free-models).

## Модели с API-ключом

Интерактивное добавление провайдера и моделей:

```bash
make add-provider
# или напрямую
./scripts/add-provider.sh
```

Скрипт поддерживает два варианта:

1. **Встроенный провайдер** из каталога (`openai`, `anthropic`,
   `openrouter`, `google`, `xai`, `mistral` и т.п.). Нужен ID провайдера и
   API-ключ. Модели появятся в `/models` автоматически.
2. **Свой OpenAI-совместимый провайдер**. Нужны ID, `baseURL`, список ID
   моделей и API-ключ. Описание попадёт в `providers/providers.json`, а
   затем в `config/opencode.jsonc`.

Встроенный провайдер можно добавить и без интерактива:

```bash
./scripts/add-provider.sh --builtin openai
```

Скрипт сам определит имя переменной окружения по каталогу models.dev
(переопределяется через `--env`), скроет ввод ключа и сохранит его в
службе.

Пример для своего провайдера без интерактива (ключ берётся из переменной
окружения, чтобы не попасть в историю shell):

```bash
export ACME_KEY='...'
./scripts/add-provider.sh --custom acme \
  --name Acme --base-url https://api.example.com/v1 \
  --models coder,fast --key-env ACME_KEY
```

Ключи сохраняются в окружении службы OpenCode
(`opencode service set env`), а в конфигурации используется подстановка
`{env:ИМЯ}`. В git ключи не попадают. Сохранение ключа перезапускает
фоновую службу — это ожидаемо, TUI переподключается автоматически.
Для OAuth-провайдеров (GitHub Copilot, ChatGPT и т.п.) используйте
`/connect` в OpenCode.

Управление:

```bash
make providers                          # список кастомных провайдеров
./scripts/add-provider.sh --list        # то же
./scripts/add-provider.sh --remove acme # удалить провайдера из конфига
make render                             # применить providers.json к opencode.jsonc
```

После добавления проверьте каталог и выберите модель:

```bash
opencode models | grep '^acme/'
```

 Если меняли `providers/providers.json` вручную, выполните `make render`
(или `make link` — он делает это автоматически).

## Команды

```bash
make               # справка
make install       # пакеты + конфигурация
make packages      # только пакеты
make link          # только конфигурация
make unlink        # удалить симлинки
make check         # синтаксис Bash и валидация JSON
make free-models   # проверить и включить бесплатные модели
make models        # показать модели opencode/*
make add-provider  # добавить провайдера и модели с API-ключом
make providers     # список кастомных провайдеров
make render        # применить providers.json к opencode.jsonc
```

Опции `install.sh`:

```text
--beta           CLI из AUR (opencode-beta) вместо официального opencode
--no-cli         не устанавливать CLI
--no-desktop     не устанавливать Desktop
--no-openwork    не устанавливать OpenWork
--desktop-only   только Desktop
--link-only      только подключить конфигурацию
--packages-only  только установить пакеты
```

## Обновление

```bash
yay -Syu            # пакеты
git -C ~/repo/opencode-settings pull   # конфигурация
```

Настройки из `config/` применяются без перезапуска; если интерфейс не
подхватил изменения, выполните `/reload` в OpenCode.

## Удаление

```bash
make unlink
sudo pacman -Rns opencode opencode-desktop-bin openwork
```

`make unlink` удаляет только ссылки, ведущие в этот репозиторий; обычные
файлы и резервные копии остаются на месте.

## Документация

- Конфигурация: <https://opencode.ai/docs/config/>
- Настройки CLI: <https://opencode.ai/docs/cli/config/>
- Установка: <https://opencode.ai/docs/>