#!/bin/bash
set -euo pipefail
# Reapply our rules before every launch, including after a WSL restart.
/usr/local/sbin/msf-tor-firewall
systemctl start tor-msf.service
command=(/opt/metasploit-framework/bin/msfconsole "$@")
if [[ ${1:-} == --check-tor ]]; then
 command=(/usr/bin/curl --fail --silent --show-error --max-time 45 https://check.torproject.org/api/ip)
fi
mode=--pipe
if [[ -t 0 && -t 1 ]]; then mode=--pty; fi
# Remove Windows interop access and privilege escalation from this process tree.
exec systemd-run --quiet --wait --collect "$mode" \
 --property=User=msf-tor --property=Group=msf-tor \
 --property=WorkingDirectory=/home/msf-tor \
 --property=Environment=HOME=/home/msf-tor \
 --property=NoNewPrivileges=yes --property=CapabilityBoundingSet= \
 --property='RestrictAddressFamilies=AF_UNIX AF_INET' \
 --property=TemporaryFileSystem=/mnt:ro --property=BindReadOnlyPaths=/etc/msf-tor-resolv.conf:/mnt/wsl/resolv.conf \
 --property='InaccessiblePaths=-/run/WSL -/run/dbus -/run/systemd/private -/run/systemd/resolve -/run/nscd -/run/docker.sock' \
 --property=ProtectSystem=strict --property=ReadWritePaths=/home/msf-tor \
 --property=PrivateTmp=yes --property=RestrictSUIDSGID=yes \
 -- "${command[@]}"
