#!/bin/bash
set -euo pipefail
uid=$(id -u msf-tor)
# nft applies this complete batch atomically; never flush the global ruleset.
prefix=''
if nft list table inet msf_tor >/dev/null 2>&1; then prefix='delete table inet msf_tor'; fi
nft -f - <<EOF
$prefix
 table inet msf_tor {
  chain redirect_output {
   type nat hook output priority dstnat; policy accept;
   meta skuid $uid meta nfproto ipv4 udp dport 53 redirect to :19053
   meta skuid $uid meta nfproto ipv4 meta l4proto tcp redirect to :19040
  }
  chain restrict_output {
   type filter hook output priority filter; policy accept;
   meta skuid $uid meta nfproto ipv6 counter reject
   meta skuid $uid ip daddr 127.0.0.1 tcp dport 19040 counter accept
   meta skuid $uid ip daddr 127.0.0.1 udp dport 19053 counter accept
   meta skuid $uid counter reject
  }
 }
EOF
