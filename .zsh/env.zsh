# XDG (Cross Desktop Group) Environment
export XDG_CONFIG_HOME="$HOME/.config"
export XDG_CACHE_HOME="$XDG_CONFIG_HOME/cache"
export PATH="$HOME/.local/bin:$PATH"

# +-------------------------------------------------------------------------+
# | zle options https://zsh.sourceforge.io/Doc/Release/Options.html#Options |
# +-------------------------------------------------------------------------+
bindkey '^j' history-search-backward
bindkey '^k' history-search-forward

# History
HISTSIZE=10000
HISTFILE=~/.zsh_history
HISTFILESIZE=10000
SAVEHIST=$HISTSIZE
HISTDUPE=erase
HISTCONTROL=ignoreboth
setopt extended_history
setopt inc_append_history
setopt append_history
setopt hist_ignore_all_dups   # ignore duplicated commands history list
setopt hist_ignore_dups       # ignore duplicated commands history list
setopt hist_ignore_space      # ignore commands that start with space
setopt hist_verify            # show command with history expansion to user before running it
setopt auto_list
setopt auto_param_slash
setopt no_case_glob no_case_match
setopt globdots
setopt extended_glob
setopt interactive_comments

# Check arch then set homebrew prefix accordingly
case "$(uname -m)" in
    x*)
        if [[ $TERM = xterm-256color ]]; then
          HOMEBREW_PREFIX=/opt/homebrew
	else
          HOMEBREW_PREFIX=/usr/local
	fi
        ;;
    arm*)
        HOMEBREW_PREFIX=/opt/homebrew
        ;;
esac

export PATH="$HOMEBREW_PREFIX/bin:$PATH"

if /usr/libexec/java_home -v 21 >/dev/null 2>&1; then
  export JAVA_HOME="$(/usr/libexec/java_home -v 21)"
  export PATH="$JAVA_HOME/bin:$PATH"
fi

if [[ -x "$HOMEBREW_PREFIX/bin/brew" && -z "$HOMEBREW_SHELLENV_DONE" ]]; then
  export HOMEBREW_SHELLENV_DONE=1
  eval "$("$HOMEBREW_PREFIX/bin/brew" shellenv)"
fi

# # Try starship
# eval "$(starship init zsh)"

# oh-my-posh — theme config lives in ruck-work (private: work kubectl context aliases)
# skipped when oh-my-posh isn't installed
if command -v oh-my-posh >/dev/null 2>&1 && [[ $TERM_PROGRAM != "Apple Terminal" ]]; then
  _omp_config="$HOME/ruck-work/zsh/oh-my-posh.omp.json"
  if [[ -f $_omp_config ]]; then
    eval "$(oh-my-posh init zsh --config "$_omp_config")"
  else
    eval "$(oh-my-posh init zsh)"
  fi
  unset _omp_config
fi

# Autosuggestions in terminal
source "$HOMEBREW_PREFIX/share/zsh-autosuggestions/zsh-autosuggestions.zsh"

# autocomplete hidden files
_comp_options+=(globdots)
export ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE="fg=#69cfd2,bold,underline"
# suggest from history first, then fall back to tab-completion matches —
# crucial on a fresh machine where history is still thin
ZSH_AUTOSUGGEST_STRATEGY=(history completion)

# Fast syntax highlightjng
source "$HOMEBREW_PREFIX/opt/zsh-fast-syntax-highlighting/share/zsh-fast-syntax-highlighting/fast-syntax-highlighting.plugin.zsh"

# Set up fzf key bindings and fuzzy completion
source <(fzf --zsh)

# kubectl autocomplete
source <(kubectl completion zsh)

# openshift autocomplete
source <(oc completion zsh)

# yq autocomplete
command -v yq >/dev/null 2>&1 && source <(yq shell-completion zsh)

# codex autocomplete
source <(codex completion zsh)

#+--------------+
#| Path options |
#+--------------+

# Kubectl
export PATH="${KREW_ROOT:-$HOME/.krew}/bin:$PATH"

# Python 3.11
# The original version is saved in .zprofile.pysave
# python: brew python@3.11 (python.org framework PATH removed 2026-12-18)

# Go path
export GOPATH="/Users/rbulkley/go"
export GOBIN="/Users/rbulkley/go/bin"
export PATH="${GOBIN}:${PATH}"

# unpack rucksack if not not built
# [ -z stow "$RUCK" ]


# VIM Environment
export VIMRUNTIME="$HOMEBREW_PREFIX/share/nvim/runtime"
export VIM_CONFIG="$XDG_CONFIG_HOME/nvim"
export EDITOR="nvim"
export VISUAL="nvim"

# Man pager
export MANPAGER="sh -c 'col -bx | bat -l man'"

# GPG Key
export GPG_TTY=$(tty)

# Wezterm
# export WEZTERM_CONFIG_FILE='~/.config/wezterm/wezterm.lua'

# Rust
# Add .bin .cargo/bin /bin and wabt/build to bin
export PATH="$PATH:$HOME/.bin:$HOME/.cargo/bin:$HOME/sandbox/web-assembly-crt/wabt/build:$HOME/.cargo/env"

# WASM HOME
# export WASMTIME_HOME="$XDG_CONFIG_HOME/.wasmtime"
# export PATH="$WASMTIME_HOME/bin:$PATH"

# Wezterm
# export PATH="$PATH:/Applications/WezTerm.app/Contents/MacOS"

# NVM Setup
export NVM_DIR="$HOME/.nvm"
# only load nvm the first time I run node/npm/npx/nvm
_lazy_load_nvm() {
  unset -f node npm npx nvm
  [ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"  # This loads nvm
  [ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"  # This loads nvm bash_completion most important functions
}

node() { _lazy_load_nvm; node "$@"; }
npm()  { _lazy_load_nvm; npm  "$@"; }
npx()  { _lazy_load_nvm; npx  "$@"; }
nvm()  { _lazy_load_nvm; nvm  "$@"; }
#
# autoload -Uz add-zsh-hook
#
# _nvm_chpwd() {
#   # only if nvm is already loaded
#   typeset -f nvm >/dev/null || return
#   [[ -f .nvmrc ]] && nvm use --silent >/dev/null
# }
#
# add-zsh-hook chpwd _nvm_chpwd

# TFSWITCH (terraform version manager)
export TF_PRODUCT=opentofu

#+------------------+
#| JQ Color options |
#+------------------+
#
# Color Pattern: "null:false:true:numbers:strings:arrays:objects:object keys" [0;31:...]
export JQ_COLORS="0;90:0;39:0;39:0;39:0;32:1;39:1;39:1;36"

# Mob timer config
export MOB_TIMER_ROOM=OddIntrovertedTechnologists-84602

RIPGREP_CONFIG_PATH=~/.config/.ripgreprc

export HUMIO_CONFIG_PATH="$HOME/.config/humio-threat/config.toml"

# ghostty +boo
