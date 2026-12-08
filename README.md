# devcontainer-node-electron

[![Verify Image](https://github.com/hsz1273327/devcontainer-node-electron/actions/workflows/verify.yml/badge.svg)](https://github.com/hsz1273327/devcontainer-node-electron/actions/workflows/verify.yml)
[![Release](https://github.com/hsz1273327/devcontainer-node-electron/actions/workflows/release.yml/badge.svg)](https://github.com/hsz1273327/devcontainer-node-electron/actions/workflows/release.yml)

**English** | [简体中文](#简体中文)

Standardized, lightweight, reproducible multi-architecture (`linux/amd64`, `linux/arm64`) Node.js & Electron Dev Container image built on `node:24-bookworm-slim` with **Xvfb + Mesa (`llvmpipe`) offscreen rendering**, **Electron / Chromium runtime dependencies**, **CJK fonts**, and **`node-gyp` native addon build tools**. Designed for [`hsz1273327/workspace-mcp`](https://github.com/hsz1273327/workspace-mcp), VS Code Dev Containers, and `devcontainer` CLI.

---

## Features & Included Tools

| Category | Tool / Component | Default Version / Notes |
| :--- | :--- | :--- |
| **Node.js & Package Managers** | `node`, `npm`, `corepack` (`pnpm`, `yarn`) | `Node 24` LTS (`ARG NODE_VERSION=24`), `pnpm` pre-cached in `/opt/corepack` |
| **Native Addons (`node-gyp`)** | `gcc`, `g++`, `make`, `pkg-config`, `python3` | Ready for compiling native Node/Electron modules |
| **Electron & Offscreen Rendering** | `xvfb-run-safe`, `xvfb-run`, Mesa `llvmpipe`, GTK3/NSS/GBM/ALSA libs | GPU-free offscreen rendering for Electron & Playwright visual verification |
| **Fonts** | `fontconfig`, `fonts-dejavu-core`, `fonts-noto-cjk` | Prevents missing-glyph boxes in English & Chinese UI screenshots |
| **Local Git** | `git`, `openssh-client` | Global `safe.directory '*'` |
| **Search & CLI** | `ripgrep` (`rg`), `fd`, `jq`, `curl`, `unzip`, `bash` | Preinstalled for fast code search and scripting |
| **User & Cache** | Non-root `dev` (`1000:1000`), passwordless `sudo` | Writable `/cache` (`npm`, `pnpm-store`, `yarn`, `ms-playwright`, `electron`, `electron-builder`, `xdg`) |

> **Why no `gh` or `tea`?** Forge CLIs are intentionally kept out of language Dev Containers so platform API tokens stay isolated in the control plane (`workspace-mcp`) or external MCP servers. Perform forge operations on the host, via the GitHub Web UI, or through the control plane / external MCP server.

## Offscreen Rendering & Visual Verification (`workspace-mcp` `read_image`)

Wrap headless Electron or Playwright commands with `xvfb-run-safe` to render UI frames without a host display or GPU:

```bash
# Run Electron or Playwright tests under Xvfb + Mesa llvmpipe (1280x720x24)
xvfb-run-safe npx electron .
XVFB_SCREEN=1920x1080x24 xvfb-run-safe npx playwright test
```

- **Screenshot format & size**: Save screenshots as standard `PNG` (preferred), `JPEG`, or `WebP` under **5 MiB** (SVG is not supported by `read_image`).
- **Recommended output path**: `.artifacts/screenshots/<case_name>.png` (gitignored in your app repo) so `workspace-mcp` `read_image` can inspect rendered UI frames directly.

## Image Tags & Mirror Pulls

Published to `ghcr.io/hsz1273327/devcontainer-node-electron` when a GitHub Release with a tag matching `node<major>-v<semver>` (e.g. `node24-v0.1.0`) is published:

| Trigger | Published Tags (example: `node24-v0.1.0`) |
| :--- | :--- |
| Push / PR to `main` | Build & smoke verification only (no push) |
| Publish GitHub Release `node24-v0.1.0` | `node24-v0.1.0`, `node24`, `latest` |

```bash
# Official GHCR
docker pull ghcr.io/hsz1273327/devcontainer-node-electron:node24-v0.1.0

# Mirror registries
docker pull ghcr.nju.edu.cn/hsz1273327/devcontainer-node-electron:node24-v0.1.0
docker pull ghcr.m.daocloud.io/hsz1273327/devcontainer-node-electron:node24-v0.1.0
```

## Build Arguments

| Argument | Default | Description |
| :--- | :--- | :--- |
| `NODE_VERSION` | `24` | Base `node:<NODE_VERSION>-bookworm-slim` major version (e.g. `24`, `26`) |
| `BASE_REGISTRY` | `docker.io/library` | Base image registry prefix (override for Docker Hub mirrors) |
| `APT_MIRROR` | `""` | Optional Debian APT mirror (e.g. `https://mirrors.tuna.tsinghua.edu.cn/debian`) |
| `NPM_CONFIG_REGISTRY` | `""` | Optional npm registry used during build (e.g. `https://registry.npmmirror.com`) |
| `INSTALL_CJK_FONTS` | `true` | Install `fonts-noto-cjk` for Chinese/CJK UI screenshot rendering |
| `USERNAME` / `USER_UID` / `USER_GID` | `dev` / `1000` / `1000` | Default non-root user configuration |

## Local Build & Smoke Test

```bash
# Standard build
docker build -t devcontainer-node-electron:local .

# Build with mirrors
docker build \
  --build-arg BASE_REGISTRY=docker.m.daocloud.io/library \
  --build-arg APT_MIRROR=https://mirrors.tuna.tsinghua.edu.cn/debian \
  --build-arg NPM_CONFIG_REGISTRY=https://registry.npmmirror.com \
  -t devcontainer-node-electron:local .

# Run smoke test with fresh named cache volume
docker volume create smoke-node-cache
docker run --rm \
  -v "$PWD/test:/test:ro" \
  -v smoke-node-cache:/cache \
  devcontainer-node-electron:local \
  bash /test/smoke.sh
docker volume rm -f smoke-node-cache
```

## Integrating with `workspace-mcp` (or Any Node/Electron Repo)

1. Copy [`examples/devcontainer.json`](examples/devcontainer.json) to `.devcontainer/devcontainer.json` in your repository.
2. Optionally swap `ghcr.io` to a mirror prefix (such as `ghcr.nju.edu.cn` or `ghcr.m.daocloud.io`) in `"image"`.
3. Start the Dev Container via `workspace-mcp` (`devcontainer_control`) or `devcontainer up --workspace-folder .`.

## Cutting a Release

Create and publish a GitHub Release on the GitHub Web UI with a tag matching `node<major>-v<semver>` (for example `node24-v0.1.0`), trigger the `Release` workflow manually via `workflow_dispatch`, or run `gh` on the host (not inside the Dev Container):

```bash
# Run on the host (gh is intentionally not preinstalled in the Dev Container)
gh release create node24-v0.1.0 --title "node24-v0.1.0" --generate-notes
```

---

## 简体中文

面向 [`hsz1273327/workspace-mcp`](https://github.com/hsz1273327/workspace-mcp)、VS Code Dev Containers 与 `devcontainer` CLI 的多架构（`linux/amd64`、`linux/arm64`）Node.js & Electron Dev Container 基础镜像，基于 `node:24-bookworm-slim` 构建，内置 **Xvfb + Mesa（`llvmpipe`）无头离屏渲染**、**Electron / Chromium 系统运行库**、**中文字体**与 **`node-gyp` 原生模块编译工具链**。

### 核心特性与预装工具

| 类别 | 组件 / 工具 | 默认版本与说明 |
| :--- | :--- | :--- |
| **Node.js 与包管理** | `node`、`npm`、`corepack`（`pnpm`、`yarn`） | `Node 24` LTS（`ARG NODE_VERSION=24`，`pnpm` 预缓存于 `/opt/corepack`） |
| **原生扩展 (`node-gyp`)** | `gcc`、`g++`、`make`、`pkg-config`、`python3` | 开箱支持 Node/Electron 原生 C/C++ 模块编译 |
| **Electron 与离屏渲染** | `xvfb-run-safe`、`xvfb-run`、Mesa `llvmpipe`、GTK3/NSS/GBM/ALSA 库 | 支持无宿主机 GPU 下的 Electron / Playwright 界面渲染与截图 |
| **字体支持** | `fontconfig`、`fonts-dejavu-core`、`fonts-noto-cjk` | 保障英文与中文 UI 截屏不出现缺字方块 |
| **本地 Git** | `git`、`openssh-client` | 已预置全局 `safe.directory '*'` |
| **检索与脚本工具** | `ripgrep`（`rg`）、`fd`、`jq`、`curl`、`unzip`、`bash` | 满足代码搜索、接口调试与脚本自动化需求 |
| **用户与缓存隔离** | 非 root 用户 `dev`（`1000:1000`），免密 `sudo` | 统一可写缓存目录 `/cache`（`npm`、`pnpm-store`、`yarn`、`ms-playwright`、`electron`、`electron-builder`、`xdg`） |

> **关于不包含 `gh` / `tea`**：本镜像定位为纯粹的本地开发/编译/测试沙箱，不包含代码托管平台 CLI，以便将平台 Token 与远端仓库操作统一收敛在控制面（`workspace-mcp`）或外部 MCP 中。涉及 PR、Release 等托管平台操作请在宿主机、GitHub 网页端或控制面/外部 MCP 中执行。

### 无头离屏渲染与视觉验收（对接 `workspace-mcp` `read_image`）

使用 `xvfb-run-safe` 包裹 Electron 或 Playwright 命令，即可在无显示器/无 GPU 容器中渲染画面：

```bash
# 在 Xvfb + Mesa llvmpipe 下运行 Electron 或 Playwright（默认 1280x720x24）
xvfb-run-safe npx electron .
XVFB_SCREEN=1920x1080x24 xvfb-run-safe npx playwright test
```

- **截图格式与体积**：保存为标准 `PNG`（优先）、`JPEG` 或 `WebP`，单张控制在 **5 MiB 以内**（`read_image` 不支持 SVG）。
- **推荐落盘路径**：项目根目录 `.artifacts/screenshots/<case_name>.png`（由业务项目 `.gitignore` 忽略），方便模型直接通过 `read_image` 查看。

### 镜像标签与镜像源拉取

在 GitHub 发布标签格式为 `node<major>-v<semver>`（如 `node24-v0.1.0`）的 Release 后，GitHub Actions 会自动执行冒烟验证并推送多架构镜像到 `ghcr.io/hsz1273327/devcontainer-node-electron`：

| 触发条件 | 推送标签示例（以 `node24-v0.1.0` 为例） |
| :--- | :--- |
| Push / PR 到 `main` | 仅本地构建与冒烟验证，不推送远端 |
| 发布 GitHub Release `node24-v0.1.0` | `node24-v0.1.0`、`node24`、`latest` |

```bash
# 官方 GHCR
docker pull ghcr.io/hsz1273327/devcontainer-node-electron:node24-v0.1.0

# 镜像源加速
docker pull ghcr.nju.edu.cn/hsz1273327/devcontainer-node-electron:node24-v0.1.0
docker pull ghcr.m.daocloud.io/hsz1273327/devcontainer-node-electron:node24-v0.1.0
```

### 构建参数说明

| 参数 | 默认值 | 说明 |
| :--- | :--- | :--- |
| `NODE_VERSION` | `24` | 基础镜像 `node:<NODE_VERSION>-bookworm-slim` 主版本号（如 `24`、`26`） |
| `BASE_REGISTRY` | `docker.io/library` | 基础镜像仓库前缀 |
| `APT_MIRROR` | `""` | 可选 Debian APT 镜像源（如 `https://mirrors.tuna.tsinghua.edu.cn/debian`） |
| `NPM_CONFIG_REGISTRY` | `""` | 可选构建期 npm 镜像源（如 `https://registry.npmmirror.com`） |
| `INSTALL_CJK_FONTS` | `true` | 是否预装 `fonts-noto-cjk` 以支持中文 UI 截屏 |
| `USERNAME` / `USER_UID` / `USER_GID` | `dev` / `1000` / `1000` | 默认非 root 用户配置 |

### 本地构建与冒烟测试

```bash
# 默认构建
docker build -t devcontainer-node-electron:local .

# 使用镜像源构建
docker build \
  --build-arg BASE_REGISTRY=docker.m.daocloud.io/library \
  --build-arg APT_MIRROR=https://mirrors.tuna.tsinghua.edu.cn/debian \
  --build-arg NPM_CONFIG_REGISTRY=https://registry.npmmirror.com \
  -t devcontainer-node-electron:local .

# 挂载全新空命名卷运行冒烟测试
docker volume create smoke-node-cache
docker run --rm \
  -v "$PWD/test:/test:ro" \
  -v smoke-node-cache:/cache \
  devcontainer-node-electron:local \
  bash /test/smoke.sh
docker volume rm -f smoke-node-cache
```

### 在 `workspace-mcp` 中接入 `.devcontainer/devcontainer.json`

1. 将 [`examples/devcontainer.json`](examples/devcontainer.json) 复制到项目根目录的 `.devcontainer/devcontainer.json`。
2. 如宿主机使用镜像加速，可将 `"image"` 中的 `ghcr.io` 替换为 `ghcr.nju.edu.cn` 或 `ghcr.m.daocloud.io`。
3. 通过 `workspace-mcp` 的 `devcontainer_control` 或 `devcontainer up --workspace-folder .` 启动容器。

### 发布新版本

在 GitHub 网页端创建并发布标签格式为 `node<major>-v<semver>`（如 `node24-v0.1.0`）的 Release、通过 `workflow_dispatch` 手动触发 `Release` 工作流，或在宿主机使用 `gh` 执行（Dev Container 镜像内不含 `gh`）：

```bash
# 在宿主机执行（Dev Container 镜像内故意不预装 gh）
gh release create node24-v0.1.0 --title "node24-v0.1.0" --generate-notes
```
