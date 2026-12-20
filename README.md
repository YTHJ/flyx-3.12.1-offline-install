# FLYX 3.12.1 离线安装

> 原项目 **FLYX**（作者 `kure29`，原地址 <https://github.com/kure29/flyx>）已于 2026-12-17 删除仓库并停更。
> 本仓库是 **3.12.1（最后一个版本）** 的社区离线安装归档，非官方发布，与原项目作者无关。
> 详细声明、原始文件校验值与全部新增文件见 [原项目说明.md](原项目说明.md)。

本仓库把 **HTTP 源版** 和 **本地 SSH 版** 两个版本放在一起，并分到两个文件夹：

| 版本 | 仓库目录 | 下载到服务器后的目录 | 适用场景 |
| --- | --- | --- | --- |
| 本地 SSH 版 | `local-ssh/` | `/opt/flyx-3.12.1-offline/local-ssh/` | 把离线包直接放到目标服务器，本机执行安装 |
| HTTP 源版 | `http/` | `/opt/flyx-3.12.1-offline/http/` | 把离线包放在 HTTP 服务器，多台服务器通过 URL 离线安装 |

两个版本使用同一个完整的离线包（Docker 27.5.1、docker compose、面板/Agent/数据库/Caddy 镜像、离线内核、Agent 二进制、源码），安装时会下载到**各自独立的文件夹**，互不覆盖。完整离线包体积超过 GitHub 单文件 100MB 限制，所以放在本仓库的 **Release 资产** 中，仓库内提供脚本和说明书。

---

## 一、GitHub 一键下载并自动运行

在目标服务器（Linux，amd64 / arm64，root）执行下面任意一条命令。脚本会自动从 GitHub Release 下载完整离线包、校验 SHA256、解压到对应版本文件夹，并自动运行。

### 1. 本地 SSH 版（默认只装面板）

```bash
curl -fsSL https://raw.githubusercontent.com/YTHJ/flyx-3.12.1-offline-install/main/flyx-github-install.sh \
  | sudo bash -s -- local-ssh
```

执行完成后：

- 离线包位于 `/opt/flyx-3.12.1-offline/local-ssh/`
- 自动执行 `flyx-install.sh`：安装面板（默认 SQLite、端口 6366/6365）、离线安装 Docker（如本机没有）、并在 8080 端口启动节点安装脚本分发服务
- 浏览器访问 `http://<服务器IP>:6366`，默认账号 `admin_user`，密码 `admin_user`（登录后请立即修改密码）

常用变体（`--` 之后的参数原样传给 `flyx-install.sh`）：

```bash
# 面板 + 本机 Agent（native 模式）
curl -fsSL https://raw.githubusercontent.com/YTHJ/flyx-3.12.1-offline-install/main/flyx-github-install.sh \
  | sudo bash -s -- local-ssh -- --with-agent

# 只装节点 Agent（需要面板「服务器」页的密钥）
curl -fsSL https://raw.githubusercontent.com/YTHJ/flyx-3.12.1-offline-install/main/flyx-github-install.sh \
  | sudo bash -s -- local-ssh -- agent -a <面板IP>:6365 -s <服务器密钥>

# 只下载并校验，不自动运行
curl -fsSL https://raw.githubusercontent.com/YTHJ/flyx-3.12.1-offline-install/main/flyx-github-install.sh \
  | sudo bash -s -- --no-run local-ssh
```

### 2. HTTP 源版

```bash
curl -fsSL https://raw.githubusercontent.com/YTHJ/flyx-3.12.1-offline-install/main/flyx-github-install.sh \
  | sudo bash -s -- http
```

执行完成后：

- 离线包位于 `/opt/flyx-3.12.1-offline/http/`
- 自动启动 HTTP 分发服务（默认 8080 端口，有 python3 时用 python3，否则用 docker / 先离线安装 Docker）
- 自动通过 HTTP 地址执行 `--url http://<本机IP>:8080` 安装面板

其他用法：

```bash
# 只作为 HTTP 源服务器（只下载 + 启动分发，不安装面板）
curl -fsSL https://raw.githubusercontent.com/YTHJ/flyx-3.12.1-offline-install/main/flyx-github-install.sh \
  | sudo bash -s -- http --serve-only

# 手动指定对外地址 / 端口
curl -fsSL https://raw.githubusercontent.com/YTHJ/flyx-3.12.1-offline-install/main/flyx-github-install.sh \
  | sudo bash -s -- --http-url http://1.2.3.4:8080 --serve-port 8080 http --serve-only
```

