# ~/.zshrc - Kali-style zsh for Ubuntu on WSL (managed by Linux-Terminal-Setup)

setopt autocd interactivecomments magicequalsubst nonomatch notify numericglobsort promptsubst
WORDCHARS=${WORDCHARS//\/}
PROMPT_EOL_MARK=""

# ---- History ---------------------------------------------------------------
HISTFILE=~/.zsh_history
HISTSIZE=50000
SAVEHIST=50000
setopt hist_expire_dups_first hist_ignore_dups hist_ignore_space hist_verify share_history

# ---- Completion (menu select, case-insensitive, colored) -------------------
autoload -Uz compinit && compinit -i -d ~/.cache/zcompdump 2>/dev/null  # Docker Desktop leaves a dangling _docker link when stopped
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}' 'r:|[._-]=* r:|=*'
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
zstyle ':completion:*' group-name ''
zstyle ':completion:*:descriptions' format '%F{blue}-- %d --%f'
zstyle ':completion:*' rehash true

# ---- Key bindings ----------------------------------------------------------
bindkey -e
bindkey '^[[1;5C' forward-word        # Ctrl+Right
bindkey '^[[1;5D' backward-word       # Ctrl+Left
bindkey '^[[H' beginning-of-line      # Home
bindkey '^[[F' end-of-line            # End
bindkey '^[[3~' delete-char           # Delete
bindkey '^H' backward-kill-word       # Ctrl+Backspace
bindkey '^[[A' history-beginning-search-backward   # Up: match typed prefix
bindkey '^[[B' history-beginning-search-forward    # Down

# ---- Kali two-line prompt --------------------------------------------------
# Green for a normal user, red/blue when root.
# Windows drives show as Windows paths (C:\Users\...), Linux paths as usual.
_kpath() {
  local p=$PWD
  if [[ $p == /mnt/[a-z] || $p == /mnt/[a-z]/* ]]; then
    local rest=${p[7,-1]}
    p="${p[6]:u}:${${rest:-/}//\//\\}"
  else
    p=${(%):-%(6~.%-1~/…/%4~.%5~)}
  fi
  print -rn -- ${p//\%/%%}
}
prompt_symbol=㉿
PROMPT=$'%F{%(#.blue.green)}┌──${VIRTUAL_ENV:+($(basename $VIRTUAL_ENV))─}(%B%F{%(#.red.blue)}%n${prompt_symbol}%m%b%F{%(#.blue.green)})-[%B%F{reset}$(_kpath)%b%F{%(#.blue.green)}]\n└─%B%(#.%F{red}#.%F{blue}$)%b%F{reset} '
# Right side: exit code of the last failed command, plus background job count.
RPROMPT=$'%(?.. %? %F{red}%B⨯%b%F{reset})%(1j. %j %F{yellow}%B⚙%b%F{reset}.)'

# Blank line between commands (not before the very first prompt)
precmd() { if [[ -z $_first_prompt ]]; then _first_prompt=1; else print ""; fi }

# ---- Plugins (from apt/dnf) ----------------------------------------------
[[ -f /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh ]] && {
  source /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh
  ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=#7a7a7a'
}
# fzf: Debian/Ubuntu and Fedora/RHEL keep the shell files in different places.
for f in /usr/share/doc/fzf/examples /usr/share/fzf/shell; do
  [[ -f $f/key-bindings.zsh ]] && { source $f/key-bindings.zsh; [[ -f $f/completion.zsh ]] && source $f/completion.zsh; break; }
done
[[ -f /etc/zsh_command_not_found ]] && source /etc/zsh_command_not_found
command -v zoxide >/dev/null && eval "$(zoxide init zsh)"
# Debian names these batcat/fdfind; RHEL uses bat/fd.
command -v batcat >/dev/null && _bat=batcat || _bat=bat
command -v fdfind >/dev/null && _fd=fdfind || _fd=fd
export FZF_DEFAULT_COMMAND="$_fd --type f --hidden --exclude .git"
export FZF_CTRL_T_COMMAND=$FZF_DEFAULT_COMMAND
export FZF_DEFAULT_OPTS='--height 40% --layout=reverse --border --color=bg+:#2a2a2a,pointer:#2f7cf6,hl:#2f7cf6'

# ---- Aliases ---------------------------------------------------------------
if command -v eza >/dev/null; then
  alias ls='eza --group-directories-first --icons=never'
  alias ll='eza -l --git --group-directories-first --time-style=long-iso'
  alias la='eza -la --git --group-directories-first --time-style=long-iso'
  alias tree='eza --tree --level=3'
else
  alias ls='ls --color=auto'; alias ll='ls -lh'; alias la='ls -lah'
fi
command -v $_bat >/dev/null && { alias bat=$_bat; alias cat="$_bat --paging=never --style=plain"; export MANPAGER="sh -c 'col -bx | $_bat -l man -p'"; }
command -v $_fd >/dev/null && alias fd=$_fd
alias grep='grep --color=auto'
alias diff='diff --color=auto'
alias ip='ip --color=auto'
alias top='btop'
alias ..='cd ..'
alias ...='cd ../..'
alias update='sudo apt update && sudo apt full-upgrade -y'
alias c='clear'

# ---- Windows integration ---------------------------------------------------
alias open='explorer.exe'                 # open .  -> current folder in Explorer
alias clip='clip.exe'                     # echo hi | clip
alias win='cd /mnt/c/Users/$USER'         # jump to Windows home
alias desk='cd "$(wslpath "$(powershell.exe -NoProfile -Command "[Environment]::GetFolderPath(\"Desktop\")" | tr -d "\r")")"'
# cd/ls/etc. accept Windows paths: cd C:/Users/jvand  or  cd 'C:\Program Files'
cd() {
  if [[ $# -eq 1 && $1 == [A-Za-z]:* ]]; then builtin cd "$(wslpath -u "$1")"
  else builtin cd "$@"; fi
}
wp() { wslpath -w "${1:-.}"; }             # print a path as a Windows path
alias cmd='cmd.exe /c'                    # run a one-off Windows command
alias pwsh='powershell.exe -NoProfile -Command'
# Metasploit through the Tor-isolated sandbox (same as msfconsole from CMD)
msfconsole() { /mnt/c/Windows/System32/wsl.exe -d Ubuntu -u root -- /usr/local/sbin/msf-tor-run "$@"; }

export EDITOR=nano
export LESS='-R'

# ---- Syntax highlighting (must be loaded last) -----------------------------
[[ -f /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]] && source /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
