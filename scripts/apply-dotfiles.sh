#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DOTFILES_DIR="${SCRIPT_DIR}/../dotfiles"

ln -sf "${DOTFILES_DIR}/.zshrc" "${HOME}/.zshrc"
ln -sf "${DOTFILES_DIR}/.p10k.zsh" "${HOME}/.p10k.zsh"
ln -sf "${DOTFILES_DIR}/.gitconfig" "${HOME}/.gitconfig"

echo "Dotfiles liés depuis ${DOTFILES_DIR} vers ${HOME}"
