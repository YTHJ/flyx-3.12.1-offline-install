# FLYX 3.12.1 离线一键安装包（使用说明）

全部依赖都已打包：Docker 27.5.1 静态二进制、docker compose 插件、面板镜像、Agent 镜像、内核、Agent 二进制。
**全程不需要联网**（只有 `--domain` 申请 HTTPS 证书需要联网）。

安装入口只有一个脚本：`flyx-install.sh`，所有模块都可以单独安装。
支持 amd64 / arm64；需要 root 运行。

---

## 一、两种用法（二选一）

### 方式 A：本地 SSH 版（上传离线包到服务器直接装）

```bash
# 1) 把离线包上传到服务器并解压，进入目录
tar -xzf flyx-oneclick-3.12.1.tar.gz
cd flyx-oneclick

# 2) 只装面板（默认 SQLite、端口 6366/6365、账号 admin_user/admin_user）
#    装完会自动在 8080 端口启动「节点安装脚本分发服务」
sudo bash flyx-install.sh

# 3) 面板 + 本机 Agent 一起装（Agent 默认 native 模式，不需要 Docker 容器）
sudo bash flyx-install.sh --with-agent

# 也可选 --agent-mode docker 或 --agent-mode compose
sudo bash flyx-install.sh --with-agent --agent-mode docker
```

装完后：
- 打开浏览器访问 `http://<服务器IP>:6366`，账号 `admin_user`，密码 `admin_user`（请马上改密码）。
- 在面板「服务器」页点「安装」复制到的三行安装命令（一键脚本 / Docker / Docker Compose）
  **已经指向本机 8080 分发服务**，在节点服务器上直接粘贴执行即可离线安装 Agent。

### 方式 B：HTTP 源版（离线包放到你自己的 HTTP 服务器）

把整个 `flyx-oneclick` 目录原样放到任意 HTTP 服务器（nginx / caddy / python3 http.server 都可以，
支持 `http://服务器:端口` 或带子路径如 `http://服务器:端口/flyx`）：

```bash
# 在面板服务器上执行，装面板（面板里生成的安装命令会指向这个 HTTP 地址）
curl -fsSL http://服务器:端口/flyx-install.sh | sudo bash -s -- --url http://服务器:端口

# 在节点服务器上执行（也可以直接用面板里复制的命令）
curl -fsSL http://服务器:端口/flyx-install.sh | sudo bash -s -- --url http://服务器:端口 \
  agent -a <面板IP>:6365 -s <服务器密钥>
```

HTTP 模式会自动按 `SHA256SUMS.txt` 校验下载到的每个文件，校验失败会停止安装。

---

## 二、常用命令（模块可单独使用）

| 命令 | 作用 |
| --- | --- |
| `sudo bash flyx-install.sh` | 安装面板（默认 SQLite，端口 6366/6365）+ 自动启动 8080 分发服务 |
| `sudo bash flyx-install.sh --with-agent` | 面板 + 本机 Agent（native）一起装，自动配对 |
| `sudo bash flyx-install.sh --with-agent --agent-mode docker` | 面板 + 本机 Agent（Docker 容器） |
| `sudo bash flyx-install.sh agent -a 面板IP:6365 -s 密钥` | 只装 Agent（native，默认） |
| `sudo bash flyx-install.sh agent -a 面板IP:6365 -s 密钥 --agent-mode docker` | 只装 Agent（docker） |
| `sudo bash flyx-install.sh agent -a 面板IP:6365 -s 密钥 --agent-mode compose` | 只装 Agent（docker compose） |
| `sudo bash flyx-install.sh docker` | 只装 Docker + compose（离线） |
| `sudo bash flyx-install.sh kernels` | 预置离线内核到 `/etc/flyx-agent/kernels` |
| `sudo bash flyx-install.sh share on` | 开启节点安装脚本共享（启动 8080 分发服务，默认 docker 模式） |
| `sudo bash flyx-install.sh share status` | 查看共享状态 |
| `sudo bash flyx-install.sh share off` | 关闭共享（停止分发服务） |
| `sudo bash flyx-install.sh share on --serve-mode python3` | 用 python3 启动分发服务（不依赖 Docker） |
| `sudo bash flyx-install.sh serve` | 启动 8080 分发服务（等价 share on，默认 docker 模式） |
| `sudo bash flyx-install.sh serve --serve-mode python3` | 用 python3 启动分发服务（不依赖 Docker） |
| `sudo bash flyx-install.sh serve-stop` | 停止分发服务（等价 share off） |
| `sudo bash flyx-install.sh uninstall-panel --purge --yes` | 彻底卸载面板（删除数据卷） |
| `sudo bash flyx-install.sh uninstall-agent --purge --yes` | 彻底卸载 Agent（删除数据目录） |
| `sudo bash flyx-install.sh verify` | 校验离线包完整性 |
| `sudo bash flyx-install.sh help` | 查看全部选项和示例 |

