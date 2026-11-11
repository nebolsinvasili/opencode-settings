# opencode-settings

Установка и глобальная настройка OpenCode v2 на Arch Linux. В одном
репозитории: скрипты установки CLI и Desktop, а также глобальные конфиги,
которые подключаются в `~/.config/opencode` симлинками.

## Требования

- Arch Linux с доступом к официальным репозиториям и AUR;
- помощник AUR — `yay` или `paru`;
- `sudo` для установки пакетов;
- `jq` для `make check` (пакет `jq`).

## Быстрый старт

```bash
cd ~/repo/opencode-settings
./install.sh
```

Скрипт установит `opencode` из репозитория `extra`,
`opencode-desktop-bin` из AUR и подключит конфигурацию.

## Что устанавливается

| Компонент       | Пакет                 | Источник          |
| --------------- | --------------------- | ----------------- |
| OpenCode CLI    | `opencode`            | extra             |
| OpenCode CLI β  | `opencode-beta`       | AUR (с `--beta`)  |
| OpenCode Desktop| `opencode-desktop-bin`| AUR               |

Версия официального CLI может отставать от Desktop. Если нужна свежая
ветка 2.x для обоих, используйте `./install.sh --beta` (при установленном
`opencode` пакет может попросить его заменить).

## Глобальная конфигурация

Источник — каталог `config/`, приёмник — `~/.config/opencode` (или
`$XDG_CONFIG_HOME/opencode`). Каждый файл из `config/` становится
симлинком, поэтому правки в репозитории сразу видны OpenCode.

| Файл                    | Назначение                                      |
| ----------------------- | ----------------------------------------------- |
| `config/opencode.jsonc` | Глобальные настройки сервера и проектов         |
| `config/cli.json`       | Настройки терминального интерфейса (тема, ввод) |

Если в приёмнике уже есть обычный файл, он сохраняется рядом с суффиксом
`.bak.<дата>-<время>`. Повторный запуск идемпотентен.

Чтобы добавить свои глобальные агенты, команды или скиллы, создайте в
`config/` каталоги `agents/`, `commands/`, `skills/` — они тоже будут
подключены симлинками.

## Бесплатные модели OpenCode

По умолчанию выбрана бесплатная модель `opencode/deepseek-v4.1-flash-free`.
Другие бесплатные модели каталога `opencode/*` доступны в `/models` без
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
```

Опции `install.sh`:

```text
--beta           CLI из AUR (opencode-beta) вместо официального opencode
--no-cli         не устанавливать CLI
--no-desktop     не устанавливать Desktop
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
sudo pacman -Rns opencode opencode-desktop-bin
```

`make unlink` удаляет только ссылки, ведущие в этот репозиторий; обычные
файлы и резервные копии остаются на месте.

## Документация

- Конфигурация: <https://opencode.ai/docs/config/>
- Настройки CLI: <https://opencode.ai/docs/cli/config/>
- Установка: <https://opencode.ai/docs/>