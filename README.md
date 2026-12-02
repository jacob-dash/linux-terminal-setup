# Linux Terminal Setup for Windows

A clean, Kali-inspired Linux terminal on Windows: a charcoal **Windows Terminal** theme, a
ready-to-use **WSL** shell (AlmaLinux or Ubuntu), smooth Windows integration, and an optional
**Tor-isolated Metasploit** sandbox.

> This reproduces the *look and feel* of a Kali terminal. It does not install Kali Linux.

---

## Features

- **Charcoal theme.** Matching title bar and tabs, 85% opacity, Cascadia Mono 12pt, block cursor, roomy padding.
- **Linux-first Terminal.** Optionally make your WSL distro the only visible profile and the default console.
- **`cmd` opens Linux.** A bare interactive `cmd` (or <kbd>Win</kbd>+<kbd>R</kbd> → `linux` / `kali`) drops you into Linux. Scripts and `cmd /c` still run real CMD.
- **Windows-friendly shell.** `cd 'C:\Program Files'` works, `wp` prints Windows paths, plus `open`, `clip` and `desk`.
- **Modern CLI tools.** fzf, zoxide, eza, bat, ripgrep, fd, btop, tldr and plocate.
- **Metasploit over Tor (optional).** Runs in a sandboxed account whose traffic is forced through Tor by nftables.
- **Safe to rerun.** The installers merge into your existing settings and back them up first.

## Requirements

