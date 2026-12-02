#!/usr/bin/bash
# Provision AlmaLinux 10 (WSL) to match the Kali-style Ubuntu setup.
# Install:  wsl --install AlmaLinux-10 --name AlmaLinux --no-launch
# Then (from this folder):  wsl -d AlmaLinux -u root -- bash ./Setup-AlmaLinux.sh <linux-username>
set -euo pipefail
user=${1:?usage: Setup-AlmaLinux.sh <linux-username>}
here=$(dirname "$(readlink -f "$0")")

dnf -y -q install dnf-plugins-core epel-release
dnf config-manager --set-enabled crb
dnf -y -q upgrade --refresh
dnf -y -q install --setopt=strict=False sudo passwd util-linux-user shadow-utils procps-ng iproute \
  iputils hostname findutils which less man-db man-pages nano git curl wget tar gzip unzip tmux \
  zsh zsh-autosuggestions zsh-syntax-highlighting fzf bat ripgrep fd-find btop tldr \
  eza zoxide fastfetch bash-completion

# eza and zoxide are not packaged for EL10: install the official static release builds.
gh_asset() {  # repo, filename suffix -> download URL of the latest release asset
  curl -fsSL "https://api.github.com/repos/$1/releases/latest" | grep -oE "https://[^\"]*$2" | head -1
}
gh_install() {  # repo, asset suffix, binary name
  command -v "$3" >/dev/null && return 0
  local t; t=$(mktemp -d)
  curl -fsSL "$(gh_asset "$1" "$2")" | tar -xz -C "$t"
  install -m 755 "$(find "$t" -name "$3" -type f | head -1)" "/usr/local/bin/$3"
  rm -rf "$t"
}
gh_install eza-community/eza 'eza_x86_64-unknown-linux-musl.tar.gz' eza
gh_install ajeetdsouza/zoxide 'x86_64-unknown-linux-musl.tar.gz' zoxide
# zsh plugins (only used if you switch to zsh) are not packaged for EL10 either: clone upstream into the Debian paths.
for p in zsh-autosuggestions zsh-syntax-highlighting; do
  [[ -d /usr/share/$p ]] || git clone -q --depth 1 "https://github.com/zsh-users/$p" "/usr/share/$p"
done

# Same user as the image's own first-run script would create (uid 1000, wheel, no-password sudo).
if ! getent passwd 1000 >/dev/null; then
  useradd -m -G wheel --uid 1000 -s /bin/bash "$user"
  printf '%s ALL=(ALL) NOPASSWD: ALL\n' "$user" > /etc/sudoers.d/wsluser
  chmod 440 /etc/sudoers.d/wsluser
fi
usermod -s /bin/bash "$user"   # stock CentOS-style bash

cat > /etc/wsl.conf <<CONF
[boot]
systemd=true

[user]
default=$user
CONF

home=$(getent passwd "$user" | cut -d: -f6)
# Shell extras system-wide, so every account (root, $user, new users) gets them.
# /etc/bashrc sources profile.d for non-login shells too.
install -m 644 "$here/bashrc.d-terminal.sh" /etc/profile.d/zz-terminal.sh
rm -f "$home/.bashrc.d/terminal.sh"
install -d -o "$user" -g "$user" "$home/.cache"
for h in "$home" /root /etc/skel; do touch "$h/.hushlogin"; done
chown "$user": "$home/.hushlogin"
# Clean ls: no quotes around names with spaces, and no green on Windows files
# (they all look executable to Linux).
cat > /etc/profile.d/ls-literal.sh <<'C'
export QUOTING_STYLE=literal
[ -n "$LS_COLORS" ] && export LS_COLORS="${LS_COLORS}:ex=00"
C
# Windows drives: normal 755 permissions instead of 777 (no highlighted folders).
# Files keep the execute bit so Windows programs (explorer.exe, wsl.exe) still run.
grep -q '^\[automount\]' /etc/wsl.conf || printf '\n[automount]\noptions = "metadata,umask=022"\n' >> /etc/wsl.conf

# locate: instant file-name search across C: (replaces Everything/es.exe).
dnf -y -q install plocate
sed -i 's/^PRUNEFS = "9p /PRUNEFS = "/' /etc/updatedb.conf
grep -q '/mnt/c/Windows' /etc/updatedb.conf || sed -i 's|^PRUNEPATHS = "\(.*\)"|PRUNEPATHS = "\1 /mnt/wsl /mnt/wslg /mnt/c/Windows /mnt/c/$Recycle.Bin /mnt/c/ProgramData/Microsoft"|' /etc/updatedb.conf
systemctl enable plocate-updatedb.timer >/dev/null 2>&1 || true
echo "AlmaLinux ready for $user"
