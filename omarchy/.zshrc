# If not running interactively, don't do anything
[[ $- != *i* ]] && return

# --- Zinit -------------------------------------------------------------------
ZINIT_HOME="${XDG_DATA_HOME:-${HOME}/.local/share}/zinit/zinit.git"

# Download Zinit, if it's not there yet
if [ ! -d "$ZINIT_HOME" ]; then
   mkdir -p "$(dirname $ZINIT_HOME)"
   git clone https://github.com/zdharma-continuum/zinit.git "$ZINIT_HOME"
fi

source "${ZINIT_HOME}/zinit.zsh"

# Extra completion definitions: must be on fpath before compinit runs below
zinit light zsh-users/zsh-completions

# --- Omarchy defaults --------------------------------------------------------
# zsh options, keybindings, history, and compinit
[[ -f /usr/share/omarchy-zsh/shell/zoptions ]] && source /usr/share/omarchy-zsh/shell/zoptions

# Shared shell config: env, aliases, functions, and tool init
# (mise, starship, zoxide, try, fzf)
[[ -f /usr/share/omarchy-zsh/shell/all ]] && source /usr/share/omarchy-zsh/shell/all

# --- Plugins (after compinit) ------------------------------------------------
# fzf-tab must come before plugins that wrap widgets
zinit light Aloxaf/fzf-tab
zinit light zsh-users/zsh-autosuggestions
zinit light zsh-users/zsh-syntax-highlighting

zinit snippet OMZL::git.zsh
zinit snippet OMZP::git
zinit snippet OMZP::sudo
zinit snippet OMZP::command-not-found

zinit cdreplay -q

# --- History (on top of Omarchy's) -------------------------------------------
setopt hist_save_no_dups
setopt hist_find_no_dups

# --- Completion styling ------------------------------------------------------
# fzf-tab replaces zsh's own completion menu
zstyle ':completion:*' menu no
zstyle ':fzf-tab:complete:cd:*' fzf-preview 'eza -1 --color=always --icons $realpath'

# --- Aliases (override Omarchy's here) ---------------------------------------
alias lg="lazygit"
alias dc="docker compose"