- Windows 10/11 with [Windows Terminal](https://aka.ms/terminal) (open it once so it creates its settings file)
- [WSL 2](https://learn.microsoft.com/windows/wsl/install)
- PowerShell 5.1+ (built in)

---

## Quick start

Clone the repo and run everything below **from the repository folder**:

```powershell
git clone https://github.com/jacob-dash/linux-terminal-setup.git
cd linux-terminal-setup
```

Each step is independent. Pick the ones you want.

### 1. Terminal theme + Bash prompt

Works with any Bash-based WSL distro that already has a `~/.bashrc` (default: `Ubuntu`).

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\Install-Theme.ps1
# Other distro:            -Distro Debian
# Make Linux the default:  -DefaultToLinux   (otherwise Command Prompt stays default)
```

This merges `theme.json` into your Terminal settings without touching other profiles or keybindings. It also adds
a two-line Kali-style prompt to `~/.bashrc` inside a marked block, which a rerun replaces cleanly.

### 2. AlmaLinux as your daily shell (optional)

AlmaLinux 10 is a free RHEL rebuild (the spiritual successor to CentOS), supported until 2035.

```powershell
wsl --install AlmaLinux-10 --name AlmaLinux --no-launch
wsl -d AlmaLinux -u root -- bash ./Setup-AlmaLinux.sh <linux-username>
wsl --set-default AlmaLinux
```

`Setup-AlmaLinux.sh`:

- Installs the CLI tools (via dnf + EPEL; eza and zoxide come from their official release builds).
- Creates your user (uid 1000, `wheel`, passwordless sudo) and makes it the default.
- Enables systemd.
- Installs `bashrc.d-terminal.sh` as `~/.bashrc.d/terminal.sh`.
- Sets up `plocate` for instant file-name search across `C:`.
- Mounts Windows drives with `755` permissions, so `ls` doesn't highlight every folder.

### 3. Linux-only Windows Terminal (optional)

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\Set-LinuxOnly.ps1              # AlmaLinux
powershell -NoProfile -ExecutionPolicy Bypass -File .\Set-LinuxOnly.ps1 -Distro Ubuntu
```

This:

- Makes the distro Terminal's default and only visible profile (the others are **hidden, not deleted**).
- Starts new tabs on your Windows Desktop.
- Sets Windows Terminal as the default console app.
- Registers `kali` / `linux` for <kbd>Win</kbd>+<kbd>R</kbd>.
- Installs a CMD AutoRun hook (`cmd-to-linux.cmd`) so a bare interactive `cmd` opens Linux.

Need real CMD? Run `cmd /d`, or set `CMD_NO_LINUX=1`.

### 4. zsh instead of bash (optional)

`zshrc` is a portable zsh config that works on both Ubuntu and AlmaLinux. It has autosuggestions, syntax
highlighting, fzf, eza and bat. On Ubuntu:

```bash
sudo apt install zsh zsh-autosuggestions zsh-syntax-highlighting fzf bat eza \
     zoxide ripgrep fd-find btop tldr command-not-found
cp zshrc ~/.zshrc
chsh -s /usr/bin/zsh        # back to bash: chsh -s /bin/bash
```

### 5. Metasploit routed through Tor (optional)

See **[METASPLOIT-TOR.md](METASPLOIT-TOR.md)** for the full design, limitations and removal steps.
In short, install Metasploit in Ubuntu WSL ([Rapid7 nightly installer](https://docs.metasploit.com/docs/using-metasploit/getting-started/nightly-installers.html)), then:

```powershell
wsl -d Ubuntu -u root -- bash ./Install-Metasploit-Tor.sh
```

Then copy `msfconsole.cmd` into a folder on your `PATH` (for example `%USERPROFILE%\.local\bin`).
`msfconsole` now works from CMD, PowerShell, and both the AlmaLinux and zsh shells.

---

## Everyday use

| Keys / command | What it does |
| --- | --- |
| <kbd>↑</kbd> / <kbd>↓</kbd> | Search history for what you've already typed |
| <kbd>Ctrl</kbd>+<kbd>R</kbd> / <kbd>Ctrl</kbd>+<kbd>T</kbd> | Fuzzy-search history / files (fzf) |
| `z <part-of-folder>` | Jump to a folder you've visited (zoxide) |
| `cd C:/Users` or `cd 'C:\Program Files'` | `cd` accepts Windows paths |
| `wp [path]` | Print a path in Windows form |
| `desk` | Jump to your Windows Desktop |
| `open .` | Open the current folder in Explorer |
| `echo hi \| clip` | Copy to the Windows clipboard |
| `locate name` / `locate -i name` | Instant file-name search (`sudo updatedb` to refresh; also runs daily) |
| `fd name /mnt/c/path` | Live search of one folder |
| `sudo dnf upgrade` / `sudo apt update && sudo apt upgrade` | Update packages |

**zsh only:** a grey suggestion appears as you type, and <kbd>→</kbd> accepts it. You also get
<kbd>Tab</kbd> menu completion, `ll`/`la`/`tree` (eza with git status), `cat` (bat), `win` to jump to
your Windows home, and `cmd <x>` to run a one-off Windows command.

---

## Customizing

- **Colors, tabs and title bar:** edit `theme.json`, then rerun `Install-Theme.ps1`.
- **Transparency:** go to Windows Terminal → Settings → Defaults → Appearance → *Background opacity* (100 = opaque). Turn on acrylic for blur.
- **Prompt:** edit `prompt.bash` (Bash on Ubuntu) or the `PROMPT=` line in `zshrc`. AlmaLinux uses the stock `[user@host dir]$` prompt.

Open a new Terminal window after any change so the whole theme reloads.

## Undo / restore

- **Theme:** each run of `Install-Theme.ps1` saves `settings.json` and `.bashrc` to `backups\install-<timestamp>\`. Close Terminal and copy them back.
- **Linux-only mode:** run `Set-LinuxOnly.ps1 -Restore`. This unhides all profiles, makes Command Prompt the default again, and removes the CMD hook and the `kali`/`linux` shortcuts. Windows Terminal stays the default console app; change that in Terminal → Settings → Startup. A settings backup is saved to `backups\linuxonly-<timestamp>\`.
- **Metasploit/Tor:** see [METASPLOIT-TOR.md → Removal](METASPLOIT-TOR.md#removal).

The `backups\` folder is gitignored.

---

## Repository layout

| File | Purpose |
| --- | --- |
| `theme.json` | Color scheme, window/tab theme and appearance defaults |
| `Install-Theme.ps1` | Merges the theme into Windows Terminal and adds the Bash prompt |
| `prompt.bash` | Kali-style two-line Bash prompt block |
| `Set-LinuxOnly.ps1` | Linux-only Terminal mode, CMD hook and Win+R names (`-Restore` to undo) |
| `cmd-to-linux.cmd` | CMD AutoRun hook template used by `Set-LinuxOnly.ps1` |
| `Setup-AlmaLinux.sh` | Provisions an AlmaLinux 10 WSL distro |
| `bashrc.d-terminal.sh` | Bash extras for AlmaLinux (`~/.bashrc.d/terminal.sh`) |
| `zshrc` | Portable zsh config |
| `Install-Metasploit-Tor.sh` | Installs the Tor-isolated Metasploit sandbox in Ubuntu |
| `msf-tor-*`, `tor-msf.*` | Firewall, launcher, systemd units and Tor config for the sandbox |
| `msfconsole.cmd` | Windows launcher for the sandboxed `msfconsole` |

## Disclaimer

The Metasploit component is intended for **authorized security testing and education only**. Routing
traffic through Tor does not make unauthorized activity legal, and it is not an anonymity guarantee.
You are responsible for how you use these tools.
