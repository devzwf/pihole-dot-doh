#!/bin/bash
set -eux; 

# Get architecture
ARCH="$(apk --print-arch | awk -F'-' '{print $NF}')"

# 1. Install dnscrypt-proxy from edge community
apk add --update --no-cache \
    --repository http://dl-cdn.alpinelinux.org/alpine/edge/community/ \
    dnscrypt-proxy \
    && echo "$(date "+%d.%m.%Y %T") DNSCrypt-proxy $(dnscrypt-proxy -version) installed for ${ARCH}" >> /build_date.info

# 2. Install stubby from edge community
apk add --update --no-cache \
    --repository http://dl-cdn.alpinelinux.org/alpine/edge/community/ \
    stubby \
    && echo "$(date "+%d.%m.%Y %T") $(stubby -V) installed for ${ARCH}" >> /build_date.info

# 3. Install unbound from edge main
apk add --update --no-cache \
    --repository http://dl-cdn.alpinelinux.org/alpine/edge/main/ \
    unbound \
    && echo "$(date "+%d.%m.%Y %T") Unbound $(unbound -V | head -1) installed for ${ARCH}" >> /build_date.info

# 4. Ship the root hints in the image, unbound.sh copies them into place
# (the build fails if the download fails or is not a root hints file)
wget -q -T 30 -O /temp/root.hints https://www.internic.net/domain/named.root
grep -q 'A.ROOT-SERVERS.NET.' /temp/root.hints

# 5. Pi-hole version logging
# Read from the installed components: "pihole -v" has no versions at build time,
# it needs /etc/pihole to be writable by the pihole user
pihole_version() {
    echo "$(date "+%d.%m.%Y %T") Pi-hole $1 ${2:-unknown} installed" >> /build_date.info
}
pihole_version "Docker tag" "$(cat /pihole.docker.tag || true)"
pihole_version "Core" "$(git -C /etc/.pihole describe --tags --always || true)"
pihole_version "Web" "$(git -C /var/www/html/admin describe --tags --always || true)"
pihole_version "FTL" "$(pihole-FTL -v || true)"

# Clean up
rm -rf /tmp/* /var/tmp/*