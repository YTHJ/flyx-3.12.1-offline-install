# HTTP 源版

HTTP 源版把完整离线包目录放到 HTTP 服务器上，面板服务器和节点服务器通过 `curl http://服务器:端口/flyx-install.sh | sudo bash -s -- --url http://服务器:端口` 从该地址离线下载并校验安装。

- 服务器目录：`/opt/flyx-3.12.1-offline/http/`（可用 `--base-dir` 修改根目录）
- 默认分发端口：8080，可使用自带分发服务（python3 / docker），也可使用 nginx / caddy / python3 http.server
- 默认一键行为：下载离线包后启动分发服务，并自动通过 HTTP 地址安装面板

本文件夹在仓库中只包含快捷入口和说明；完整离线包由 Release 资产 `flyx-oneclick-3.12.1.tar.gz` 提供，由根目录一键脚本下载并解压到上面的独立目录。

## 一键下载并运行

```bash
# 下载 + 启动 8080 分发 + 通过 HTTP 地址安装面板
curl -fsSL https://raw.githubusercontent.com/YTHJ/flyx-3.12.1-offline-install/main/flyx-github-install.sh \
  | sudo bash -s -- http

# 只作为 HTTP 源服务器（只下载 + 启动分发，不安装面板）
curl -fsSL https://raw.githubusercontent.com/YTHJ/flyx-3.12.1-offline-install/main/flyx-github-install.sh \
  | sudo bash -s -- http --serve-only

# 指定对外地址 / 端口 / 分发方式
curl -fsSL https://raw.githubusercontent.com/YTHJ/flyx-3.12.1-offline-install/main/flyx-github-install.sh \
  | sudo bash -s -- --http-url http://1.2.3.4:8080 --serve-port 8080 --serve-mode python3 http --serve-only

# 只下载并校验，不运行
curl -fsSL https://raw.githubusercontent.com/YTHJ/flyx-3.12.1-offline-install/main/flyx-github-install.sh \
  | sudo bash -s -- --no-run http
```

克隆仓库后也可以直接执行本目录的快捷入口：

```bash
sudo bash http/run.sh --serve-only
sudo bash http/run.sh --no-run
```

## 手动使用

在 HTTP 源服务器上（离线包已下载后）：

```bash
cd /opt/flyx-3.12.1-offline/http
sudo bash flyx-install.sh serve                  # 默认 docker 模式，端口 8080
sudo bash flyx-install.sh serve --serve-mode python3
sudo bash flyx-install.sh serve --port 8080
sudo bash flyx-install.sh serve-stop
```

在面板服务器上：

```bash
curl -fsSL http://<HTTP源IP>:8080/flyx-install.sh \
  | sudo bash -s -- --url http://<HTTP源IP>:8080
```

在节点服务器上：

```bash
curl -fsSL http://<HTTP源IP>:8080/flyx-install.sh \
  | sudo bash -s -- --url http://<HTTP源IP>:8080 \
  agent -a <面板IP>:6365 -s <服务器密钥>
```

HTTP 模式会按 `SHA256SUMS.txt` 自动校验下载到的每个文件；面板里生成的节点安装命令会指向 `--url` 指定的 HTTP 地址（写入 `.env` 的 `FLYX_DIST_URL`）。

完整说明见仓库根目录的 [安装使用说明书.md](../安装使用说明书.md)。原离线包通用说明见 [original/OFFLINE_PACKAGE_README.md](../original/OFFLINE_PACKAGE_README.md)。
