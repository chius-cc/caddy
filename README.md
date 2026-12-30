<div align="right">
  <a href="#readme">English</a> | <a href="./README.zh.md">简体中文</a>
</div>

<div align="center">

# caddy

Custom multi-arch Caddy Docker image and standalone binaries with DNS-01, Cloudflare, WebDAV, Layer4, Rate Limit, CrowdSec, and GeoIP plugins baked in.

[![Docker Build](https://github.com/chius-cc/caddy/actions/workflows/docker.yml/badge.svg)](https://github.com/chius-cc/caddy/actions/workflows/docker.yml)
[![GitHub Release](https://img.shields.io/github/v/release/chius-cc/caddy?label=Release&logo=github)](https://github.com/chius-cc/caddy/releases/latest)
[![Docker GHCR](https://img.shields.io/badge/Docker-GHCR-2496ED?logo=docker&logoColor=white)](https://github.com/chius-cc/caddy/pkgs/container/caddy)
[![Docker Hub](https://img.shields.io/docker/v/chiuscc/caddy?sort=semver&label=Docker%20Hub&logo=docker&logoColor=white&color=2496ED)](https://hub.docker.com/r/chiuscc/caddy)
[![Platforms](https://img.shields.io/badge/platforms-linux%20%7C%20macOS%20%7C%20windows-blue)](#standalone-binaries)
[![License](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

</div>

## ✨ Features

- **Multi-Arch Containers & 6-Platform Binaries**: Publishes `linux/amd64` & `linux/arm64` container images plus standalone binaries for Linux, macOS, and Windows (`amd64` & `arm64`) on [GitHub Releases](https://github.com/chius-cc/caddy/releases/latest).
- **Controlled On-Demand Releases**: Triggered only on reviewed code changes or manual `workflow_dispatch` runs (accepting `auto` or a pinned Caddy version), preventing unattended upstream churn.
- **Pre-Push Module Verification**: Every workflow run validates `caddy version` and checks that all plugins in `plugins.txt` are registered before pushing.
- **Dual-Registry Ready**: Publishes to GitHub Container Registry by default and optionally mirrors every tag to Docker Hub when credentials are configured.

## 🧩 Included Plugins

| Plugin | Caddy Module ID | Purpose |
|---|---|---|
| [caddy-dns/alidns](https://github.com/caddy-dns/alidns) | `dns.providers.alidns` | Automated ACME DNS-01 challenges via Aliyun DNS |
| [caddy-dns/cloudflare](https://github.com/caddy-dns/cloudflare) | `dns.providers.cloudflare` | Automated ACME DNS-01 challenges via Cloudflare DNS |
| [WeidiDeng/caddy-cloudflare-ip](https://github.com/WeidiDeng/caddy-cloudflare-ip) | `http.ip_sources.cloudflare` | Dynamically trusts Cloudflare proxy IP ranges for `client_ip` |
| [mholt/caddy-webdav](https://github.com/mholt/caddy-webdav) | `http.handlers.webdav` | Serves directories over HTTPS as WebDAV storage |
| [mholt/caddy-l4](https://github.com/mholt/caddy-l4) | `layer4` | TCP/UDP/TLS Layer-4 proxying and SNI multiplexing |
| [mholt/caddy-ratelimit](https://github.com/mholt/caddy-ratelimit) | `http.handlers.rate_limit` | Per-client or per-route HTTP request rate limiting |
| [hslatman/caddy-crowdsec-bouncer](https://github.com/hslatman/caddy-crowdsec-bouncer) | `http.handlers.crowdsec` / `layer4.matchers.crowdsec` | CrowdSec LAPI streaming bouncer and AppSec integration |
| [porech/caddy-maxmind-geolocation](https://github.com/porech/caddy-maxmind-geolocation) | `http.matchers.maxmind_geolocation` | Request matching via MaxMind GeoLite2 `.mmdb` databases |

## 🚀 Quick Start

### Prerequisites
- Docker Engine and Docker Compose

### Docker Compose

```yaml
name: caddy
services:
  caddy:
    image: chiuscc/caddy:2.11.9 # or ghcr.io/chius-cc/caddy:2.11.9
    container_name: caddy
    restart: unless-stopped
    network_mode: host
    volumes:
      - ./conf:/etc/caddy:ro
      - ./data:/data
      - ./config:/config
      - /etc/localtime:/etc/localtime:ro
    read_only: true
    tmpfs:
      - /tmp:rw,noexec,nosuid,nodev,size=16m
    cap_drop:
      - ALL
    cap_add:
      - NET_BIND_SERVICE
    security_opt:
      - no-new-privileges:true
```

### Pull Commands

```bash
# Docker Hub (recommended if GHCR is unreachable)
docker pull chiuscc/caddy:latest
docker pull chiuscc/caddy:2.11.9

# GitHub Container Registry (GHCR)
docker pull ghcr.io/chius-cc/caddy:latest
docker pull ghcr.io/chius-cc/caddy:2.11.9
```

### Standalone Binaries

Prebuilt archives (`linux`, `darwin`, `windows` × `amd64`, `arm64`) and `checksums.txt` are attached to each [GitHub Release](https://github.com/chius-cc/caddy/releases/latest):

```bash
# Download and extract on Linux x86_64
curl -fsSLO https://github.com/chius-cc/caddy/releases/download/v2.11.9/caddy_2.11.9_linux_amd64.tar.gz
curl -fsSLO https://github.com/chius-cc/caddy/releases/download/v2.11.9/checksums.txt
grep caddy_2.11.9_linux_amd64.tar.gz checksums.txt | sha256sum -c -
tar -xzf caddy_2.11.9_linux_amd64.tar.gz caddy
```

To safely replace an APT-managed `/usr/bin/caddy` on Debian/Ubuntu without losing `caddy.service` on future `apt upgrade` runs, use `dpkg-divert`:

```bash
sudo dpkg-divert --divert /usr/bin/caddy.default --rename /usr/bin/caddy
sudo install -m 0755 caddy /usr/bin/caddy.custom
sudo update-alternatives --install /usr/bin/caddy caddy /usr/bin/caddy.default 10
sudo update-alternatives --install /usr/bin/caddy caddy /usr/bin/caddy.custom 50
sudo systemctl restart caddy
```

## 🏷️ Tags

| Tag Pattern | Example | Description |
|---|---|---|
| `<version>` | `2.11.9` | Latest build for that Caddy release |
| `<version>-<YYYYMMDD>` | `2.11.9-20261227` | Immutable date-stamped snapshot build |
| `latest` | `latest` | Latest stable release from the `main` branch |

## 🔄 Syncing to Docker Hub

This repository currently mirrors all published tags to [`docker.io/chiuscc/caddy`](https://hub.docker.com/r/chiuscc/caddy) alongside GHCR.

If you fork this repository, add the two repository secrets below in **Settings → Secrets and variables → Actions** to mirror tags to your own Docker Hub namespace (`docker.io/<DOCKERHUB_USERNAME>/caddy`):

| Secret | Description |
|---|---|
| `DOCKERHUB_USERNAME` | Your Docker Hub username |
| `DOCKERHUB_TOKEN` | A Docker Hub Personal Access Token with **Read & Write** scope |

If either secret is unset, the workflow skips Docker Hub and publishes to GHCR only.

## 🛠️ Customization

Edit [`plugins.txt`](plugins.txt) to add or remove modules, update [`CADDY_VERSION`](CADDY_VERSION) if pinning a fallback release, and push to `main`.

## 📄 License

Distributed under the [MIT License](LICENSE).

<div align="center">
  <sub>Crafted with ❤️ by <a href="https://chius.cc">Chius</a></sub>
</div>
