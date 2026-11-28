# --- Powerlevel10k instant prompt (keep at top) ---
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# --- Oh My Zsh ---
export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME="powerlevel10k/powerlevel10k"
plugins=(
  git
  zsh-autosuggestions
  zsh-syntax-highlighting
  python
)
source "$ZSH/oh-my-zsh.sh"

# --- p10k config ---
[[ -f "$HOME/.p10k.zsh" ]] && source "$HOME/.p10k.zsh"

# --- PATH (uv, Cargo, local binaries) ---
export PATH="$HOME/.local/bin:$HOME/.cargo/bin:$PATH"

# --- General ---
export HISTSIZE=50000
export SAVEHIST=100000
setopt HIST_IGNORE_DUPS HIST_IGNORE_ALL_DUPS SHARE_HISTORY

# --- Aliases ---
alias ll='ls -lah --color=auto'
alias gs='git status'
alias gp='git push'
alias gl='git pull'
alias py='uv run python'
alias ipy='uv run --with ipython ipython'
alias jl='uv run --with jupyterlab jupyter lab --no-browser --port=8888'
alias serve='npx serve'
