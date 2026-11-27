# OpenStrm 2.28.0.2 for fnOS

首个公开的 OpenStrm 飞牛 fnOS 套件版本，原生构建（随包 Node 24，不依赖系统 Node / Docker / 面板）。

## 安装

1. 下载 `openstrm_v2.28.0.2_x86.fpk`，同时下载 `openstrm_v2.28.0.2_x86.fpk.sha256` 并校验：

   ```bash
   sha256sum -c openstrm_v2.28.0.2_x86.fpk.sha256
   ```

2. fnOS 桌面 → 应用中心 → 右上角「手动安装」→ 选择 `.fpk`。
3. 安装完成后自动运行，桌面出现 OpenStrm 图标；浏览器打开 `http://主机IP:3000/`，首次账号密码均为 `admin`，登录后强制改密码。

## 本版内容

- **原生构建套件**：`app/bin/node` 内置 Node 24，后端 Fastify 与前端静态站点都随包，安装无需联网、无需额外依赖。
- **桌面图标单入口**：3000 为界面/API，8091 为 Emby 302 直链代理。
- **数据留在应用数据目录**：`/vol1/@appdata/openstrm/config`（`openstrm.db`、`app.env`），应用中心升级安装不丢账号与设置。
- **任务控制暂停开关（新增）**：设置 → 任务控制可一键停止/恢复。暂停后不再生成 `.strm`，也不再跑读网盘的后台循环（云下载回执、追更、复制与整理队列、网盘监控），正在执行的任务会被取消；Emby 代理端口 8091 不受影响。

对应上游版本：OpenStrm 2.28.0。

## 校验信息

| 项目 | 值 |
| --- | --- |
| 文件 | `openstrm_v2.28.0.2_x86.fpk` |
| 大小 | 72,298,173 字节 |
| sha256 | `f0131d4f67c128949b88b3b872bd2836ec79508a3f9db9db3cc27d3b819299ee` |

## 说明

- 套件内含上游 OpenStrm（MIT）的构建产物，上游版权归 [indown/OpenStrm](https://github.com/indown/OpenStrm) 所有。
- 本仓库的打包脚本、套件骨架与补丁同为 MIT。构建方法见 README。
