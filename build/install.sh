#!/bin/bash
# 准备源码：拉取上游 OpenStrm 源码并打上本仓库的补丁，然后安装依赖。
# 依赖：git、curl、node >= 24（含 corepack）
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SRC="${ROOT}/src"
UPSTREAM_TAR="${UPSTREAM_TAR:-https://github.com/indown/OpenStrm/archive/refs/tags/v2.29.0.tar.gz}"

if [ -n "${NODE_BIN_DIR:-}" ]; then export PATH="${NODE_BIN_DIR}:$PATH"; fi
command -v node >/dev/null || { echo "✗ 需要 node >= 24" >&2; exit 1; }

export COREPACK_HOME="${ROOT}/.corepack"
export COREPACK_NPM_REGISTRY="${COREPACK_NPM_REGISTRY:-https://registry.npmmirror.com}"
export npm_config_registry="${npm_config_registry:-https://registry.npmmirror.com}"
export npm_config_fetch_timeout=600000
export CI=true

if [ ! -f "${SRC}/package.json" ]; then
    echo "== 拉取上游源码 =="
    mkdir -p "${SRC}"
    curl -fsSL "${UPSTREAM_TAR}" -o /tmp/openstrm-upstream.tar.gz
    tar -xzf /tmp/openstrm-upstream.tar.gz -C "${SRC}" --strip-components=1
fi

echo "== 应用补丁 =="
for p in "${ROOT}"/patches/*.patch; do
    [ -f "$p" ] || continue
    if patch -p1 -d "${SRC}" --dry-run -s -R -f < "$p" >/dev/null 2>&1; then
        echo "  已在应用状态，跳过 $(basename "$p")"
    else
        patch -p1 -d "${SRC}" < "$p"
    fi
done

echo "== pnpm install =="
corepack prepare pnpm@9.12.3 --activate 2>&1 | tail -2
echo "pnpm=$(pnpm -v) node=$(node -v)"
cd "${SRC}"
pnpm install --frozen-lockfile
echo "INSTALL_OK"
