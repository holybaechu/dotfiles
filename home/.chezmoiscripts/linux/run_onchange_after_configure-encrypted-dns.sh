#!/bin/bash
set -euo pipefail

# Some networks spoof plain DNS and block the well-known DoH providers.
# These resolvers have servers near Seoul and are rarely blocked; the
# proxy prefers the fastest ones and caches answers locally.
sudo tee /etc/dnscrypt-proxy/dnscrypt-proxy.toml >/dev/null <<'TOML'
listen_addresses = ['127.0.0.1:53']
server_names = [
  'dnscry.pt-doh-seoul02-ipv4',
  'dnscry.pt-seoul02-ipv4',
  'adguard-dns-unfiltered',
  'adguard-dns-unfiltered-doh',
]
timeout = 3000
# Plain DNS, used only to find the resolver list and DoH hosts.
bootstrap_resolvers = ['8.8.8.8:53', '1.1.1.1:53']
ignore_system_dns = true
netprobe_address = '8.8.8.8:53'
netprobe_timeout = 60
cache = true
cache_size = 4096

[sources.public-resolvers]
urls = [
  'https://raw.githubusercontent.com/DNSCrypt/dnscrypt-resolvers/master/v3/public-resolvers.md',
  'https://download.dnscrypt.info/resolvers-list/v3/public-resolvers.md',
]
cache_file = '/var/cache/dnscrypt-proxy/public-resolvers.md'
minisign_key = 'RWQf6LRCGA9i53mlYecO4IzT51TGPpvWucNSCh1CBM0QTaLn73Y7GFO3'
refresh_delay = 73
TOML

sudo systemctl enable dnscrypt-proxy.service
sudo systemctl restart dnscrypt-proxy.service

# Switch the system over only once the proxy answers, so a failure here
# leaves the network's own DNS in place.
for _ in {1..30}; do
  if timeout 5 dnscrypt-proxy -config /etc/dnscrypt-proxy/dnscrypt-proxy.toml \
    -resolve example.com >/dev/null 2>&1; then
    ready=1
    break
  fi
  sleep 1
done
if [[ -z ${ready:-} ]]; then
  echo "dnscrypt-proxy is not answering; system DNS left unchanged" >&2
  exit 1
fi

# A reload applies this without dropping the Wi-Fi connection.
sudo tee /etc/NetworkManager/conf.d/encrypted-dns.conf >/dev/null <<'CONF'
[global-dns-domain-*]
servers=127.0.0.1
CONF
sudo systemctl reload NetworkManager
