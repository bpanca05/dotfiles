  # -----------------
# Zsh configuration
# -----------------
#
# History
#
# Hide Username@Hostname
PS1="%1~ %# "

# History options to prevent duplicates
setopt HIST_IGNORE_DUPS         # Don't record an entry that was just recorded again
setopt HIST_IGNORE_ALL_DUPS     # Delete old recorded entry if a new entry is a duplicate
setopt HIST_SAVE_NO_DUPS        # Don't write duplicate entries in the history file
setopt HIST_FIND_NO_DUPS        # Do not display a line previously found when searching
setopt HIST_EXPIRE_DUPS_FIRST   # Expire duplicate entries first when trimming history
setopt HIST_REDUCE_BLANKS       # Remove superfluous blanks before recording entry

# Enable Extended History like Timestamp and more
setopt EXTENDED_HISTORY

# Share history accross shell
setopt SHARE_HISTORY

# Add custom completions to fpath BEFORE Zim initializes
fpath=(~/.zsh_completions $fpath)
fpath=(~/.zfunc $fpath)

#
# Input/output
#


# Set editor default keymap to emacs (`-e`) or vi (`-v`)
bindkey -e

# Prompt for spelling correction of commands.
setopt CORRECT

# Enable append create option
setopt appendcreate

# Customize spelling correction prompt.
SPROMPT='zsh: correct %F{red}%R%f to %F{green}%r%f [nyae]? '