HTTP 源服务器上可以直接给其他服务器使用的命令：

```bash
# 面板服务器
curl -fsSL http://<HTTP源IP>:8080/flyx-install.sh | sudo bash -s -- --url http://<HTTP源IP>:8080

# 节点服务器（密钥在面板「服务器」页获取）
curl -fsSL http://<HTTP源IP>:8080/flyx-install.sh | sudo bash -s -- --url http://<HTTP源IP>:8080 \
  agent -a <面板IP>:6365 -s <服务器密钥>
```

### 3. 一键脚本常用选项

| 选项 | 说明 |
| --- | --- |
| `--base-dir DIR` | 安装根目录，默认 `/opt/flyx-3.12.1-offline`；两个版本分别在其下的 `local-ssh/`、`http/` |
| `--repo OWNER/REPO` | GitHub 仓库，默认 `YTHJ/flyx-3.12.1-offline-install` |
| `--tag TAG` | Release 标签，默认 `v3.12.1` |
| `--mirror URL` | GitHub 加速地址；也支持环境变量 `FLYX_GH_MIRROR`。默认先直连 GitHub，失败后自动尝试 `gcode.hostcentral.cc` |
| `--no-mirror` | 只直连 GitHub，不使用自动加速 |
| `--cache-tar FILE` | 使用本地已有的离线包（需 SHA256 一致） |
| `--redownload` | 强制重新下载/解压，旧目录自动改名备份 |
| `--no-run` | 只下载并校验，不自动运行 |
| `--http-url URL` | HTTP 源版对外地址（默认自动取本机 IP:8080） |
| `--serve-port PORT` | HTTP 源版分发端口，默认 `8080` |
| `--serve-mode MODE` | HTTP 源版分发方式：`python3` 或 `docker` |
| `--serve-only` | HTTP 源版只启动分发服务，不安装面板 |
| `--` | 之后的参数原样传给 `flyx-install.sh`（如 `--with-agent`、`agent -a ... -s ...`、`kernels` 等） |

> 直连 GitHub 较慢或失败时，可显式指定加速地址，例如：
> `... | sudo bash -s -- --mirror https://gcode.hostcentral.cc local-ssh`
> 如果连 `flyx-github-install.sh` 本身都下载困难，可以把脚本地址前加同样的加速前缀，或先下载脚本再执行。

完整参数、安装后配置、离线内核、卸载和常见问题见 **[安装使用说明书.md](安装使用说明书.md)**。

---

## 二、仓库目录

```
flyx-3.12.1-offline-install/
├── README.md                     本文件（项目首页）
├── 安装使用说明书.md              完整安装与使用说明（两个版本 + 一键脚本 + 所有参数）
├── 原项目说明.md                  原作者、原项目地址、备份作用、原始文件 SHA256、新增文件说明
├── flyx-github-install.sh         GitHub 一键下载并自动运行脚本（两个版本分不同文件夹）
├── local-ssh/
│   ├── README.md                  本地 SSH 版说明
│   └── run.sh                     该版本快捷入口（调用根目录脚本）
├── http/
│   ├── README.md                  HTTP 源版说明
│   └── run.sh                     该版本快捷入口（调用根目录脚本）
├── source/
│   └── flyx-3.12.1-source.tar.gz  原项目 3.12.1 原始源码归档（未修改）
├── original/
│   ├── ORIGINAL_SHA256SUMS.txt    原项目 1546 个文件的逐文件 SHA256 清单
│   ├── OFFLINE_PACKAGE_SHA256SUMS.txt  离线包内部文件的 SHA256 清单
│   └── OFFLINE_PACKAGE_README.md  离线包内原始使用说明（参考副本）
├── LICENSE / LICENSE-APACHE / NOTICE  原项目许可证与声明（原样保留）
└── RELEASE_NOTES.md               Release 说明
```

## 三、Release 资产（标签 `v3.12.1`）

GitHub 单文件上限 100MB，完整离线包放在 Release 中：

