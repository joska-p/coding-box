#!/usr/bin/env bash
set -euo pipefail

echo "==> 1. Paquets système (CLI agents, créatif de base, dépendances)"
sudo apt-get update
sudo apt-get install -y --no-install-recommends \
  ripgrep \
  fd-find \
  jq \
  fzf \
  bat \
  tree \
  unzip \
  ffmpeg \
  imagemagick

echo "==> 1.5. Copie des configs shell (.zshrc et .p10k.zsh)"
cp /workspace/.zshrc "$HOME/.zshrc"
cp /workspace/.p10k.zsh "$HOME/.p10k.zsh"
cp /workspace/.gitconfig "$HOME/.gitconfig"

# Lien pratique pour fd et bat si nommés fdfind / batcat sur Debian
mkdir -p "$HOME/.local/bin"
command -v fd >/dev/null 2>&1 || ln -sf "$(command -v fdfind)" "$HOME/.local/bin/fd"
command -v bat >/dev/null 2>&1 || ln -sf "$(command -v batcat)" "$HOME/.local/bin/bat"

echo "==> 2. Installation de uv (Python)"
if ! command -v uv >/dev/null 2>&1; then
  curl -LsSf https://astral.sh/uv/install.sh | sh
fi
export PATH="$HOME/.local/bin:$PATH"
uv python install --default

echo "==> 3. Installation de Rust (rustup)"
if ! command -v cargo >/dev/null 2>&1; then
  curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y --no-modify-path
fi
export PATH="$HOME/.cargo/bin:$PATH"
rustup component add clippy rustfmt rust-analyzer

# echo "==> 4. Installation de Node / TypeScript / Vite+"
# if ! command -v vp >/dev/null 2>&1; then
#   # Installe la CLI Vite+ (qui gère l'environnement runtime/toolchain Vite+ et les projets Vite)
#   curl -fsSL https://vite.plus | sh || true
# fi

echo "==> 5. Installation de Oh My Zsh + Powerlevel10k + plugins"
if [ ! -d "$HOME/.oh-my-zsh" ]; then
  RUNZSH=no CHSH=no KEEP_ZSHRC=yes \
    sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
fi

ZSH_CUSTOM="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"
if [ ! -d "$ZSH_CUSTOM/themes/powerlevel10k" ]; then
  git clone --depth=1 https://github.com/romkatv/powerlevel10k.git "$ZSH_CUSTOM/themes/powerlevel10k"
fi
if [ ! -d "$ZSH_CUSTOM/plugins/zsh-autosuggestions" ]; then
  git clone --depth=1 https://github.com/zsh-users/zsh-autosuggestions "$ZSH_CUSTOM/plugins/zsh-autosuggestions"
fi
if [ ! -d "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting" ]; then
  git clone --depth=1 https://github.com/zsh-users/zsh-syntax-highlighting.git "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting"
fi

sudo chsh -s "$(command -v zsh)" "$(whoami)"

echo "==> Terminé ! Ouvre un nouveau shell zsh (exec zsh) pour charger Powerlevel10k."