# Remove path separator from WORDCHARS.
WORDCHARS=${WORDCHARS//[\/]}

# Disable automatic widget re-binding on each precmd. This can be set when
# zsh-users/zsh-autosuggestions is the last module in your ~/.zimrc.
ZSH_AUTOSUGGEST_MANUAL_REBIND=1

# Set what highlighters will be used.
# See https://github.com/zsh-users/zsh-syntax-highlighting/blob/master/docs/highlighters.md
ZSH_HIGHLIGHT_HIGHLIGHTERS=(main brackets)

# ------------------
# Initialize modules
# ------------------

ZIM_HOME=${ZDOTDIR:-${HOME}}/.zim
# Download zimfw plugin manager if missing.
if [[ ! -e ${ZIM_HOME}/zimfw.zsh ]]; then
  if (( ${+commands[curl]} )); then
    curl -fsSL --create-dirs -o ${ZIM_HOME}/zimfw.zsh \
        https://github.com/zimfw/zimfw/releases/latest/download/zimfw.zsh
  else
    mkdir -p ${ZIM_HOME} && wget -nv -O ${ZIM_HOME}/zimfw.zsh \
        https://github.com/zimfw/zimfw/releases/latest/download/zimfw.zsh
  fi
fi
# Install missing modules, and update ${ZIM_HOME}/init.zsh if missing or outdated.
if [[ ! ${ZIM_HOME}/init.zsh -nt ${ZDOTDIR:-${HOME}}/.zimrc ]]; then
  FZF_CTRL_T_COMMAND= FZF_ALT_C_COMMAND= source ${ZIM_HOME}/zimfw.zsh init -q
fi
# Initialize modules.
FZF_CTRL_T_COMMAND= FZF_ALT_C_COMMAND= source ${ZIM_HOME}/init.zsh

# ------------------------------
# Post-init module configuration
# ------------------------------

#
# zsh-history-substring-search
#

zmodload -F zsh/terminfo +p:terminfo
zmodload zsh/zprof


# Bind ^[[A/^[[B manually so up/down works both before and after zle-line-init
for key ('^[[A' '^P' ${terminfo[kcuu1]}) bindkey ${key} history-substring-search-up
for key ('^[[B' '^N' ${terminfo[kcud1]}) bindkey ${key} history-substring-search-down
for key ('k') bindkey -M vicmd ${key} history-substring-search-up
for key ('j') bindkey -M vicmd ${key} history-substring-search-down
unset key

unset zle_bracketed_paste
# }}} End configuration added by Zim install

  # ------------------------------
  #      ✨  A W F U L  ✨
  #       ZSH  CONFIGURATION
  # ------------------------------

## Zsh Defer
#source ${ZIM_HOME}/modules/zsh-defer/zsh-defer.plugin.zsh
#zsh-defer pyenv init - zsh


## Starship Theme init
eval "$(starship init zsh)"

## Aliases
alias sudo='sudo '
alias ls="eza -lgh --icons --group-directories-first --sort=extension"
alias la="exa -lgha --icons --group-directories-first --sort=extension"
alias vi="vim"
alias ff="clear && fastfetch"
alias ii="dolphin ."
alias cls="clear"
alias cat="bat"
alias grep="rg"
alias lad="lazydocker"
alias z="zellij"
alias zk="zellij attach -c"
alias cz="chezmoi"
alias pacfirm="pacman --noconfirm"

# alias openmpt="openmpt123 --ui --repeat -1 --gain 3 --message --filter 2"
# alias tr="trans"
alias windows-up="docker compose --progress=quiet --file ~/.config/winapps/compose.yaml up -d"
alias windows-down="docker compose --progress=quiet --file ~/.config/winapps/compose.yaml down"
# alias lamp="cd ~/Github-Stuff/docker-compose-lamp/"
# alias start-compose="sudo systemctl start docker; docker-compose up -d"
# alias stop-compose="docker-compose down; sudo systemctl stop docker"
# alias ngampus="cd ~/Documents/Tugas\ Kuliah/"

## Backward Kill Word Fix
bindkey '^H' backward-kill-word                                 ## delete previous word with ctrl+backspace
bindkey '^?' backward-delete-char                               ## delete previous character with backspace

## Zsh Suggestions Config
ZSH_AUTOSUGGEST_BUFFER_MAX_SIZE="20"
ZSH_AUTOSUGGEST_HISTORY_IGNORE="?(#c30,)"
bindkey "^[[C" forward-word

## Exports
export PATH=$PATH:$HOME/.local/bin
# export PATH="$HOME/.cargo/bin:$PATH"
# [ "$TERM" = "xterm-kitty" ] && unset TERM && export TERM=xterm-256color
# export QT_SCALE_FACTOR_ROUNDING_POLICY=Round
# export DEFAULT_USER=$USER
# export MANGOHUD=1
# export TERM=xterm
# export QT_QPA_PLATFORM=wayland
# export QT_QPA_PLATFORMTHEME=xdgdesktopportal
# export BAT_THEME=gruvbox-material-dark
# export TERM=xterm-256color
# export DISABLE_LAYER_AMD_SWITCHABLE_GRAPHICS_1=1
# export AMD_VULKAN_ICD=RADV
# export KPIPEWIRE_FORCE_ENCODER=libx264

# set count of Ctrl-D presses
typeset -g IGNOREEOF_TIMES=2

# enable ignore_eof so immediate EOF doesn’t exit
setopt ignore_eof

# initialize remaining count
typeset -g __ignoreeof_remaining

bash_ctrl_d() {
  if [[ $CURSOR -eq 0 && -z $BUFFER ]]; then
    # initialize on first relevant Ctrl-D (or reset when needed)
    if [[ -z $__ignoreeof_remaining ]]; then
      __ignoreeof_remaining=$IGNOREEOF_TIMES
    fi

    (( __ignoreeof_remaining-- ))

    if (( __ignoreeof_remaining <= 0 )); then
      exit
    else
      # show warning
      echo
      echo "Use \"exit\" to leave the shell. (Press Ctrl-D $(( __ignoreeof_remaining )) more times to exit.)"
    fi
  else
    # standard behavior
    zle delete-char-or-list
  fi
}

precmd() {
  unset __ignoreeof_remaining
}


zle -N bash_ctrl_d
bindkey '^D' bash_ctrl_d


if [ -n "$SSH_CONNECTION" ]; then
    /bin/fastfetch
fi

export PATH="$PATH:$(go env GOPATH)/bin"

. "$HOME/.cargo/env"
eval "$(mise activate zsh)"
. "/home/oliviasilence/.acme.sh/acme.sh.env"

# Output plain file via bat (-pp) and copy to clipboard (KDE Plasma: requires wl-clipboard-rs)
cbat() {
    bat -pp "$@" | tee >(wl-copy)
}

