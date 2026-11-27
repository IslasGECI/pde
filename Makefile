all: tests

SHELL := /bin/bash

.PHONY: \
	all \
	install_tree_sitter \
	test_docker_installed_versions \
	test_os_version \
	tests

install_tree_sitter:
	npm install --global tree-sitter-cli
	tree-sitter --version

test_docker_installed_versions:
	Rscript -e "packageVersion('languageserver')" | egrep "0\.[0-9]+\.[0-9]{2}"
	apt-cache policy fd-find | grep "Installed: 10"
	apt-cache policy python3-venv | grep "Installed: 3.14"
	apt-cache policy ripgrep | grep "Installed: 15"
	apt-cache policy universal-ctags | grep "Installed: 6"
	apt-cache policy wget | grep "Installed: 1"
	\. "${HOME}/.nvm/nvm.sh" && node --version | grep "v22"
	\. "${HOME}/.nvm/nvm.sh" && npm --version | grep "^10"
	nvim --version | grep "NVIM v0.12"
	pip freeze | grep rope==1

test_os_version:
	cat /etc/os-release | grep "26.04"
	cat /etc/os-release | grep "Resolute Raccoon"
	cat /etc/os-release | grep "LTS"

tests: \
		test_docker_installed_versions \
		test_os_version
