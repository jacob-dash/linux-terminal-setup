KALI-INSPIRED LINUX TERMINAL
==========================
Windows Terminal + Ubuntu on WSL 2, with a charcoal color palette, matching
title bar and active tab, darker inactive tabs, and a two-line Bash prompt.
Background opacity is 85% (15% transparent), with acrylic blur disabled.
Cascadia Mono 12pt, block cursor, and comfortable padding complete the style.
This reproduces the terminal style; it does not install the Kali desktop.

INSTALL / REAPPLY
Requires Windows Terminal and an existing Ubuntu WSL distribution.
From PowerShell in this folder:
  powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\Install-Theme.ps1
For another Bash-based WSL distribution, add: -Distro Debian
The installer merges the theme into existing settings, preserves unrelated
profiles/keybindings, makes Command Prompt the default (use -DefaultToLinux for Linux), and updates
only the marked prompt block in .bashrc. Re-running replaces that block.
Appearance defaults apply to all profiles unless individually overridden.

FILES IN THE REPOSITORY
  theme.json          Color palette, window/tab theme, appearance defaults
  prompt.bash         Bash prompt block, with no extra dependencies
  Install-Theme.ps1   Installer that detects your Linux home directory
  .gitignore          Excludes local full snapshots and backups

TRANSPARENCY / COLORS
Windows Terminal > Settings > Defaults > Appearance > Background opacity.
Lower opacity is more transparent; 100 is opaque. Enable acrylic for blur.
Title bar colors are in theme.json under themes > tabRow and themes > tab.
To change the saved setup, edit theme.json and rerun the installer.
Open a new window after applying settings to reload the entire theme.

RESTORE
Each installer run saves settings.json and bashrc in backups/install-TIMESTAMP.
Copy those two files back to the live paths below to restore that run.
Close Terminal windows first to avoid concurrent settings changes.

LOCAL FILES ON THE ORIGINAL PC (EXCLUDED FROM GIT)
  terminal-settings.json  Full current Windows Terminal settings snapshot
  ubuntu-bashrc          Full Bash startup snapshot from initial setup
  Apply-Setup.ps1        Reapply full snapshots; -RestoreOriginal restores originals
  backups/               Original settings and subsequent backups
The original full snapshots target the original PC and user. Restoring them
replaces entire files; the portable Install-Theme.ps1 merges the style instead.

LIVE PATHS
Terminal: %LOCALAPPDATA%\Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\settings.json
Bash: ~/.bashrc inside your selected WSL distribution
Windows access: \\wsl.localhost\DISTRO\home\USERNAME\.bashrc

BASIC LINUX COMMANDS
  pwd                      Show current folder
  ls -la                   List files, including hidden files
  cd ~                     Go to your Linux home
  cd /mnt/c/Users           Access Windows user folders
  explorer.exe .           Open current folder in Windows Explorer
  sudo apt update          Refresh package lists
  exit                     Close the Linux shell
METASPLOIT FROM CMD
Command Prompt is the default shell; all charcoal styling stays enabled.
Metasploit runs in Ubuntu WSL and is launched from CMD with:
  msfconsole
Exit Metasploit with: exit
The launcher is installed in %USERPROFILE%\.local\bin, which must be on PATH.
On another PC, install Metasploit in Ubuntu first using Rapid7's installer:
  https://docs.metasploit.com/docs/using-metasploit/getting-started/nightly-installers.html
Install the Tor isolation first (see METASPLOIT-TOR.txt), then copy msfconsole.cmd to a Windows PATH directory.
It targets Ubuntu and the restricted /usr/local/sbin/msf-tor-run helper.
The theme installer does not install Metasploit. It remains an optional tool.

TOR ROUTING UPDATE
See METASPLOIT-TOR.txt for installation, scope, compatibility, and verification.
The launcher uses an isolated account with TCP/DNS through Tor.
Run msfconsole --self-test to check Tor/DNS and blocked protocol enforcement.
Local PostgreSQL at 127.0.0.1:5432 bypasses Tor.
Public IPv4 UDP and echo-only ping now use RiseupVPN OVER TOR, verified from
the actual sandbox. No paid account, manual gateway list, or direct fallback
is configured. Certificates and gateway selection are maintained automatically.
Use msfconsole --check-private to verify UDP/ping, --check-riseup for the
bound transport probes, and --disable-riseup to return to Tor-only networking.
The failed Lokinet/Session Router free-exit option remains disabled.
Extended coverage is installed: normal-mode IPv6 TCP through Tor, IPv4 raw
SYN/ICMP in msfconsole --raw, and a Tor-only onion callback on port 4444.
Use --check-ipv6, --check-raw, and --callback-address for those paths. Raw
routing and gateway retries are automatic after selecting --raw. Callbacks
require a Tor-capable remote client; generic direct callbacks stay blocked.
IPv6 UDP/ICMPv6, raw IPv6, and physical LAN discovery remain blocked.
See METASPLOIT-TOR.txt for installation, exact tests, and remaining limits.

