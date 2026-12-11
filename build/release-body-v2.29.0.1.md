# OpenStrm 2.29.0.1 for fnOS

同步上游 OpenStrm 2.29.0 的飞牛 fnOS 套件版本：原生构建，随包 Node 24，不依赖系统 Node / Docker / 面板。

## 安装

1. 下载 `openstrm_v2.29.0.1_x86.fpk`，同时下载 `openstrm_v2.29.0.1_x86.fpk.sha256` 并校验：

   ```bash
   sha256sum -c openstrm_v2.29.0.1_x86.fpk.sha256
   ```

2. fnOS 桌面 → 应用中心 → 右上角「手动安装」→ 选择 `.fpk`。
3. 安装完成后自动运行，桌面出现 OpenStrm 图标；浏览器打开 `http://主机IP:3000/`，首次账号密码均为 `admin`，登录后强制改密码。

## 本版内容

- **同步上游 OpenStrm 2.29.0**（上游更新见 [indown/OpenStrm](https://github.com/indown/OpenStrm)）。
- **任务控制暂停补丁重放**：补丁基于 2.29.0 重新生成。暂停后不再生成 `.strm`，也不再跑读网盘的后台循环，正在执行的任务会被取消；Emby 代理端口 8091 不受影响。
- **修正版本号硬编码**：套件启动脚本此前固定注入 `APP_VERSION=2.28.0`，会覆盖后端真实版本号（`/api/health` 显示旧版本）；本版改为 2.29.0。

对应上游版本：OpenStrm 2.29.0。

## 校验信息

| 项目 | 值 |
| --- | --- |
| 文件 | `openstrm_v2.29.0.1_x86.fpk` |
| 大小 | 72,360,937 字节 |
| sha256 | `1506a5eac0b04f0364de9469aaecc86ed64fa09460471403ba0cc2a7449e12cd` |

## 说明

- 套件内含上游 OpenStrm（MIT）的构建产物，上游版权归 [indown/OpenStrm](https://github.com/indown/OpenStrm) 所有。
- 本仓库的打包脚本、套件骨架与补丁同为 MIT。构建方法见 README。
