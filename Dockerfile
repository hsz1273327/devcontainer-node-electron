# syntax=docker/dockerfile:1.7

ARG BASE_REGISTRY=docker.io/library
ARG NODE_VERSION=24

FROM ${BASE_REGISTRY}/node:${NODE_VERSION}-bookworm-slim

LABEL org.opencontainers.image.source="https://github.com/hsz1273327/devcontainer-node-electron" \
      org.opencontainers.image.description="Multi-arch Node.js & Electron Dev Container image with Xvfb, Mesa software rendering, CJK fonts, and native addon toolchain for VS Code and workspace-mcp." \
      org.opencontainers.image.licenses="MIT"

ARG APT_MIRROR=""
ARG NPM_CONFIG_REGISTRY=""
ARG INSTALL_CJK_FONTS=true
ARG USERNAME=dev
ARG USER_UID=1000
ARG USER_GID=1000

# Layer 1: Core utilities, native addon (node-gyp) toolchain, Electron/Chromium runtime libs, Xvfb, Mesa, and fonts
# Forge CLIs (gh, tea) are intentionally omitted so platform tokens stay in the control plane / MCP.
RUN set -eux; \
    if [ -n "${APT_MIRROR}" ]; then \
        if [ -f /etc/apt/sources.list.d/debian.sources ]; then \
            sed -i "s|http://deb.debian.org|${APT_MIRROR}|g; s|https://deb.debian.org|${APT_MIRROR}|g" /etc/apt/sources.list.d/debian.sources; \
        elif [ -f /etc/apt/sources.list ]; then \
            sed -i "s|http://deb.debian.org|${APT_MIRROR}|g; s|https://deb.debian.org|${APT_MIRROR}|g" /etc/apt/sources.list; \
        fi; \
    fi; \
    apt-get update; \
    CJK_PKGS=""; \
    if [ "${INSTALL_CJK_FONTS}" = "true" ]; then \
        CJK_PKGS="fonts-noto-cjk"; \
    fi; \
    DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
        bash \
        ca-certificates \
        curl \
        fd-find \
        fontconfig \
        fonts-dejavu-core \
        ${CJK_PKGS} \
        g++ \
        gcc \
        git \
        jq \
        libasound2 \
        libatk-bridge2.0-0 \
        libatk1.0-0 \
        libcups2 \
        libdbus-1-3 \
        libdrm2 \
        libegl1 \
        libgbm1 \
        libgl1 \
        libgl1-mesa-dri \
        libgles2 \
        libgtk-3-0 \
        libnspr4 \
        libnss3 \
        libxcomposite1 \
        libxdamage1 \
        libxfixes3 \
        libxkbcommon0 \
        libxrandr2 \
        libxshmfence1 \
        make \
        mesa-utils \
        openssh-client \
        pkg-config \
        python3 \
        ripgrep \
        sudo \
        unzip \
        xauth \
        xvfb; \
    fc-cache -f || true; \
    ln -sf /usr/bin/fdfind /usr/local/bin/fd; \
    rm -rf /var/lib/apt/lists/*

# Layer 2: Corepack (pnpm & yarn) pre-cached in /opt/corepack + safe Xvfb wrapper
ENV COREPACK_HOME=/opt/corepack \
    COREPACK_ENABLE_DOWNLOAD_PROMPT=0

RUN set -eux; \
    if [ -n "${NPM_CONFIG_REGISTRY}" ]; then \
        export npm_config_registry="${NPM_CONFIG_REGISTRY}"; \
    fi; \
    mkdir -p /opt/corepack; \
    corepack enable; \
    corepack prepare pnpm@latest --activate; \
    pnpm --version

COPY --chmod=0755 bin/xvfb-run-safe /usr/local/bin/xvfb-run-safe

# Layer 3: Non-root user (renaming node:1000 -> dev:1000 if present), writable cache dirs, and git safe.directory
ENV NPM_CONFIG_CACHE=/cache/npm \
    PNPM_STORE_DIR=/cache/pnpm-store \
    YARN_CACHE_FOLDER=/cache/yarn \
    PLAYWRIGHT_BROWSERS_PATH=/cache/ms-playwright \
    ELECTRON_CACHE=/cache/electron \
    ELECTRON_BUILDER_CACHE=/cache/electron-builder \
    XDG_CACHE_HOME=/cache/xdg \
    PATH=/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin

RUN set -eux; \
    if getent group "${USER_GID}" >/dev/null 2>&1; then \
        OLD_GROUP="$(getent group "${USER_GID}" | cut -d: -f1)"; \
        if [ "${OLD_GROUP}" != "${USERNAME}" ]; then \
            groupmod -n "${USERNAME}" "${OLD_GROUP}"; \
        fi; \
    else \
        groupadd --gid "${USER_GID}" "${USERNAME}"; \
    fi; \
    if getent passwd "${USER_UID}" >/dev/null 2>&1; then \
        OLD_USER="$(getent passwd "${USER_UID}" | cut -d: -f1)"; \
        if [ "${OLD_USER}" != "${USERNAME}" ]; then \
            usermod -l "${USERNAME}" -d "/home/${USERNAME}" -m "${OLD_USER}"; \
        fi; \
    else \
        useradd --uid "${USER_UID}" --gid "${USER_GID}" -m -s /bin/bash "${USERNAME}"; \
    fi; \
    echo "${USERNAME} ALL=(root) NOPASSWD:ALL" > "/etc/sudoers.d/${USERNAME}"; \
    chmod 0440 "/etc/sudoers.d/${USERNAME}"; \
    mkdir -p /cache/npm /cache/pnpm-store /cache/yarn /cache/ms-playwright /cache/electron /cache/electron-builder /cache/xdg /workspaces; \
    chown -R "${USER_UID}:${USER_GID}" /cache /workspaces /opt/corepack

USER ${USERNAME}

RUN git config --global --add safe.directory '*'

WORKDIR /workspaces

CMD ["bash"]
