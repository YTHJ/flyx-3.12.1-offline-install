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

## 共享开关（本地启停 8080 分发服务）

安装后默认会自动启动 8080 节点安装脚本分发服务；也可以进入离线包目录，用一键脚本手动开关共享：

```bash
cd /opt/flyx-3.12.1-offline/local-ssh   # HTTP 源版改成 /opt/flyx-3.12.1-offline/http
sudo bash flyx-install.sh share status  # 查看共享状态
sudo bash flyx-install.sh share on      # 开启共享（启动 8080 分发）
sudo bash flyx-install.sh share off     # 关闭共享（停止分发）

# 可选：用 python3 模式或指定端口（默认 docker / 8080）
sudo bash flyx-install.sh share on --serve-mode python3 --port 8080
```

> 共享服务只允许指向完整离线包目录；若目录是面板部署目录（如 `/opt/flyx-panel`）或包含 `.env`，会直接拒绝启动。docker（Caddy）和 python3 模式都会隐藏点文件、关闭目录列表，`.env` 不会通过 8080 被下载。装完节点后建议执行 `share off` 关闭共享，或用防火墙限制来源 IP。
>
> 原 `serve` / `serve-stop` 模块继续兼容，等价于 `share on` / `share off`。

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
- **完整离线包**：Release `v3.12.1` 的 `flyx-oneclick-3.12.1.tar.gz`，SHA256 `1e052099a9c38d32cd1525e460f1ac53bb7503e3f3ff866de9d2a738868b7318`
- **新增文件**：`flyx-github-install.sh`（一键脚本）、`README.md`、`安装使用说明书.md`、`原项目说明.md`、`RELEASE_NOTES.md`、`local-ssh/`、`http/`、`source/`、`original/`、`docs/screenshots/`，以及原样保留的 `LICENSE`、`LICENSE-APACHE`、`NOTICE`。完整清单与原文件校验见 **[原项目说明.md](原项目说明.md)**。
- **Release 资产**：`flyx-oneclick-3.12.1.tar.gz`、`.sha256`、`flyx-github-install.sh`、`flyx-3.12.1-source.tar.gz`、`OFFLINE_PACKAGE_SHA256SUMS.txt`（说明见 [RELEASE_NOTES.md](RELEASE_NOTES.md)）。
- **原项目源码备份仓库**：<https://github.com/YTHJ/flyx>

> 本仓库为非官方发布，仅供学习与网络技术研究使用，仅限合法合规用途；使用者自行承担使用风险。
