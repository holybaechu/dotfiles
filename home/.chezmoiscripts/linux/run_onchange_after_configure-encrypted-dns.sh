#!/bin/bash
set -euo pipefail

# Some networks spoof plain DNS and block the well-known DoH providers, so
# every lookup leaves this machine encrypted:
#
#   dnsdist :53 -> dnsproxy :5301        homelab AdGuard over HTTP/3
#               -> dnsproxy-doh :5303    the same over TCP, if UDP is blocked
#               -> dnscrypt-proxy :5302  public resolvers, if both are down
#
# dnsdist checks all of them in the background. dnsproxy and dnscrypt-proxy
# cannot do this alone: one retries a dead server on every lookup, the other
# picks servers by speed.
#
# The timeouts allow for in-flight Wi-Fi: a round trip over satellite takes
# about a second, and a first connection needs several of them.

# The homelab's address changes, so it is looked up through AdGuard's
# unfiltered DoH servers, which are given by address.
sudo tee /etc/dnsproxy/dnsproxy.yaml >/dev/null <<'YAML'
listen-addrs:
  - 127.0.0.1
listen-ports:
  - 5301
upstream:
  - h3://dns.hchu.me/dns-query
bootstrap:
  - https://94.140.14.140/dns-query
  - https://94.140.14.141/dns-query
timeout: 10s
YAML

# A separate process, because dnsproxy's own `http3` option picks whichever
# protocol connects first, which is usually TCP.
sudo tee /etc/systemd/system/dnsproxy-doh.service >/dev/null <<'UNIT'
[Unit]
Description=Homelab DNS over TCP, for networks that block HTTP/3
After=network.target

[Service]
DynamicUser=yes
ProtectHome=yes
CapabilityBoundingSet=
ExecStart=/usr/bin/dnsproxy --listen=127.0.0.1 --port=5303 --timeout=10s \
  --upstream=https://dns.hchu.me/dns-query \
  --bootstrap=https://94.140.14.140/dns-query \
  --bootstrap=https://94.140.14.141/dns-query
Restart=on-failure
RestartSec=5

[Install]
WantedBy=multi-user.target
UNIT

# These resolvers have servers near Seoul and are rarely blocked; the
# proxy prefers the fastest ones.
sudo tee /etc/dnscrypt-proxy/dnscrypt-proxy.toml >/dev/null <<'TOML'
listen_addresses = ['127.0.0.1:5302']
server_names = [
  'adguard-dns-unfiltered-doh',
  'adguard-dns-unfiltered',
  'dnscry.pt-seoul02-ipv4',
]
timeout = 3000
# Plain DNS, used only to find the resolver list and DoH hosts.
bootstrap_resolvers = ['8.8.8.8:53', '1.1.1.1:53']
ignore_system_dns = true
netprobe_address = '8.8.8.8:53'
netprobe_timeout = 60
# dnsdist caches.
cache = false

[sources.public-resolvers]
urls = [
  'https://raw.githubusercontent.com/DNSCrypt/dnscrypt-resolvers/master/v3/public-resolvers.md',
  'https://download.dnscrypt.info/resolvers-list/v3/public-resolvers.md',
]
cache_file = '/var/cache/dnscrypt-proxy/public-resolvers.md'
minisign_key = 'RWQf6LRCGA9i53mlYecO4IzT51TGPpvWucNSCh1CBM0QTaLn73Y7GFO3'
refresh_delay = 73
TOML

sudo tee /etc/dnsdist.conf >/dev/null <<'LUA'
setLocal("127.0.0.1:53")
setSecurityPollSuffix("")
setUDPTimeout(5)

local function resolver(name, address, order)
  newServer({
    name = name, address = address, order = order,
    checkName = "example.com.", checkInterval = 2, checkTimeout = 3000,
    maxCheckFailures = 2, rise = 3,
  })
end
resolver("homelab-h3", "127.0.0.1:5301", 1)
resolver("homelab-doh", "127.0.0.1:5303", 2)
resolver("public", "127.0.0.1:5302", 3)

setServerPolicy(firstAvailable)
getPool(""):setCache(newPacketCache(10000))
LUA
sudo dnsdist --check-config -C /etc/dnsdist.conf >/dev/null

# dnscrypt-proxy goes first: it may still hold port 53 from an older setup.
sudo systemctl daemon-reload
sudo systemctl enable dnscrypt-proxy.service dnsproxy.service \
  dnsproxy-doh.service dnsdist.service
sudo systemctl restart dnscrypt-proxy.service dnsproxy.service \
  dnsproxy-doh.service || true
sudo systemctl restart dnsdist.service || true

# Point the system at dnsdist only while it answers. Otherwise go back to
# the network's own DNS, so a failure here does not cut the machine off.
for _ in {1..30}; do
  if timeout 5 dnscrypt-proxy -config /etc/dnscrypt-proxy/dnscrypt-proxy.toml \
    -resolve example.com,127.0.0.1:53 >/dev/null 2>&1; then
    ready=1
    break
  fi
  sleep 1
done
if [[ -z ${ready:-} ]]; then
  sudo rm -f /etc/NetworkManager/conf.d/encrypted-dns.conf
  sudo systemctl reload NetworkManager
  echo "dnsdist is not answering; using the network's own DNS" >&2
  exit 1
fi

# A reload applies this without dropping the Wi-Fi connection.
sudo tee /etc/NetworkManager/conf.d/encrypted-dns.conf >/dev/null <<'CONF'
[global-dns-domain-*]
servers=127.0.0.1
CONF
sudo systemctl reload NetworkManager
