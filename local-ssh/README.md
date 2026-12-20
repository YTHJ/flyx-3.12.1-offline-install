# 本地 SSH 版

离线包下载到本机 `/opt/flyx-3.12.1-offline/local-ssh/`，然后直接在本机安装（默认安装面板，SQLite，端口 6366/6365，并启动 8080 节点分发服务）。

## 一键安装

```bash
# 下载 + 自动安装面板
curl -fsSL https://raw.githubusercontent.com/YTHJ/flyx-3.12.1-offline-install/main/flyx-github-install.sh | sudo bash -s -- ssh

# 只下载、不安装
curl -fsSL https://raw.githubusercontent.com/YTHJ/flyx-3.12.1-offline-install/main/flyx-github-install.sh | sudo bash -s -- ssh --download-only

# 面板 + 本机 Agent（native）
curl -fsSL https://raw.githubusercontent.com/YTHJ/flyx-3.12.1-offline-install/main/flyx-github-install.sh | sudo bash -s -- ssh -- --with-agent
```

克隆仓库后也可以执行本目录快捷入口：

```bash
sudo bash local-ssh/run.sh
sudo bash local-ssh/run.sh --download-only
sudo bash local-ssh/run.sh -- --with-agent
```

## 离线包已下载后手动执行

```bash
cd /opt/flyx-3.12.1-offline/local-ssh

sudo bash flyx-install.sh                    # 安装面板 + 启动 8080 分发服务
sudo bash flyx-install.sh --with-agent       # 面板 + 本机 Agent
sudo bash flyx-install.sh agent -a 面板IP:6365 -s 服务器密钥
sudo bash flyx-install.sh verify             # 校验离线包
sudo bash flyx-install.sh help               # 查看全部选项
```

安装完成后访问 `http://<服务器IP>:6366`，默认账号 `admin_user / admin_user`（请立即修改密码）。

完整说明见 [安装使用说明书.md](../安装使用说明书.md)。