| 资产 | 说明 | SHA256 |
| --- | --- | --- |
| `flyx-oneclick-3.12.1.tar.gz` | 完整离线包（约 938 MiB，解压后约 1.1 GiB，含 amd64 + arm64） | `b110f0376221f395c09922bc5d167d5757dd3bca1247a896079a5fa2c65843aa` |
| `flyx-oneclick-3.12.1.tar.gz.sha256` | 上面离线包的校验文件 | - |
| `flyx-github-install.sh` | 一键脚本副本 | - |
| `flyx-3.12.1-source.tar.gz` | 原项目源码归档副本 | `ee68ee419fb1fc67c664162c2af2889ce0fd4a0c65e2e1592b41586ca557a23b` |
| `OFFLINE_PACKAGE_SHA256SUMS.txt` | 离线包内部文件 SHA256 清单 | - |

离线包中包含：

- Docker 27.5.1 静态二进制 + docker compose 插件（amd64 / arm64）
- 面板前端、面板后端、Agent、Caddy、PostgreSQL 镜像 tar（amd64 / arm64）
- 第三方内核原始归档：Xray 26.11.9、sing-box 1.14.10、Snell 4.1.1 / 5.0.1 / 6.0.0、Mieru 3.41.0、realm 2.9.6、ShadowTLS 0.2.25、v2fly geo
- Agent 原生二进制（native 模式，amd64 / arm64）
- 离线安装/卸载/内核预置/HTTP 分发脚本
- 原始源码归档

## 四、原项目与备份说明（非原项目内容）

- **原项目作者**：kure29（<https://github.com/kure29>）
- **原项目地址**：<https://github.com/kure29/flyx>（原仓库已删除）
- **原项目名称 / 版本**：FLYX / 3.12.1（最后一个版本）
- **原项目许可证**：GPLv3 / Apache 2.0（仓库内 `LICENSE`、`LICENSE-APACHE`、`NOTICE` 取自原项目源码包，原样保留）
- **备份作用**：非官方、非营利的社区归档，用于保存原项目最后版本的源码与离线安装能力，与原作者无关
- **原始源码归档**：`source/flyx-3.12.1-source.tar.gz`
- **原始源码归档 SHA256**：`ee68ee419fb1fc67c664162c2af2889ce0fd4a0c65e2e1592b41586ca557a23b`
- **全部原文件 SHA256 清单**：`original/ORIGINAL_SHA256SUMS.txt`（共 1546 个原项目文件；清单自身 SHA256 为 `a2e064b30611dbbd9316cfeb006b1606bd35d7dded99eef68fffb68da4ba2008`）
- **原 `README.md` SHA256**：`3aedc1e966747496022711a58c9da7567280fc47060fee2b5e36316b2ebc8beb`
- **离线安装包 SHA256**：`flyx-oneclick-3.12.1.tar.gz` = `b110f0376221f395c09922bc5d167d5757dd3bca1247a896079a5fa2c65843aa`
- **原项目源码备份仓库**：<https://github.com/YTHJ/flyx>（原版源码逐字节备份 + Release + GHCR 原版镜像）

### 本仓库新增文件说明

1. `flyx-github-install.sh`：GitHub 一键下载并自动运行脚本（本地 SSH 版 / HTTP 源版分文件夹）；
2. `README.md`、`安装使用说明书.md`、`原项目说明.md`、`RELEASE_NOTES.md`：说明文档；
3. `local-ssh/README.md`、`local-ssh/run.sh`、`http/README.md`、`http/run.sh`：两个版本的入口与说明；
4. `local-ssh/`、`http/` 文件夹在服务器上解压得到的完整离线包内容来自 Release 资产，未改动离线包内已有文件；
5. `original/ORIGINAL_SHA256SUMS.txt`、`original/OFFLINE_PACKAGE_SHA256SUMS.txt`、`original/OFFLINE_PACKAGE_README.md`：原项目与离线包的校验/参考文件；
6. Release 资产：见上一节。

除上述新增内容外，原项目源码归档、许可证及离线包中来自原项目的文件均未修改（离线安装脚本、补丁后端镜像等改动来源与说明见 [原项目说明.md](原项目说明.md)）。

---

## 五、许可与免责声明

- 原项目以 GPLv3 协议开源，详见 [LICENSE](LICENSE)；第三方组件声明见 [NOTICE](NOTICE)。
- 本仓库为社区归档与离线安装整理，**非官方**发布，仅供学习与网络技术研究使用，仅限合法合规用途。
- 使用者须确保使用行为符合所在国家或地区法律法规，并自行承担使用风险。
