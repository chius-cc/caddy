<div align="right">
  <a href="./README.md">English</a> | <a href="#readme">简体中文</a>
</div>

<div align="center">

# caddy

多架构自用 Caddy 定制镜像与多平台独立二进制仓库，集成阿里云/Cloudflare DNS、CF 回源 IP、WebDAV、L4、限流、CrowdSec 与 GeoIP 插件。

[![Docker Build](https://github.com/chius-cc/caddy/actions/workflows/docker.yml/badge.svg)](https://github.com/chius-cc/caddy/actions/workflows/docker.yml)
[![GitHub Release](https://img.shields.io/github/v/release/chius-cc/caddy?label=Release&logo=github)](https://github.com/chius-cc/caddy/releases/latest)
[![Docker GHCR](https://img.shields.io/badge/Docker-GHCR-2496ED?logo=docker&logoColor=white)](https://github.com/chius-cc/caddy/pkgs/container/caddy)
[![Docker Hub](https://img.shields.io/docker/v/chiuscc/caddy?sort=semver&label=Docker%20Hub&logo=docker&logoColor=white&color=2496ED)](https://hub.docker.com/r/chiuscc/caddy)
[![Platforms](https://img.shields.io/badge/platforms-linux%20%7C%20macOS%20%7C%20windows-blue)](#独立二进制安装)
[![License](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

</div>

## ✨ 核心特性

- **多架构容器 + 六平台独立二进制**：发布 `linux/amd64` 与 `linux/arm64` 容器镜像，并在 [GitHub Releases](https://github.com/chius-cc/caddy/releases/latest) 同步产出 Linux、macOS、Windows（`amd64` / `arm64`）独立可执行文件。
- **按需受控发版**：仅在代码变更推送或手动触发 `workflow_dispatch`（支持 `auto` 自动解析最新版或指定版本号）时构建，避免无人值守自动追新引入上游波动。
- **推送前模块自检**：每次构建推送前先校验 `caddy version` 与 `plugins.txt` 中的全部模块是否注册成功。
- **GHCR + Docker Hub 双仓库同步**：默认发布至 GitHub Container Registry；配置好凭据后自动双推到 Docker Hub，方便国内环境通过加速源拉取。

## 🧩 内置插件清单

| 插件仓库 | Caddy 模块 ID | 用途 |
|---|---|---|
| [caddy-dns/alidns](https://github.com/caddy-dns/alidns) | `dns.providers.alidns` | 阿里云 DNS-01 自动申请与续签通配符证书 |
| [caddy-dns/cloudflare](https://github.com/caddy-dns/cloudflare) | `dns.providers.cloudflare` | Cloudflare DNS-01 自动申请与续签证书 |
| [WeidiDeng/caddy-cloudflare-ip](https://github.com/WeidiDeng/caddy-cloudflare-ip) | `http.ip_sources.cloudflare` | 自动同步 Cloudflare CDN 回源 IP 段，准确还原 `client_ip` |
| [mholt/caddy-webdav](https://github.com/mholt/caddy-webdav) | `http.handlers.webdav` | 将本地目录通过 HTTPS 提供标准 WebDAV 服务 |
| [mholt/caddy-l4](https://github.com/mholt/caddy-l4) | `layer4` | 四层 TCP/UDP 转发与 TLS SNI 无解密分流 |
| [mholt/caddy-ratelimit](https://github.com/mholt/caddy-ratelimit) | `http.handlers.rate_limit` | 基于客户端 IP 或路径的 HTTP 请求限流 |
| [hslatman/caddy-crowdsec-bouncer](https://github.com/hslatman/caddy-crowdsec-bouncer) | `http.handlers.crowdsec` / `layer4.matchers.crowdsec` | 对接 CrowdSec LAPI 实时拦截恶意 IP 与扫描器 |
| [porech/caddy-maxmind-geolocation](https://github.com/porech/caddy-maxmind-geolocation) | `http.matchers.maxmind_geolocation` | 基于 MaxMind GeoLite2 `.mmdb` 的国家/地区访问匹配 |

## 🚀 快速开始

### 前置依赖
- Docker Engine 与 Docker Compose

### Docker Compose 示例

```yaml
name: caddy
services:
  caddy:
    image: chiuscc/caddy:2.11.9 # 或 ghcr.io/chius-cc/caddy:2.11.9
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

### 拉取镜像

```bash
# Docker Hub（国内推荐，支持配合镜像加速源拉取）
docker pull chiuscc/caddy:latest
docker pull chiuscc/caddy:2.11.9

# GitHub Container Registry (GHCR)
docker pull ghcr.io/chius-cc/caddy:latest
docker pull ghcr.io/chius-cc/caddy:2.11.9
```

### 独立二进制安装

每次构建均会在 [GitHub Releases](https://github.com/chius-cc/caddy/releases/latest) 发布 `linux`、`darwin`、`windows`（`amd64` / `arm64`）压缩包及 `checksums.txt`：

```bash
# 以 Linux x86_64 为例下载并校验
curl -fsSLO https://github.com/chius-cc/caddy/releases/download/v2.11.9/caddy_2.11.9_linux_amd64.tar.gz
curl -fsSLO https://github.com/chius-cc/caddy/releases/download/v2.11.9/checksums.txt
grep caddy_2.11.9_linux_amd64.tar.gz checksums.txt | sha256sum -c -
tar -xzf caddy_2.11.9_linux_amd64.tar.gz caddy
```

在 Debian / Ubuntu 宿主机上若已通过 APT 安装官方 `caddy` 包，可通过官方推荐的 `dpkg-divert` 无损替换为定制版（后续执行 `apt upgrade` 不会被覆盖，同时继续复用 `caddy.service`）：

```bash
sudo dpkg-divert --divert /usr/bin/caddy.default --rename /usr/bin/caddy
sudo install -m 0755 caddy /usr/bin/caddy.custom
sudo update-alternatives --install /usr/bin/caddy caddy /usr/bin/caddy.default 10
sudo update-alternatives --install /usr/bin/caddy caddy /usr/bin/caddy.custom 50
sudo systemctl restart caddy
```

## 🏷️ 标签规则

| 标签格式 | 示例 | 说明 |
|---|---|---|
| `<version>` | `2.11.9` | 该 Caddy 版本的最新构建 |
| `<version>-<YYYYMMDD>` | `2.11.9-20261227` | 带日期快照的不可变版本标签 |
| `latest` | `latest` | `main` 分支最新稳定构建 |

## 🔄 同步至 Docker Hub

本仓库当前已开启双端同步，所有标签均会同步推送至 [`docker.io/chiuscc/caddy`](https://hub.docker.com/r/chiuscc/caddy)。

如果你 Fork 了本仓库并希望推送到自己的 Docker Hub 命名空间（`docker.io/<DOCKERHUB_USERNAME>/caddy`），在仓库 **Settings → Secrets and variables → Actions** 中添加以下两个 Secret 即可：

| Secret 名称 | 说明 |
|---|---|
| `DOCKERHUB_USERNAME` | 你的 Docker Hub 用户名 |
| `DOCKERHUB_TOKEN` | 具备 **Read & Write** 权限的 Docker Hub Personal Access Token |

未配置上述 Secret 时，工作流会安全跳过 Docker Hub，仅推送到 GHCR。

## 🛠️ 自定义扩展

如需增删插件，修改 [`plugins.txt`](plugins.txt) 后推送至 `main` 分支即可自动触发重编；基础兜底版本号位于 [`CADDY_VERSION`](CADDY_VERSION)。

## 📄 许可证

基于 [MIT 许可证](LICENSE) 开源发布。

<div align="center">
  <sub>Crafted with ❤️ by <a href="https://chius.cc">Chius</a></sub>
</div>
