# HTTP 源版

离线包下载到 `/opt/flyx-3.12.1-offline/http/`，启动 HTTP 分发服务（默认 8080），并通过该 HTTP 地址自动安装面板。其他服务器也可以用它作为 HTTP 源离线安装。

## 一键安装

```bash
# 下载 + 启动 HTTP 分发 + 通过 HTTP 自动安装面板
curl -fsSL https://raw.githubusercontent.com/YTHJ/flyx-3.12.1-offline-install/main/flyx-github-install.sh | sudo bash -s -- http

# 只下载、不安装
curl -fsSL https://raw.githubusercontent.com/YTHJ/flyx-3.12.1-offline-install/main/flyx-github-install.sh | sudo bash -s -- http --download-only

# 只作为 HTTP 源服务器（启动分发，不安装面板）
curl -fsSL https://raw.githubusercontent.com/YTHJ/flyx-3.12.1-offline-install/main/flyx-github-install.sh | sudo bash -s -- http --serve-only
```

克隆仓库后也可以执行本目录快捷入口：

```bash
sudo bash http/run.sh
sudo bash http/run.sh --download-only
sudo bash http/run.sh --serve-only
```

## 手动使用

HTTP 源服务器：

```bash
cd /opt/flyx-3.12.1-offline/http
sudo bash flyx-install.sh serve              # 默认 8080，python3/docker 自动选择
sudo bash flyx-install.sh serve-stop
```

其他服务器（面板 / 节点）：

```bash
curl -fsSL http://<HTTP源IP>:8080/flyx-install.sh | sudo bash -s -- --url http://<HTTP源IP>:8080
curl -fsSL http://<HTTP源IP>:8080/flyx-install.sh | sudo bash -s -- --url http://<HTTP源IP>:8080 agent -a <面板IP>:6365 -s <服务器密钥>
```

完整说明见 [安装使用说明书.md](../安装使用说明书.md)。
