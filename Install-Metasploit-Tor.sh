#!/bin/bash
set -euo pipefail
[[ $EUID -eq 0 ]] || { echo 'Run this installer as root in Ubuntu WSL.' >&2; exit 1; }
cd -- "$(dirname -- "$0")"
command -v msfconsole >/dev/null || { echo 'Install Metasploit from Rapid7 first.' >&2; exit 1; }
apt-get install -y tor nftables curl dnsutils
if ! id msf-tor >/dev/null 2>&1; then useradd --create-home --shell /usr/sbin/nologin msf-tor; fi
install -d -o debian-tor -g debian-tor -m 700 /var/lib/tor-msf
install -m 644 tor-msf.conf /etc/tor/tor-msf.conf
install -m 644 msf-tor-resolv.conf /etc/msf-tor-resolv.conf
install -m 755 msf-tor-firewall.sh /usr/local/sbin/msf-tor-firewall
install -m 755 msf-tor-run.sh /usr/local/sbin/msf-tor-run
install -m 644 msf-tor-guard.service tor-msf.service /etc/systemd/system/
tor --verify-config -f /etc/tor/tor-msf.conf
systemctl daemon-reload
/usr/local/sbin/msf-tor-firewall
systemctl restart msf-tor-guard.service tor-msf.service
echo 'Configured. Wait for Tor bootstrap to reach 100% before using the console.'
