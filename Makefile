SHELL := /bin/bash
.DEFAULT_GOAL := help

.PHONY: help install packages link unlink check

help:
	@printf 'Цели:\n'
	@printf '  make install   Установить пакеты и подключить конфигурацию\n'
	@printf '  make packages  Только установить пакеты\n'
	@printf '  make link      Подключить конфигурацию симлинками\n'
	@printf '  make unlink    Удалить симлинки (файлы репозитория не трогаются)\n'
	@printf '  make check     Проверить скрипты и JSON\n'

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