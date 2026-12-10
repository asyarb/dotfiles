# If not running interactively, don't do anything
[[ $- != *i* ]] && return

# --- Ghostty shell integration -----------------------------------------------
# Ghostty starts bash, which ~/.bashrc swaps for zsh, so Ghostty's automatic
# zsh integration never loads. Load it by hand: it reports the current
# directory, so new tabs, splits and windows open where you are.
if [[ -n $GHOSTTY_RESOURCES_DIR ]]; then
  source "$GHOSTTY_RESOURCES_DIR/shell-integration/zsh/ghostty-integration"
fi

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

# --- Transient prompt --------------------------------------------------------
# Once a command runs, its prompt collapses to just ❯; only the line you're
# typing on shows the full prompt. Starship has no native zsh transience.
if (( $+commands[starship] )) && [[ -n $PROMPT ]]; then
  _starship_full_prompt=$PROMPT
  _starship_full_rprompt=$RPROMPT

  _transient_prompt_collapse() {
    PROMPT='$(starship module character --status="${STARSHIP_CMD_STATUS:-0}")'
    RPROMPT=''
    zle && zle reset-prompt
  }

  _transient_prompt_restore() {
    PROMPT=$_starship_full_prompt
    RPROMPT=$_starship_full_rprompt
  }

  autoload -Uz add-zle-hook-widget add-zsh-hook
  add-zle-hook-widget line-finish _transient_prompt_collapse
  add-zsh-hook precmd _transient_prompt_restore

  # Ctrl+C aborts the line without line-finish, so collapse there too
  TRAPINT() {
    zle && _transient_prompt_collapse
    return $(( 128 + $1 ))
  }
fi

# --- History (on top of Omarchy's) -------------------------------------------
setopt hist_save_no_dups
setopt hist_find_no_dups

# --- Completion styling ------------------------------------------------------
# fzf-tab replaces zsh's own completion menu
zstyle ':completion:*' menu no
zstyle ':fzf-tab:complete:cd:*' fzf-preview 'eza -1 --color=always --icons $realpath'

# --- Ghostty split navigation ------------------------------------------------
# ctrl+h/j/k/l at the prompt moves to the neighbouring Ghostty split, like
# Neovim does at its edge (nvim lua/platform/ghostty.lua). Ghostty can't be told
# to change focus, so Hyprland presses the ctrl+alt+arrow chord that
# omarchy/ghostty/config binds to goto_split. Programs you run get the keys.
if [[ $TERM_PROGRAM == ghostty && -n $HYPRLAND_INSTANCE_SIGNATURE && -z $SSH_CONNECTION ]] \
  && (( $+commands[hyprctl] )); then
  _ghostty_focus_split() {
    local key=${WIDGET#ghostty-focus-}
    hyprctl eval "
local key = { mods = 'CTRL ALT', key = '$key' }
hl.dispatch(hl.dsp.send_key_state({ mods = key.mods, key = key.key, state = 'down' }))
hl.timer(function()
  hl.dispatch(hl.dsp.send_key_state({ mods = key.mods, key = key.key, state = 'up' }))
end, { timeout = 50, type = 'oneshot' })" >/dev/null 2>&1 &!
  }
  for _key _arrow in h Left j Down k Up l Right; do
    zle -N ghostty-focus-$_arrow _ghostty_focus_split
    bindkey "^$_key" ghostty-focus-$_arrow
  done
  unset _key _arrow
fi

# --- Aliases (override Omarchy's here) ---------------------------------------
alias lg="lazygit"
alias dc="docker compose"
alias zed="zeditor"
