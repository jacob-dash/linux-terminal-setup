# Metasploit routed through Tor

`msfconsole` runs inside Ubuntu WSL under a dedicated, unprivileged `msf-tor` account. An nftables
table forces that account's traffic through a private Tor instance. If the redirect isn't available,
the traffic is rejected instead of leaking out directly.

CMD, PowerShell and every other Windows/WSL program keep normal networking.

## How it works

1. `msfconsole` (from `msfconsole.cmd` or the shell function) runs `/usr/local/sbin/msf-tor-run` as root in Ubuntu.
2. `msf-tor-run` reapplies the firewall rules (`msf-tor-firewall`) and starts `tor-msf.service`.
3. It then launches Metasploit with `systemd-run` as `msf-tor`, in a locked-down sandbox:
   - No capabilities, no privilege escalation, no SUID/SGID.
   - Only `AF_UNIX` and `AF_INET` sockets.
   - A read-only filesystem except `/home/msf-tor`, plus a private `/tmp`.
   - Windows drives and WSL interop sockets are hidden.
   - D-Bus, systemd, resolved and nscd sockets are hidden.

### What the firewall enforces (`inet msf_tor` table)

- IPv4 TCP from `msf-tor` is redirected to Tor's TransPort (`127.0.0.1:19040`).
- UDP port 53 from `msf-tor` is redirected to Tor's DNSPort (`127.0.0.1:19053`).
- Everything else from `msf-tor` is rejected, including all IPv6.
- Rules live in their own table, so other firewall tables are untouched.
- Rules are reapplied on every launch, including after a WSL restart.
- If Tor isn't running, redirected connections fail. They never fall back to a direct connection.

This routes **one dedicated account's traffic**. It is not a whole-machine VPN or an anonymity
guarantee, and a root/admin user can change these controls.

## Install

Requirements:

- An Ubuntu WSL distro named `Ubuntu`, with systemd enabled.
- Metasploit installed from [Rapid7's nightly installer](https://docs.metasploit.com/docs/using-metasploit/getting-started/nightly-installers.html), in `/opt/metasploit-framework`.

From the repository folder in PowerShell or CMD:

```powershell
wsl -d Ubuntu -u root -- bash ./Install-Metasploit-Tor.sh
```

The installer:

- Installs `tor`, `nftables`, `curl` and `dnsutils`.
- Creates the `msf-tor` account.
- Installs the config, scripts and systemd units.
- Applies the firewall and starts Tor.

Then copy `msfconsole.cmd` into a folder on your Windows `PATH`, such as `%USERPROFILE%\.local\bin`.

Wait for Tor to reach **Bootstrapped 100%** before the first use.

Tor keys and state stay in `/var/lib/tor-msf`, and Metasploit's state stays in `/home/msf-tor`. Neither ends up in Git.

## Check that it works

```powershell
msfconsole --check-tor                                                        # expect "IsTor":true
wsl -d Ubuntu -u root -- systemctl status tor-msf.service
wsl -d Ubuntu -u root -- journalctl -u tor-msf.service -n 30 --no-pager
wsl -d Ubuntu -u root -- nft list table inet msf_tor
```

## What works and what doesn't

| Traffic | Status |
| --- | --- |
| TCP client connections (HTTP/HTTPS, etc.) | Works, subject to Tor exit policies and destinations blocking Tor |
| DNS (A / AAAA / PTR) | Works through Tor DNS. Other record types aren't supported. |
| TCP connect scans | Work, but slowly, and they're limited by exit policy |
| UDP (scans, SNMP, service probes) | Blocked, because Tor can't carry UDP |
| ICMP / ping, raw SYN scans, ARP, LAN/broadcast discovery | Unavailable |
| IPv6 | Blocked |
| Reverse shells / inbound listeners | Not provided (no callback or onion service is configured) |
| Local PostgreSQL over TCP | Redirected into Tor, so it can't reach a local database |
| Windows files / helpers from inside Metasploit | Hidden by the sandbox. Copy input into `/home/msf-tor` first. |

Avoid setting extra proxies inside Metasploit modules. Existing Metasploit history and databases
aren't migrated, because the `msf-tor` account starts fresh. Sessions started some other way (for
example by running `msfconsole` directly as another user) are **not** covered.

### DNS detail

WSL's `/etc/resolv.conf` points at `/mnt/wsl/resolv.conf`. The sandbox mounts an empty read-only
`/mnt`, then bind-mounts `msf-tor-resolv.conf` in that spot. The nameserver listed there is never
actually contacted: the firewall intercepts the query and sends it to Tor's DNS port.

## Removal

1. Close all Metasploit sessions. **Never remove the firewall while processes are still running as
   `msf-tor`, because that would restore direct network access.**
2. Delete the Windows `msfconsole.cmd` launcher.
3. In Ubuntu, as root:

   ```bash
   systemctl stop tor-msf.service msf-tor-guard.service
   nft delete table inet msf_tor          # only this table; don't flush the global ruleset
   rm /etc/systemd/system/{tor-msf,msf-tor-guard}.service \
      /usr/local/sbin/msf-tor-{run,firewall} \
      /etc/tor/tor-msf.conf /etc/msf-tor-resolv.conf
   systemctl daemon-reload
   ```

4. Optionally remove the account and its data (`userdel -r msf-tor`) and `/var/lib/tor-msf`.

---

For authorized security testing and education only.