---

## 三、面板选项速查

| 选项 | 说明 |
| --- | --- |
| `--with-agent` | 面板装好后自动建节点、取密钥并安装本机 Agent（要求默认密码未被修改） |
| `--agent-mode native\|docker\|compose` | Agent 安装方式，默认 `native` |
| `--privileged` | docker/compose 模式 Agent 使用完整特权 |
| `--db sqlite\|postgres` | 面板数据库，默认 `sqlite` |
| `--domain 域名 --email 邮箱` | 同时用 Caddy 配 HTTPS（Let's Encrypt，需要联网） |
| `--ipv6` | 使用 IPv6 版 compose 配置 |
| `--frontend-port PORT` / `--backend-port PORT` | 面板端口，默认 6366 / 6365 |
| `--dir DIR` | 面板部署目录，默认 `/opt/flyx-panel` |
| `--dist-url URL` | 自定义节点分发地址（设置后不再自动启动分发服务） |
| `--no-serve` | 面板装好后不自动启动 8080 分发服务 |
| `--force` | 已有部署时备份旧配置后覆盖重装（沿用原密钥/数据库密码） |
| `--skip-load` | 跳过 docker load（镜像已导入过） |

其他选项：Agent 用 `-a/--addr`、`-s/--secret`、`--data-dir`（默认 `/etc/flyx-agent`）、`--privileged`；
分发服务用 `--serve-mode docker|python3`、`--port`（默认 8080）。

---

## 四、说明

1. **默认只装面板**。面板默认 SQLite 数据库、端口 6366（前端）/ 6365（后端）、默认账号 `admin_user / admin_user`。
2. **节点安装命令**：面板「服务器 → 安装」里的三个标签（一键脚本 / Docker / Docker Compose）已离线化，
   生成的是 `curl -fsSL http://<分发地址>/flyx-install.sh | sudo bash -s -- --url http://<分发地址> agent -a ... -s ...`，
   默认对应 native / docker / compose 三种模式。
   - 本地 SSH 版默认分发地址是 `http://<面板服务器IP>:8080`（自动启动的 serve）；
   - HTTP 源版是安装面板时 `--url` 指定的地址（写入 `.env` 的 `FLYX_DIST_URL`）。
3. **离线内核**：执行 `sudo bash flyx-install.sh kernels` 后，在面板「内核」里按以下版本安装即可（不再联网）：
   Xray `latest` 或 `26.11.9`、sing-box `1.14.10`、Snell `5.0.1` / `6.0.0` / `4.1.1`、
   Mieru `3.41.0`、realm `2.9.6`，以及 ShadowTLS 0.2.25（Snell 附加组件）。
4. **自定义分发端口**：serve 默认 8080。若想换端口，需重装面板时加
   `--dist-url http://服务器IP:端口 --no-serve`，再 `sudo bash flyx-install.sh share on --port 端口`。
5. **共享开关与 `.env` 安全**：
   - 在离线包目录内可随时用 `sudo bash flyx-install.sh share on` / `share status` / `share off` 开关节点安装脚本共享。
   - 共享服务只允许指向完整离线包目录；如果目录是面板部署目录（如 `/opt/flyx-panel`）或包含 `.env`，会直接拒绝启动。
   - docker 模式（Caddy）和 python3 模式都会隐藏点文件、关闭目录列表，`.env` 无法通过 8080 下载。
   - 不要把 `.env` 复制进离线包/分发目录；装完节点后建议 `sudo bash flyx-install.sh share off` 关闭共享，或用防火墙限制来源 IP。
6. 卸载默认保留数据；要彻底删除请加 `--purge --yes`。

---

## 五、目录结构

```
flyx-oneclick/
├── flyx-install.sh      一键安装入口（全中文，模块化）
├── VERSION              版本号 3.12.1
├── SHA256SUMS.txt       所有文件的 SHA256 校验值
├── README.md            本说明
├── scripts/             各模块脚本（install-panel / install-agent / install-docker /
│                        prepare-kernels / serve / share_http.py / uninstall-* / verify）
├── configs/             面板 docker-compose 配置（IPv4 / IPv6）
├── images/              面板/Agent/数据库/Caddy 镜像（tar）
├── agent-binaries/      Agent 原生二进制（amd64 / arm64）
├── kernels/             离线内核原始归档（amd64 / arm64）
├── docker/              Docker 27.5.1 静态二进制 + compose 插件（amd64 / arm64）
├── tools/               flyx-unzip（无 unzip/python3 时解压 zip 用）
└── source/              面板源码归档
```
