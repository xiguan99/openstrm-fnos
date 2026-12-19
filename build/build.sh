#!/bin/bash
# 构建：后端 tsc → 前端静态导出 → pnpm deploy 后端生产依赖
# 前置：build/install.sh
set -uo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SRC="${ROOT}/src"

if [ -n "${NODE_BIN_DIR:-}" ]; then export PATH="${NODE_BIN_DIR}:$PATH"; fi
export COREPACK_HOME="${ROOT}/.corepack"
export npm_config_registry="${npm_config_registry:-https://registry.npmmirror.com}"
export CI=true
export NEXT_TELEMETRY_DISABLED=1

cd "${SRC}" || exit 1
VER=$(node -p 'require("./package.json").version')
echo "== 上游版本 ${VER} =="

echo "== 1/3 后端构建 =="
pnpm --filter @openstrm/backend build || { echo "BACKEND_BUILD_FAIL"; exit 1; }

echo "== 2/3 前端构建 =="
APP_VERSION="${VER}" pnpm --filter @openstrm/frontend build || { echo "FRONTEND_BUILD_FAIL"; exit 1; }

echo "== 3/3 后端生产依赖 deploy =="
rm -rf "${ROOT}/build/deploy-backend"
pnpm deploy --filter @openstrm/backend --prod "${ROOT}/build/deploy-backend" || { echo "DEPLOY_FAIL"; exit 1; }
# 去掉 pnpm deploy 生成的自身包链接（指向工作区源码，打包时是断链）
rm -f "${ROOT}/build/deploy-backend/node_modules/@openstrm/backend"

echo "== 产物尺寸 =="
du -sh "${ROOT}/build/deploy-backend" "${SRC}/apps/frontend/out" 2>/dev/null
echo "BUILD_OK"
