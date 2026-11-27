#!/bin/bash
# 打包：把 fnpack/ 骨架 + 构建产物组装成 fnOS 套件（.fpk）
# 前置：build/install.sh、build/build.sh
# 需要：fnpack 打包器（环境变量 FNPACK_BIN 指定，或放在 build/fnpack-1.2.3-linux-amd64）
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SRC="${ROOT}/src"
FP="${ROOT}/fnpack"
BUILD="${ROOT}/build"
DIST="${ROOT}/dist"
STAGE="${BUILD}/fnpack_x86"
FNPACK_BIN="${FNPACK_BIN:-${BUILD}/fnpack-1.2.3-linux-amd64}"

if [ -n "${NODE_BIN_DIR:-}" ]; then export PATH="${NODE_BIN_DIR}:$PATH"; fi

VER=$(sed -n 's/^version[[:space:]]*=[[:space:]]*//p' "${FP}/manifest" | head -1 | tr -d '[:space:]')
UP_VER=$(node -p "require('${SRC}/package.json').version" 2>/dev/null || echo "?")
log() { echo "[$(date '+%H:%M:%S')] $*"; }

log "打包 OpenStrm（包版本 ${VER} / 上游 ${UP_VER}）"

# ── 0) 把构建产物放进 fnpack ───────────────────────────────────────
NODE_BIN="${NODE_BIN:-$(command -v node || true)}"
[ -n "${NODE_BIN}" ] || { echo "✗ 找不到 node（可用 NODE_BIN 指定）" >&2; exit 1; }
mkdir -p "${FP}/app/bin" "${FP}/app/openstrm"
cp -f "${NODE_BIN}" "${FP}/app/bin/node"
chmod 0755 "${FP}/app/bin/node"
rm -rf "${FP}/app/openstrm/backend" "${FP}/app/openstrm/frontend"
cp -a "${BUILD}/deploy-backend" "${FP}/app/openstrm/backend"
cp -a "${SRC}/apps/frontend/out" "${FP}/app/openstrm/frontend"
printf '%s\n' "${UP_VER}" > "${FP}/app/openstrm/VERSION"

# ── 1) 前置自检 ────────────────────────────────────────────────────
[ -f "${FP}/app/openstrm/backend/dist/index.js" ]  || { echo "✗ 缺少 backend/dist/index.js（先跑 build/build.sh）" >&2; exit 1; }
[ -f "${FP}/app/openstrm/backend/dist/proxy.js" ]  || { echo "✗ 缺少 backend/dist/proxy.js" >&2; exit 1; }
[ -f "${FP}/app/openstrm/frontend/index.html" ]    || { echo "✗ 缺少前端静态导出 index.html" >&2; exit 1; }
[ -f "${FP}/app/openstrm/backend/node_modules/better-sqlite3/build/Release/better_sqlite3.node" ] \
    || { echo "✗ 缺少 better-sqlite3 原生模块（ABI 需匹配随包 node 24）" >&2; exit 1; }
for f in manifest cmd/main cmd/install_callback cmd/uninstall_callback cmd/upgrade_callback \
         config/privilege config/resource app/ui/config ICON.PNG ICON_256.PNG \
         app/ui/images/icon_64.png app/ui/images/icon_256.png app/openstrm/VERSION; do
    [ -f "${FP}/$f" ] || { echo "✗ 包内缺少 $f" >&2; exit 1; }
done
[ -x "${FP}/cmd/main" ] || { echo "✗ cmd/main 不可执行" >&2; exit 1; }
chmod +x "${FP}"/cmd/*
log "✓ 前置自检通过"

# ── 2) 组装 stage ──────────────────────────────────────────────────
rm -rf "${STAGE}"
mkdir -p "${STAGE}"
cd "${FP}"
tar -cf - . | (cd "${STAGE}" && tar -xf -)
log "stage 组装完成（$(du -sh "${STAGE}" | cut -f1)）"

# ── 3) 包内不得有指向包外的符号链接 ────────────────────────────────
BAD=$(cd "${STAGE}" && find . -type l | while read -r l; do
    t=$(readlink -f "$l" 2>/dev/null || true)
    case "$t" in "$PWD"/*) : ;; *) echo "$l -> ${t:-<broken>}";; esac
done)
if [ -n "${BAD}" ]; then
    echo "✗ 发现指向包外/断链的符号链接：" >&2
    echo "${BAD}" | head -10 >&2
    exit 1
fi
log "✓ 符号链接检查通过"

# ── 4) fnpack 打包 ─────────────────────────────────────────────────
[ -x "${FNPACK_BIN}" ] || { echo "✗ 缺少 fnpack：设置 FNPACK_BIN，或把 fnpack-1.2.3-linux-amd64 放到 build/" >&2; exit 1; }
cp "${FNPACK_BIN}" "${STAGE}/fnpack-1.2.3-linux-amd64"
chmod +x "${STAGE}/fnpack-1.2.3-linux-amd64"
( cd "${STAGE}" && ./fnpack-1.2.3-linux-amd64 build )
OUT_SRC=$(find "${STAGE}" -maxdepth 1 -name '*.fpk' | head -1)
[ -n "${OUT_SRC}" ] || { echo "✗ fnpack 未产出 fpk" >&2; exit 1; }

mkdir -p "${DIST}"
OUT="${DIST}/openstrm_v${VER}_x86.fpk"
mv -f "${OUT_SRC}" "${OUT}"
(cd "${DIST}" && sha256sum "$(basename "${OUT}")" > "$(basename "${OUT}").sha256")

echo
echo "════ 产物 ════"
ls -l "${OUT}"
sha256sum "${OUT}"
echo "包版本 ${VER}（上游 ${UP_VER}），大小 $(du -h "${OUT}" | cut -f1)"
