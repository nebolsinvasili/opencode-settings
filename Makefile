SHELL := /bin/bash
.DEFAULT_GOAL := help

.PHONY: help install packages link unlink check free-models models add-provider providers render

help:
	@printf 'Цели:\n'
	@printf '  make install       Установить пакеты и подключить конфигурацию\n'
	@printf '  make packages      Только установить пакеты\n'
	@printf '  make link          Подключить конфигурацию симлинками\n'
	@printf '  make unlink        Удалить симлинки (файлы репозитория не трогаются)\n'
	@printf '  make check         Проверить скрипты и JSON\n'
	@printf '  make free-models   Проверить и включить бесплатные модели OpenCode\n'
	@printf '  make models        Показать доступные модели opencode/*\n'
	@printf '  make add-provider  Добавить провайдера и модели с API-ключом\n'
	@printf '  make providers     Показать добавленных кастомных провайдеров\n'
	@printf '  make render        Применить providers.json к opencode.jsonc\n'

install:
	./install.sh

packages:
	./install.sh --packages-only

link:
	./scripts/link-config.sh

unlink:
	./scripts/link-config.sh --unlink

check:
	./scripts/check.sh

free-models:
	./scripts/free-models.sh --enable

models:
	./scripts/free-models.sh --list

add-provider:
	./scripts/add-provider.sh

providers:
	./scripts/add-provider.sh --list

render:
	./scripts/render-providers.sh