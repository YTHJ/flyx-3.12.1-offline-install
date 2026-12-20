#!/usr/bin/env bash
# HTTP 源版快捷入口：调用仓库根目录的 GitHub 一键脚本
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
exec bash "$SCRIPT_DIR/../flyx-github-install.sh" http "$@"
