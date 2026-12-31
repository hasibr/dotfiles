# ---------- zsh configuration ----------

# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
# Initialization code that may require console input (password prompts, [y/n]
# confirmations, etc.) must go above this block; everything else may go below.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# Path to oh-my-zsh installation.
export ZSH="$HOME/.oh-my-zsh"
# Set name of the theme to load
ZSH_THEME="powerlevel10k/powerlevel10k"

source_if_exists () {
    if test -r "$1"; then
        source "$1"
    fi
}

# Custom ZSH configuration that will not be checked into source control
source_if_exists "$HOME/.env.sh"
# History size (oh-my-zsh's lib/history.zsh keeps these, as they are above its minimums)
HISTSIZE=50000
SAVEHIST=100000
# Git utility functions (e.g. pretty git log)
source_if_exists "$DOTFILES/zsh/config/git.zsh"
# fzf, command-line fuzzy finder
# Set up fzf key bindings and fuzzy completion
source <(fzf --zsh)

eval "$(zoxide init zsh)"

# oh-my-zsh auto-update behavior
# zstyle ':omz:update' mode disabled  # disable automatic updates
# zstyle ':omz:update' mode auto      # update automatically without asking
zstyle ':omz:update' mode reminder  # just remind me to update when it's time
# Uncomment the following line to change how often to auto-update (in days).
# zstyle ':omz:update' frequency 13

# Which plugins would you like to load?
# Standard plugins can be found in $ZSH/plugins/
# Custom plugins may be added to $ZSH_CUSTOM/plugins/
# Example format: plugins=(rails git textmate ruby lighthouse)
# Add wisely, as too many plugins slow down shell startup.
plugins=(
	git
	zsh-autosuggestions
	zsh-syntax-highlighting
	mise # Runs `mise activate zsh` (loads tools and env vars) and sets up completions
)

source_if_exists "$ZSH/oh-my-zsh.sh"

# oh-my-zsh turns on share_history; keep each session's history separate
# (new commands are still written to the file immediately via inc_append_history).
unsetopt share_history
setopt inc_append_history

# ---------- User configurations ----------

# Preferred editor for local and remote sessions
# if [[ -n $SSH_CONNECTION ]]; then
#   export EDITOR='vim'
# else
#   export EDITOR='mvim'
# fi

export VISUAL=nvim
export EDITOR=nvim

# k9s configuration
# Path to the k9s configuration folder
export K9S_CONFIG_DIR="$HOME/.config/k9s"

# Path
# Add tee-clc directory to enable "tf" command
export PATH="$PATH:$HOME/.tee-clc"
# Add Rancher Desktop to path
export PATH="$PATH:$HOME/.rd/bin"
# Add dotnet tools directory to path
export PATH="$PATH:$HOME/.dotnet/tools"
# Add GOPATH to the path
export PATH="$PATH:${GOPATH:-$HOME/go}/bin"
# Add postgresql@17 (psql) to path
export PATH="$PATH:/opt/homebrew/opt/postgresql@17/bin"
export PATH="$PATH:$HOME/.local/bin"

# ----- Personal aliases
# Set personal aliases, overriding those provided by oh-my-zsh libs,
# plugins, and themes. Aliases can be placed here, though oh-my-zsh
# users are encouraged to define aliases within the ZSH_CUSTOM folder.
# For a full list of active aliases, run `alias`.
source_if_exists "$DOTFILES/zsh/config/aliases.zsh"
# -----

# ----- Section below is managed by other applications

# >>> mamba initialize >>>
# !! Contents within this block are managed by 'mamba shell init' !!
export MAMBA_EXE='/opt/homebrew/opt/micromamba/bin/mamba';
export MAMBA_ROOT_PREFIX='/Users/hasibr/mamba';
__mamba_setup="$("$MAMBA_EXE" shell hook --shell zsh --root-prefix "$MAMBA_ROOT_PREFIX" 2> /dev/null)"
if [ $? -eq 0 ]; then
    eval "$__mamba_setup"
else
    alias mamba="$MAMBA_EXE"  # Fallback on help from mamba activate
fi
unset __mamba_setup
# <<< mamba initialize <<<

# To customize prompt, run `p10k configure` or edit ~/.p10k.zsh.
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh
