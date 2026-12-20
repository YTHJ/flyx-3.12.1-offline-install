# FLYX 3.12.1 离线安装

原项目 **FLYX**（作者 `kure29`，原地址 <https://github.com/kure29/flyx>）已于 2026-12-17 删库停更。本仓库是非官方社区归档，保存 **3.12.1（最后一个版本）** 的完整离线安装包与一键安装脚本，支持 **本地 SSH 版** 和 **HTTP 源版**。

## 一键安装（二选一，root 执行）

**本地 SSH 版**（下载到本机并自动安装）：

```bash
curl -fsSL https://raw.githubusercontent.com/YTHJ/flyx-3.12.1-offline-install/main/flyx-github-install.sh | sudo bash -s -- ssh
```

**HTTP 源版**（下载后启动 HTTP 分发，并通过 HTTP 自动安装）：

```bash
curl -fsSL https://raw.githubusercontent.com/YTHJ/flyx-3.12.1-offline-install/main/flyx-github-install.sh | sudo bash -s -- http
```

> 只下载、不安装：在命令末尾加 `--download-only`。
> 脚本会自动下载完整离线包、校验 SHA256、解压到对应文件夹并运行安装。两个版本默认目录分别为 `/opt/flyx-3.12.1-offline/local-ssh/` 和 `/opt/flyx-3.12.1-offline/http/`。

装好后浏览器访问 `http://<服务器IP>:6366`，默认账号 `admin_user`，密码 `admin_user`（首次登录后请立即修改）。

只有一个脚本 `flyx-github-install.sh`：传 `ssh` 或 `http` 即分别下载对应版本；不带参数运行会出现版本菜单。更多选项（加速地址、只启动分发、面板 + Agent 等）和手动安装见 **[安装使用说明书.md](安装使用说明书.md)**。

## 安装截图

本地 SSH 版（GitHub 一键安装实测）：

![本地 SSH 版一键安装](docs/screenshots/ssh-install.png)

HTTP 源版（GitHub 一键安装实测）：

![HTTP 源版一键安装](docs/screenshots/http-install.png)

安装完成后的面板登录页：

![面板登录页](docs/screenshots/panel-login.png)

## 原项目与备份说明

- **原作者 / 原项目 / 原地址**：`kure29` / FLYX / <https://github.com/kure29/flyx>（原仓库已删除）
- **备份作用**：非官方、非营利的社区归档，保存原项目最后一个版本的源码和离线安装能力，与原作者无关。
- **许可证**：GPLv3 / Apache 2.0（`LICENSE`、`LICENSE-APACHE`、`NOTICE` 原样取自原项目）。
- **原始源码归档**：`source/flyx-3.12.1-source.tar.gz`，SHA256 `ee68ee419fb1fc67c664162c2af2889ce0fd4a0c65e2e1592b41586ca557a23b`
- **原项目全部文件 SHA256**：`original/ORIGINAL_SHA256SUMS.txt`（1546 个文件）
- **完整离线包**：Release `v3.12.1` 的 `flyx-oneclick-3.12.1.tar.gz`，SHA256 `b110f0376221f395c09922bc5d167d5757dd3bca1247a896079a5fa2c65843aa`
- **新增文件**：`flyx-github-install.sh`（一键脚本）、`README.md`、`安装使用说明书.md`、`原项目说明.md`、`RELEASE_NOTES.md`、`local-ssh/`、`http/`、`source/`、`original/`、`docs/screenshots/`，以及原样保留的 `LICENSE`、`LICENSE-APACHE`、`NOTICE`。完整清单与原文件校验见 **[原项目说明.md](原项目说明.md)**。
- **Release 资产**：`flyx-oneclick-3.12.1.tar.gz`、`.sha256`、`flyx-github-install.sh`、`flyx-3.12.1-source.tar.gz`、`OFFLINE_PACKAGE_SHA256SUMS.txt`（说明见 [RELEASE_NOTES.md](RELEASE_NOTES.md)）。
- **原项目源码备份仓库**：<https://github.com/YTHJ/flyx>

> 本仓库为非官方发布，仅供学习与网络技术研究使用，仅限合法合规用途；使用者自行承担使用风险。
