<h1 align="center" id="heading"> pihole-dot-doh </h1>

<p align="center">
<a href="https://hub.docker.com/r/devzwf/pihole-dot-doh" target="_blank"><img src="https://img.shields.io/docker/v/devzwf/pihole-dot-doh?logo=docker&label=Docker" alt="Docker Image Version" /></a>
<a href="https://hub.docker.com/r/devzwf/pihole-dot-doh" target="_blank"><img src="https://badgen.net/docker/pulls/devzwf/pihole-dot-doh" /></a>
<a href="https://github.com/devzwf/pihole-dot-doh/blob/main/CHANGELOG.MD"><img src="https://img.shields.io/badge/🔶-Changelog-blue" /></a> 
<a href="https://ko-fi.com/O5O0FG195" target="_blank"><img src="https://img.shields.io/badge/%E2%98%95-Buy%20me%20a%20coffee-red" alt="Buy me a coffee"/></a>
<img src="https://img.shields.io/github/actions/workflow/status/devzwf/pihole-dot-doh/release.yml" alt="GitHub Actions Workflow Status" />
</p>

The official [Pi-hole](https://pi-hole.net/) Docker image with encrypted upstream DNS built in:

- **DoH** (DNS over HTTPS) with [dnscrypt-proxy](https://github.com/DNSCrypt/dnscrypt-proxy)
- **DoT** (DNS over TLS) with [Stubby](https://github.com/getdnsapi/stubby)
- **[Unbound](https://github.com/NLnetLabs/unbound)**, a caching resolver that forwards to the two services above by default

Don't browse the web securely and yet still send your DNS queries in plain text!

## Quick start

Save this as `compose.yaml`, set your time zone and password, then run `docker compose up -d`:

```yaml
services:
  pihole:
    container_name: pihole
    image: devzwf/pihole-dot-doh:latest
    ports:
      # DNS
      - "53:53/tcp"
      - "53:53/udp"
      # Web interface (HTTPS uses a self-signed certificate by default)
      - "80:80/tcp"
      - "443:443/tcp"
      # Only if you use Pi-hole as your DHCP server
      #- "67:67/udp"
    environment:
      # https://en.wikipedia.org/wiki/List_of_tz_database_time_zones
      TZ: 'America/Toronto'
      # Web interface password. If not set, a random one is written to the container log
      FTLCONF_webserver_api_password: '<WEB_PASSWORD>'
      # Encrypted upstream DNS, see "Choosing the upstream DNS" below
      FTLCONF_dns_upstreams: '127.1.1.1#5153;127.0.0.1#5335'
      FTLCONF_dns_listeningMode: 'all'
    volumes:
      # Pi-hole databases and configuration
      - './etc-pihole:/etc/pihole'
      # dnscrypt-proxy, Stubby and Unbound configuration
      - './config:/config'
      # Optional: keep the logs
      #- './log:/var/log'
    # Only if you use Pi-hole as your DHCP server
    #cap_add:
    #  - NET_ADMIN
    restart: unless-stopped
```

The web interface is then at `http://<host>/admin`.

For all the other Pi-hole settings, see the [official Pi-hole Docker documentation](https://docs.pi-hole.net/docker/).

## Choosing the upstream DNS

Set `FTLCONF_dns_upstreams` to one or more of these services, separated by `;`:

| Service | Address | Default provider |
|---|---|---|
| DoH (dnscrypt-proxy) | `127.1.1.1#5153` | Cloudflare Security (1.1.1.2) |
| DoT (Stubby) | `127.2.2.2#5253` | Google (8.8.8.8, 8.8.4.4) |
| Unbound | `127.0.0.1#5335` | The DoH and DoT services above |

For example, to send everything through Unbound: `FTLCONF_dns_upstreams: '127.0.0.1#5335'`.

> [!IMPORTANT]
> Always set `FTLCONF_dns_upstreams`. Without it, Pi-hole does not use these encrypted services.

## Configuration files

The files are created in `/config` on the first start. Edit them to change providers or settings, then restart the container. Updating the image does not replace your files.

| File | Used by |
|---|---|
| `dnscrypt-proxy.toml` | dnscrypt-proxy (DoH) |
| `stubby.yml` | Stubby (DoT) |
| `unbound.conf` | Unbound |
| `forward-records.conf` | Unbound upstream servers |

### Changing the Unbound upstream servers

By default, Unbound forwards to dnscrypt-proxy and Stubby. To forward directly to a public DoT provider instead, edit `forward-records.conf`:

1. Comment out the two lines under `## Custom`.
2. Uncomment `forward-tls-upstream: yes`.
3. Uncomment the `forward-addr` lines of the provider you want, such as Quad9.

### IPv6 in Unbound

Unbound uses IPv4 only by default. Set the environment variable `IPv6: 'true'` to enable IPv6.

### Unbound logs

Logging is off by default. To turn it on, edit `unbound.conf`:

1. Set `logfile: "/var/log/unbound/unbound.log"` instead of `/dev/null`.
2. Set `log-queries: yes` to log each query, or raise `verbosity` for more detail.

Restart the container, then follow the log:

```
docker exec pihole tail -f /var/log/unbound/unbound.log
```

Turn logging off again when you are done, as the file can grow quickly.

## Troubleshooting

**Pi-hole never finishes its first start.** On a new installation, Pi-hole needs a working DNS server to build its blocklist database. If you set `dns: 127.0.0.1` on the container, it waits for itself. Remove that setting for the first start, or use another DNS server.

## Image tags

- `latest`: the most recent build
- `<Pi-hole version>-zNN`, such as `2026.11.0-z04`: a specific build, where `NN` is the build number for that Pi-hole version

See the [changelog](CHANGELOG.MD) for the changes made to this image.

## Credits

- [pihole/pihole](https://hub.docker.com/r/pihole/pihole), the base image
- [testdasi/pihole-dot-doh](https://github.com/testdasi/pihole-dot-doh), the original project this image is based on
- [Joly0](https://github.com/Joly0), for the Unbound integration

## Support

[![ko-fi](https://www.ko-fi.com/img/githubbutton_sm.svg)](https://ko-fi.com/devzwf)
