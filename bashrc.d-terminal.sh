# /etc/profile.d/zz-terminal.sh - small extras on top of the stock AlmaLinux bash,
# for every user. The prompt is the distro default from /etc/bashrc:  [user@host dir]$
[ -n "$BASH_VERSION" ] && [[ $- == *i* ]] || return 0

HISTSIZE=50000
HISTFILESIZE=50000
HISTCONTROL=ignoreboth:erasedups
shopt -s histappend

# Up/Down search history for what you have already typed.
bind '"\e[A": history-search-backward' 2>/dev/null
bind '"\e[B": history-search-forward' 2>/dev/null

# fzf: Ctrl+R fuzzy history, Ctrl+T fuzzy file picker.
[ -f /usr/share/fzf/shell/key-bindings.bash ] && . /usr/share/fzf/shell/key-bindings.bash
# zoxide: "z part-of-folder" jumps to a folder you have visited.
command -v zoxide >/dev/null && eval "$(zoxide init bash)"

# Windows integration
alias open='explorer.exe'
alias clip='clip.exe'
alias desk='cd "$(wslpath "$(powershell.exe -NoProfile -Command "[Environment]::GetFolderPath(\"Desktop\")" | tr -d "\r")")"'
# cd accepts Windows paths: cd C:/Users  or  cd 'C:\Program Files'
cd() {
  if [ $# -eq 1 ] && [[ $1 == [A-Za-z]:* ]]; then builtin cd "$(wslpath -u "$1")"
  else builtin cd "$@"; fi
}
wp() { wslpath -w "${1:-.}"; }   # print a path in Windows form

# Metasploit through the Tor-isolated Ubuntu sandbox
msfconsole() { /mnt/c/Windows/System32/wsl.exe -d Ubuntu -u root -- /usr/local/sbin/msf-tor-run "$@"; }