LINUX-ONLY MODE (zsh, Kali-style)
Windows Terminal now opens Ubuntu by default and hides PowerShell, CMD, Azure
and the VS developer profiles (hidden, not deleted). Terminal is also the
default console, so anything that opens cmd/PowerShell uses this same window.
  Apply:   powershell -NoProfile -ExecutionPolicy Bypass -File .\Set-LinuxOnly.ps1
  Undo:    powershell -NoProfile -ExecutionPolicy Bypass -File .\Set-LinuxOnly.ps1 -Restore
Shell: zsh with the classic CentOS prompt ([user@host folder]$) (zshrc -> ~/.zshrc), installed via:
  sudo apt install zsh zsh-autosuggestions zsh-syntax-highlighting fzf bat eza \
       zoxide ripgrep fd-find btop tldr neofetch command-not-found
  chsh -s /usr/bin/zsh
Back to bash: chsh -s /bin/bash   (the bash prompt block is still in ~/.bashrc)

  Grey suggestion while typing   Right arrow accepts it
  Up/Down                        History matching what you have typed
  Ctrl+R / Ctrl+T                Fuzzy-search history / files (fzf)
  Tab                            Arrow-key completion menu
  z <part-of-folder>             Jump to a folder you have visited (zoxide)
  ls, ll, la, tree               eza listings with git status
  cat / bat                      Syntax-highlighted file view
  rg / fd                        Fast text search / file search
  top (btop), tldr <cmd>, neofetch
  open .  clip  win  cmd <x>     Explorer, clipboard, Windows home, run CMD
  msfconsole                     Same Tor-isolated sandbox as from CMD

CMD -> LINUX
Win+R "cmd", "kali" or "linux" opens the Linux terminal (AlmaLinux). A CMD AutoRun hook
(cmd-to-linux.cmd, copied to %USERPROFILE%\.local\bin) only switches a bare
interactive cmd; cmd /c, cmd /k and batch files run real CMD unchanged.
Real Command Prompt when needed: cmd /d   (or set CMD_NO_LINUX=1)
Set-LinuxOnly.ps1 -Restore removes the hook and the kali/linux names.

ALMALINUX (DAILY SHELL)
CentOS Linux is end-of-life, so the everyday terminal is AlmaLinux 10: a free
RHEL rebuild (dnf/yum, like CentOS), supported until 2035. Ubuntu stays
installed in the background for the Tor-isolated Metasploit setup; msfconsole
works from AlmaLinux and calls into Ubuntu.
  wsl --install AlmaLinux-10 --name AlmaLinux --no-launch
  wsl -d AlmaLinux -u root -- bash /mnt/c/Users/<you>/Linux-Terminal-Setup/Setup-AlmaLinux.sh <user>
  powershell -NoProfile -ExecutionPolicy Bypass -File .\Set-LinuxOnly.ps1      (default -Distro AlmaLinux)
  wsl --set-default AlmaLinux
Starts on the Windows Desktop. The prompt shows Windows paths (C:\Users\...),
cd accepts them (cd 'C:\Program Files' or cd C:/Users), wp prints a path in
Windows form, desk jumps to the Desktop. Updates: sudo dnf upgrade
Use Ubuntu instead: Set-LinuxOnly.ps1 -Distro Ubuntu

ALMALINUX SHELL = STOCK BASH
AlmaLinux uses plain bash like CentOS: prompt [user@host dir]$, normal
"bash: x: command not found" messages (PackageKit-command-not-found removed).
ls shows names without quotes (QUOTING_STYLE=literal in /etc/profile.d).
Extras live in ~/.bashrc.d/terminal.sh (bashrc.d-terminal.sh here): fzf
Ctrl+R/Ctrl+T, z, Windows-path cd, wp, desk, open, clip, msfconsole.
zsh is still installed if you want it back: chsh -s /usr/bin/zsh (uses zshrc).

CLEAN ls ON WINDOWS DRIVES / FILE SEARCH WITHOUT es.exe
/etc/wsl.conf [automount] options="metadata,umask=022": Windows folders show
as 755 instead of 777, so ls no longer highlights them with a background.
Files keep the execute bit so Windows .exe programs still run; ls does not
color them green (ex=00). Everything's es.exe is replaced by plocate:
  locate name            instant search of indexed names (C: and Linux)
  locate -i name         case-insensitive
  sudo updatedb          refresh now (also runs daily via plocate-updatedb.timer)
  fd name /mnt/c/path    live search of one folder
C:\Windows, the Recycle Bin and ProgramData\Microsoft are not indexed.
