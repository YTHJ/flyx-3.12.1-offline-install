# FLYX 3.12.1 离线安装 — Release v3.12.1

原项目 `kure29/flyx` 已于 2026-12-17 删库停更。本 Release 提供 FLYX 3.12.1 的**完整离线安装包**，
配合本仓库脚本，可完全离线安装面板与节点 Agent（支持 amd64 / arm64）。

## 2026-12-21 更新（离线包重新打包）

- 一键安装脚本新增共享开关 `share`：`sudo bash flyx-install.sh share on|status|off`，用于启停 8080 节点安装脚本分发服务；原 `serve` / `serve-stop` 继续兼容。
- 分发服务加固：只允许共享完整离线包目录，拒绝面板部署目录（如 `/opt/flyx-panel`）及任何包含 `.env` 的目录；Caddy（docker 模式）与 python3 模式都会隐藏点文件、关闭目录列表，`.env` 无法通过 8080 下载。
- 离线包 `flyx-oneclick-3.12.1.tar.gz` 重新打包，SHA256 更新为 `1e052099a9c38d32cd1525e460f1ac53bb7503e3f3ff866de9d2a738868b7318`。
- `README.md`、`安装使用说明书.md`、各子目录 README 同步补充共享开关说明。

## 两个版本（分不同文件夹）

| 版本 | 仓库目录 | 一键命令 |
| --- | --- | --- |
| 本地 SSH 版 | `local-ssh/` | `curl -fsSL https://raw.githubusercontent.com/YTHJ/flyx-3.12.1-offline-install/main/flyx-github-install.sh \| sudo bash -s -- ssh` |
| HTTP 源版 | `http/` | `curl -fsSL https://raw.githubusercontent.com/YTHJ/flyx-3.12.1-offline-install/main/flyx-github-install.sh \| sudo bash -s -- http` |

一键脚本会把完整离线包分别解压到：

- `/opt/flyx-3.12.1-offline/local-ssh/`
- `/opt/flyx-3.12.1-offline/http/`

并自动校验、自动运行。详细选项与手动安装方式见仓库内 [安装使用说明书.md](https://github.com/YTHJ/flyx-3.12.1-offline-install/blob/main/安装使用说明书.md)。

## 本 Release 资产

| 资产 | 说明 | SHA256 |
| --- | --- | --- |
| `flyx-oneclick-3.12.1.tar.gz` | 完整离线包（约 938 MiB，含 amd64 + arm64） | `1e052099a9c38d32cd1525e460f1ac53bb7503e3f3ff866de9d2a738868b7318` |
| `flyx-oneclick-3.12.1.tar.gz.sha256` | 离线包 SHA256 校验文件 | - |
| `flyx-github-install.sh` | GitHub 一键下载并自动运行脚本副本 | - |
| `flyx-3.12.1-source.tar.gz` | 原项目源码归档副本（未修改） | `ee68ee419fb1fc67c664162c2af2889ce0fd4a0c65e2e1592b41586ca557a23b` |
| `OFFLINE_PACKAGE_SHA256SUMS.txt` | 离线包内部文件 SHA256 清单 | - |

## 离线包内容

- Docker 27.5.1 静态二进制 + docker compose 插件（amd64 / arm64）
- 面板后端 / 前端、Agent、Caddy、PostgreSQL 镜像 tar（amd64 / arm64）
- 第三方内核原始归档：Xray 26.11.9、sing-box 1.14.10、Snell 4.1.1 / 5.0.1 / 6.0.0、Mieru 3.41.0、realm 2.9.6、ShadowTLS 0.2.25、v2fly geo
- Agent 原生二进制（native 模式，amd64 / arm64）
- 离线安装 / 卸载 / 内核预置 / HTTP 分发脚本与校验文件
- 原始源码归档

## 校验

```bash
sha256sum -c flyx-oneclick-3.12.1.tar.gz.sha256
# 解压到任意目录后
bash flyx-install.sh verify
```

## 说明

- 本仓库为非官方社区归档，与原项目作者 `kure29` 无关；原项目采用 GPLv3，详见仓库内 `LICENSE`、`LICENSE-APACHE`、`NOTICE`。
- 原始文件 SHA256、离线安装包改动说明（含离线补丁版后端镜像）与全部新增文件见仓库内 [原项目说明.md](https://github.com/YTHJ/flyx-3.12.1-offline-install/blob/main/原项目说明.md)。
- 仅供学习与网络技术研究使用，仅限合法合规用途。
