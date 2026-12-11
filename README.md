# OpenStrm for fnOS

把 [OpenStrm](https://github.com/indown/OpenStrm) 打包成飞牛 fnOS（下称 fnOS）套件（`.fpk`）：一键安装即可使用，自带 Node 运行时，不依赖系统 Node、Docker 或面板。

OpenStrm 是 115 / 夸克 / OpenList 等网盘的 Strm 生成与管理平台，可把网盘影视资源生成为 `.strm` 文件交给 Emby / Jellyfin 刮削播放，并自带 Emby 302 直链代理——播放走网盘直链，不占 NAS 带宽。

- 上游项目：<https://github.com/indown/OpenStrm>
- 本仓库：<https://github.com/xiguan99/openstrm-fnos>
- 当前套件版本：**2.29.0.1**（对应上游 2.29.0）

## 特性

- **桌面图标单入口**：从 fnOS 桌面点 OpenStrm 图标即打开 `http://主机IP:3000/`，手机同一入口可用。
- **双端口各自到位**：3000 为管理界面与 API；8091 为 Emby 302 直链代理，Emby 客户端连这个端口即可播放。
- **随包 Node 24**：安装后无需在系统里装 Node，也不会与系统 Node 版本冲突。
- **数据与配置留在 fnOS 应用数据目录**：`/vol1/@appdata/openstrm/config`（`openstrm.db`、`app.env`），卸载重装不丢账号与设置。
- **任务控制（本仓库补丁）**：设置 → 任务控制里可一键「停止任务」，暂停 `.strm` 生成与所有读网盘的后台循环（云下载回执、追更、复制与整理队列、网盘监控），正在执行的任务会被取消；恢复后继续。**Emby 代理端口 8091 不受影响**，暂停期间播放器照常播放。

## 系统要求

| 项目 | 要求 |
| --- | --- |
| 系统 | 飞牛 fnOS（x86_64） |
| 端口 | 3000（界面/API）、8091（Emby 代理）需空闲 |
| 存储 | 安装约 260 MB；`.strm` 文件按实际影片数量占用 |
| 依赖 | 无（不依赖系统 Node、Docker、面板） |

## 安装

1. 下载 `openstrm_v2.29.0.1_x86.fpk`（见 [Releases](https://github.com/xiguan99/openstrm-fnos/releases)），并核对同目录 `.sha256`：

   ```bash
   sha256sum -c openstrm_v2.29.0.1_x86.fpk.sha256
   ```

2. fnOS 桌面 → **应用中心** → 右上角「手动安装」→ 选择该 `.fpk`，按提示安装。
   全新安装会写入默认配置；**升级安装**（同 `appname`、版本号更大）会保留账号、设置与数据库。
3. 安装完成后应用会自动运行，桌面出现 OpenStrm 图标。

> 命令行 `trim-cli app install-fpk` 只接受全新安装；对已安装的应用做覆盖升级会被应用中心拒绝（提示 app already installed），升级请在应用中心「手动安装」上传新包。

## 使用

1. 浏览器打开 `http://主机IP:3000/`，首次登录账号密码均为 `admin`，登录后强制修改密码。
2. 在「设置 → 网盘」里登录 115 / 夸克 / OpenList，配置要生成 `.strm` 的目录。
3. 生成的 `.strm` 默认落在 `/vol1/1000/openstrm`（对应「存储空间1 / rain的文件 / openstrm」）。把同一目录挂进 Emby 或影视的媒体库即可刮削。
4. Emby 客户端添加服务器时填 `http://主机IP:8091/`，播放走 302 直链。
5. 需要对网盘做维护或想暂停同步时，进「设置 → 任务控制」点「停止任务」，完事点「恢复任务」。

### 修改数据目录

编辑 `/vol1/@appdata/openstrm/config/app.env` 里的 `DATA_DIR`，然后在应用中心停止并启动 OpenStrm 生效。

## 常见问题

**8091 访问报 500 / connect ECONNREFUSED？**
说明还没配置 Emby 服务器地址（默认 `172.17.0.1:8096`）。在「设置 → Emby」里填真实地址后重启应用即可。

**手机点图标打不开？**
确认手机与 NAS 在同一网段，并放行 3000 端口；8091 只在播放时需要。

**升级后账号还在吗？**
在。账号、设置、任务与登录凭据都在 `/vol1/@appdata/openstrm/config/openstrm.db`，应用中心升级安装不会覆盖它。

**卸载会不会删掉 `.strm`？**
不会。`.strm` 在 `/vol1/1000/openstrm`，与应用目录无关；卸载默认保留应用数据目录，重装后配置仍在。

**端口冲突？**
在应用中心「设置」里修改端口后重启应用。

## 构建

```bash
# 依赖：git、curl、node >= 24（含 corepack）、patch、fnpack 打包器
export NODE_BIN_DIR=/path/to/node24/bin     # 可选，指定 Node 24
export FNPACK_BIN=/path/to/fnpack-1.2.3-linux-amd64   # 必需，fnOS 官方打包器

bash build/install.sh    # 拉取上游源码 + 打 patches/ 下的补丁 + pnpm install
bash build/build.sh      # 后端 tsc、前端静态导出、后端生产依赖 deploy
bash build/package.sh    # 组装 fnpack/ 并产出 dist/openstrm_v<版本>_x86.fpk
```

目录说明：

- `fnpack/`：套件骨架（`manifest`、`cmd/` 生命周期脚本、`config/`、`app/ui/` 图标）；`fnpack/app/{bin,openstrm}` 由构建脚本生成，不入库。
- `build/`：`install.sh` / `build.sh` / `package.sh`，均按脚本自身位置推导仓库根目录。
- `patches/`：相对上游的补丁（`git diff` 格式，`patch -p1` 应用）。
- `dist/`：只保留 `*.fpk.sha256`，`.fpk` 本身随 Release 发布。

升级套件版本时，改 `fnpack/manifest` 的 `version` 与 `checksum`（`app.tgz` 的 md5），并同步 `VERSION` 与 README。

## 版本

| 套件版本 | 上游版本 | 说明 |
| --- | --- | --- |
| 2.29.0.1 | 2.29.0 | 同步上游 2.29.0；任务控制暂停补丁重放到 2.29.0 基线 |
| 2.28.0.2 | 2.28.0 | 新增「任务控制」暂停开关：暂停 `.strm` 生成与网盘后台循环，Emby 代理不受影响 |
| 2.28.0.1 | 2.28.0 | 首个 fnOS 套件版本，原生构建（随包 Node 24） |

版本号规则：`上游版本.套件构建号`，例如 `2.28.0.2` 表示上游 `2.28.0` 的第 2 次套件构建。

## 许可证

- 本仓库的打包脚本、套件骨架与补丁：[MIT](LICENSE)
- 上游 OpenStrm：MIT，版权归 [indown/OpenStrm](https://github.com/indown/OpenStrm) 所有
