# 本地 SSH 版

本地 SSH 版把完整离线包直接放到目标服务器本地目录，然后在本机执行 `flyx-install.sh` 安装面板或节点 Agent。

- 服务器目录：`/opt/flyx-3.12.1-offline/local-ssh/`（可用 `--base-dir` 修改根目录）
- 默认行为：执行 `flyx-install.sh` 安装面板（SQLite，端口 6366/6365），并在 8080 端口启动节点安装脚本分发服务

本文件夹在仓库中只包含快捷入口和说明；完整离线包由 Release 资产 `flyx-oneclick-3.12.1.tar.gz` 提供，由根目录一键脚本下载并解压到上面的独立目录。

## 一键下载并运行

```bash
# 只下载 + 自动安装面板
curl -fsSL https://raw.githubusercontent.com/YTHJ/flyx-3.12.1-offline-install/main/flyx-github-install.sh \
  | sudo bash -s -- local-ssh

# 面板 + 本机 Agent（native）
curl -fsSL https://raw.githubusercontent.com/YTHJ/flyx-3.12.1-offline-install/main/flyx-github-install.sh \
  | sudo bash -s -- local-ssh -- --with-agent

# 只装节点 Agent
curl -fsSL https://raw.githubusercontent.com/YTHJ/flyx-3.12.1-offline-install/main/flyx-github-install.sh \
  | sudo bash -s -- local-ssh -- agent -a <面板IP>:6365 -s <服务器密钥>

# 只下载并校验，不运行
curl -fsSL https://raw.githubusercontent.com/YTHJ/flyx-3.12.1-offline-install/main/flyx-github-install.sh \
  | sudo bash -s -- --no-run local-ssh
```

克隆仓库后也可以直接执行本目录的快捷入口：

```bash
sudo bash local-ssh/run.sh               # 安装面板
sudo bash local-ssh/run.sh --no-run      # 只下载离线包
sudo bash local-ssh/run.sh -- --with-agent
```

## 手动运行（离线包已下载后）

```bash
cd /opt/flyx-3.12.1-offline/local-ssh

sudo bash flyx-install.sh                    # 只装面板 + 自动启动 8080 分发服务
sudo bash flyx-install.sh --with-agent       # 面板 + 本机 Agent（native）
sudo bash flyx-install.sh --with-agent --agent-mode docker
sudo bash flyx-install.sh agent -a 面板IP:6365 -s 密钥
sudo bash flyx-install.sh kernels            # 预置离线内核
sudo bash flyx-install.sh serve --serve-mode python3
sudo bash flyx-install.sh verify             # 校验离线包
sudo bash flyx-install.sh help               # 查看全部选项
```

安装完成后访问 `http://<服务器IP>:6366`，默认账号 `admin_user / admin_user`（请立即修改密码）。

完整说明见仓库根目录的 [安装使用说明书.md](../安装使用说明书.md)。
