#!/bin/bash
set -euo pipefail

# Some networks block HTTPS sites by reading the site name in the first
# packet of a connection. nfqws splits that packet after its first byte and
# inside the name, and sends the pieces in reverse order, for every site.
# Some filters reassemble the pieces unless the first byte is split off too.
# Only the first few packets of a connection pass through it, so it adds no
# round trip and leaves transfer speed alone.
version=v72.13
sha256=25c74e6c5f48963fa244c2955e76694a07c39447245a0457e2efdc74b3317e68

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
curl -fsSL -o "$tmp/zapret.tar.gz" \
  "https://github.com/bol-van/zapret/releases/download/$version/zapret-$version.tar.gz"
echo "$sha256  $tmp/zapret.tar.gz" | sha256sum --check --quiet
tar -xzf "$tmp/zapret.tar.gz" -C "$tmp" "zapret-$version/binaries/linux-x86_64/nfqws"
sudo install -Dm755 "$tmp/zapret-$version/binaries/linux-x86_64/nfqws" /usr/local/bin/nfqws

# `bypass` lets traffic through unchanged if nfqws is not running. The mark
# is the one nfqws puts on its own packets, which must not be queued again.
sudo tee /etc/tls-split.nft >/dev/null <<'NFT'
table inet tls_split
delete table inet tls_split
table inet tls_split {
  chain post {
    type filter hook postrouting priority mangle; policy accept;
    oifname { "lo", "tailscale0", "docker0" } accept
    meta mark & 0x40000000 == 0 tcp dport 443 ct original packets 1-6 queue flags bypass to 200
  }
}
NFT

sudo tee /etc/systemd/system/tls-split.service >/dev/null <<'UNIT'
[Unit]
Description=Split the first packet of HTTPS connections
After=network-pre.target

[Service]
ExecStartPre=/usr/bin/nft -f /etc/tls-split.nft
ExecStart=/usr/local/bin/nfqws --qnum=200 --uid=65534:65534 --dpi-desync=multidisorder --dpi-desync-split-pos=1,midsld
ExecStopPost=/usr/bin/nft delete table inet tls_split
Restart=on-failure
CapabilityBoundingSet=CAP_NET_ADMIN CAP_NET_RAW CAP_SETUID CAP_SETGID CAP_SETPCAP
NoNewPrivileges=yes
ProtectSystem=strict
ProtectHome=yes
PrivateTmp=yes

[Install]
WantedBy=multi-user.target
UNIT

sudo systemctl daemon-reload
sudo systemctl enable tls-split.service
sudo systemctl restart tls-split.service
