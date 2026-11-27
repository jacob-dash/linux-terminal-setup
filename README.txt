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
The launcher now uses an isolated account with Tor-only outbound routing.
