#!/usr/bin/env bash
# ============================================================
# FLYX 3.12.1 离线安装 — GitHub 一键下载并运行脚本
#
# 两个版本分别下载到不同文件夹：
#   local-ssh  本地 SSH 版  -> <base-dir>/local-ssh/  下载后自动运行 flyx-install.sh
#   http       HTTP 源版    -> <base-dir>/http/       下载后启动 HTTP 分发服务，
#                                                     并通过 HTTP 地址自动安装面板
#
# 默认仓库: YTHJ/flyx-3.12.1-offline-install
# 默认目录: /opt/flyx-3.12.1-offline
# ============================================================
set -euo pipefail

DEFAULT_REPO="YTHJ/flyx-3.12.1-offline-install"
DEFAULT_TAG="v3.12.1"
PKG_VERSION="3.12.1"
ASSET_NAME="flyx-oneclick-3.12.1.tar.gz"
ASSET_SHA256="b110f0376221f395c09922bc5d167d5757dd3bca1247a896079a5fa2c65843aa"
DEFAULT_BASE_DIR="/opt/flyx-3.12.1-offline"
DEFAULT_MIRROR="gcode.hostcentral.cc"
GITHUB_BASE="${FLYX_GITHUB_BASE:-https://github.com}"

REPO="$DEFAULT_REPO"
TAG="$DEFAULT_TAG"
MIRROR="${FLYX_GH_MIRROR:-}"
NO_MIRROR="false"
BASE_DIR="$DEFAULT_BASE_DIR"
CACHE_TAR=""
REDOWNLOAD="false"
NO_RUN="false"
HTTP_URL=""
SERVE_PORT="8080"
SERVE_MODE=""
SERVE_ONLY="false"
VERSION_KIND=""
PASS_ARGS=()

usage() {
  cat <<'EOF'
FLYX 3.12.1 离线安装 — GitHub 一键下载并运行脚本

用法:
  curl -fsSL https://raw.githubusercontent.com/YTHJ/flyx-3.12.1-offline-install/main/flyx-github-install.sh \
    | sudo bash -s -- [选项] <local-ssh|http> [-- flyx-install.sh 参数...]

  sudo bash flyx-github-install.sh [选项] <local-ssh|http> [-- flyx-install.sh 参数...]

版本（必选其一，分别下载到不同文件夹）:
  local-ssh          本地 SSH 版：下载到 <目录>/local-ssh/，然后自动运行 flyx-install.sh
  http               HTTP 源版：下载到 <目录>/http/，启动 HTTP 分发服务（默认 8080），
                     再通过该 HTTP 地址自动安装面板

选项:
  --base-dir DIR     安装根目录（默认 /opt/flyx-3.12.1-offline）
                     两个版本分别位于 <DIR>/local-ssh 和 <DIR>/http
  --repo OWNER/REPO  GitHub 仓库（默认 YTHJ/flyx-3.12.1-offline-install）
  --tag TAG          Release 标签（默认 v3.12.1）
  --mirror URL       GitHub 加速地址（也支持环境变量 FLYX_GH_MIRROR，
                     留空时先直连 GitHub，失败后自动尝试 gcode.hostcentral.cc）
  --no-mirror        不使用 GitHub 加速，只直连 GitHub
  --cache-tar FILE   使用本地已下载的离线包（需 SHA256 一致，校验后跳过下载）
  --redownload       已存在时重新下载/解压（旧目录自动改名备份）
  --no-run           只下载并校验，不自动运行
  --http-url URL     HTTP 源版对外地址（默认自动取本机 IP:8080，如 http://1.2.3.4:8080）
  --serve-port PORT  HTTP 源版分发端口（默认 8080）
  --serve-mode MODE  HTTP 源版分发方式: docker | python3（默认有 python3 用 python3）
  --serve-only       HTTP 源版只启动分发服务，不自动安装面板
  --                 之后的参数原样传给 flyx-install.sh
  -h, --help         显示本帮助

常用示例:
  # 本地 SSH 版：只装面板（默认 SQLite，端口 6366/6365，账号 admin_user/admin_user）
  curl -fsSL https://raw.githubusercontent.com/YTHJ/flyx-3.12.1-offline-install/main/flyx-github-install.sh \
    | sudo bash -s -- local-ssh

  # 本地 SSH 版：面板 + 本机 Agent（native）
  curl -fsSL https://raw.githubusercontent.com/YTHJ/flyx-3.12.1-offline-install/main/flyx-github-install.sh \
    | sudo bash -s -- local-ssh -- --with-agent

  # 本地 SSH 版：在节点服务器上安装 Agent
  curl -fsSL https://raw.githubusercontent.com/YTHJ/flyx-3.12.1-offline-install/main/flyx-github-install.sh \
    | sudo bash -s -- local-ssh -- agent -a 1.2.3.4:6365 -s 服务器密钥

  # HTTP 源版：下载到 /opt/flyx-3.12.1-offline/http，启动 8080 分发并通过 HTTP 安装面板
  curl -fsSL https://raw.githubusercontent.com/YTHJ/flyx-3.12.1-offline-install/main/flyx-github-install.sh \
    | sudo bash -s -- http

  # HTTP 源版：只下载和启动分发服务（作为独立 HTTP 源服务器使用）
  curl -fsSL https://raw.githubusercontent.com/YTHJ/flyx-3.12.1-offline-install/main/flyx-github-install.sh \
    | sudo bash -s -- http --serve-only
EOF
}

die()  { echo "❌ $*" >&2; exit 1; }
log()  { echo "==> $*"; }
info() { echo "    $*"; }

# ---------- 参数解析 ----------
while [[ $# -gt 0 ]]; do
  case "$1" in
    local-ssh|local|ssh) VERSION_KIND="local-ssh"; shift ;;
    http|http-source)    VERSION_KIND="http"; shift ;;
    --)
      shift
      PASS_ARGS+=("$@")
      break
      ;;
    --base-dir)     BASE_DIR="${2:?缺少参数}"; shift 2 ;;
    --repo)         REPO="${2:?缺少参数}"; shift 2 ;;
    --tag)          TAG="${2:?缺少参数}"; shift 2 ;;
    --mirror)       MIRROR="${2:?缺少参数}"; shift 2 ;;
    --no-mirror)    NO_MIRROR="true"; shift ;;
    --cache-tar)    CACHE_TAR="${2:?缺少参数}"; shift 2 ;;
    --redownload)   REDOWNLOAD="true"; shift ;;
    --no-run)       NO_RUN="true"; shift ;;
    --http-url)     HTTP_URL="${2:?缺少参数}"; shift 2 ;;
    --serve-port)   SERVE_PORT="${2:?缺少参数}"; shift 2 ;;
    --serve-mode)   SERVE_MODE="${2:?缺少参数}"; shift 2 ;;
    --serve-only)   SERVE_ONLY="true"; shift ;;
    -h|--help|help) usage; exit 0 ;;
    -h*|--*) 
      if [[ -n "$VERSION_KIND" ]]; then
        PASS_ARGS+=("$1"); shift
      else
        echo "未知选项: $1" >&2
        echo "用法: $0 --help" >&2
        exit 1
      fi
      ;;
    *)
      if [[ -n "$VERSION_KIND" ]]; then
        PASS_ARGS+=("$1"); shift
      else
        die "未知参数: $1（请先指定版本 local-ssh 或 http）"
      fi
      ;;
  esac
done

if [[ -z "$VERSION_KIND" ]]; then
  usage >&2
  die "必须指定版本: local-ssh 或 http"
fi

[[ "${EUID:-$(id -u)}" -eq 0 ]] || die "请用 root 运行（curl ... | sudo bash -s -- ...）"
[[ "$REPO" == */* ]] || die "--repo 格式应为 OWNER/REPO"
[[ "$SERVE_PORT" =~ ^[0-9]+$ ]] || die "--serve-port 必须是数字"
[[ -z "$SERVE_MODE" || "$SERVE_MODE" == "docker" || "$SERVE_MODE" == "python3" ]] \
  || die "--serve-mode 只能是 docker 或 python3"

case "$(uname -m)" in
  x86_64|amd64)  ARCH="amd64" ;;
  aarch64|arm64) ARCH="arm64" ;;
  *) die "不支持的架构: $(uname -m)（本离线包支持 amd64 / arm64）" ;;
esac

if [[ "$MIRROR" == "off" || "$MIRROR" == "false" || "$MIRROR" == "0" ]]; then
  MIRROR=""
  NO_MIRROR="true"
fi

# 绝对路径化（脚本可能由 curl | bash 运行，当前目录不可靠）
case "$BASE_DIR" in
  /*) ;;
  *) BASE_DIR="$PWD/$BASE_DIR" ;;
esac
BASE_DIR="${BASE_DIR%/}"
[[ -n "$BASE_DIR" ]] || die "--base-dir 不能为空"
TARGET_DIR="$BASE_DIR/$VERSION_KIND"

RUN_TMP="$(mktemp -d /tmp/flyx-github-install.XXXXXX)"
cleanup() { rm -rf "$RUN_TMP"; }
trap cleanup EXIT

# ---------- 基础函数 ----------
sha_of() {
  if command -v sha256sum >/dev/null 2>&1; then
    sha256sum "$1" | awk '{print $1}'
  elif command -v shasum >/dev/null 2>&1; then
    shasum -a 256 "$1" | awk '{print $1}'
  else
    die "缺少 sha256sum / shasum，无法校验文件"
  fi
}

verify_tar() {
  local f="$1"
  [[ -f "$f" ]] || return 1
  [[ "$(sha_of "$f")" == "$ASSET_SHA256" ]]
}

proxied_url() { # $1=代理地址 $2=原始URL
  local proxy="$1" url="$2"
  if [[ "$proxy" != http://* && "$proxy" != https://* ]]; then
    proxy="https://${proxy}"
  fi
  proxy="${proxy%/}"
  echo "${proxy}/${url}"
}

release_asset_url() {
  echo "${GITHUB_BASE%/}/${REPO}/releases/download/${TAG}/${ASSET_NAME}"
}

download_tar() { # $1=目标路径
  local dest="$1"
  local url candidates=() src
  url="$(release_asset_url)"

  if [[ -n "$MIRROR" ]]; then
    candidates+=("$(proxied_url "$MIRROR" "$url")")
  fi
  candidates+=("$url")
  if [[ -z "$MIRROR" && "$NO_MIRROR" != "true" ]]; then
    candidates+=("$(proxied_url "$DEFAULT_MIRROR" "$url")")
  fi

  mkdir -p "$(dirname "$dest")"
  for src in "${candidates[@]}"; do
    log "下载离线包: $src"
    info "保存到: $dest（约 938 MiB，请耐心等待）"
    rm -f "$dest.part"
    if command -v curl >/dev/null 2>&1; then
      curl -fL --connect-timeout 15 --retry 3 --retry-delay 2 \
        -C - -o "$dest.part" "$src" || true
    elif command -v wget >/dev/null 2>&1; then
      wget -c -T 20 -O "$dest.part" "$src" || true
    else
      die "需要 curl 或 wget 才能下载离线包"
    fi
    if [[ -f "$dest.part" ]] && verify_tar "$dest.part"; then
      mv -f "$dest.part" "$dest"
      log "离线包下载并校验完成: $ASSET_NAME"
      return 0
    fi
    echo "下载失败或 SHA256 不匹配: $src" >&2
    rm -f "$dest.part"
  done

  if [[ -n "$MIRROR" || "$NO_MIRROR" == "true" ]]; then
    die "无法下载离线包，请检查网络或更换 GitHub 加速地址（--mirror URL）"
  fi
  die "无法下载离线包，请检查网络，或使用 --mirror URL / --cache-tar 本地离线包"
}

target_complete() {
  [[ -f "$TARGET_DIR/flyx-install.sh" ]] \
    && [[ -f "$TARGET_DIR/VERSION" ]] \
    && [[ -f "$TARGET_DIR/SHA256SUMS.txt" ]] \
    && [[ -f "$TARGET_DIR/scripts/install-panel.sh" ]] \
    && [[ "$(tr -d ' \r\n' < "$TARGET_DIR/VERSION" 2>/dev/null || true)" == "$PKG_VERSION" ]]
}

verify_extracted() { # $1=解压后的目录
  local dir="$1"
  local logfile="$RUN_TMP/verify.log"
  local rc=0
  if command -v sha256sum >/dev/null 2>&1; then
    (cd "$dir" && sha256sum -c SHA256SUMS.txt) >"$logfile" 2>&1 || rc=$?
  elif command -v shasum >/dev/null 2>&1; then
    (cd "$dir" && shasum -a 256 -c SHA256SUMS.txt) >"$logfile" 2>&1 || rc=$?
  else
    die "缺少 sha256sum / shasum，无法校验离线包"
  fi
  if [[ "$rc" -ne 0 ]]; then
    cat "$logfile" >&2
    return 1
  fi
  return 0
}

extract_tar() { # $1=本地离线包 tar.gz
  local tarfile="$1"
  local tmp
  mkdir -p "$BASE_DIR"
  tmp="$(mktemp -d "$BASE_DIR/.extract.XXXXXX")"

  log "解压离线包到临时目录 ..."
  if ! tar -xzf "$tarfile" -C "$tmp" --strip-components=1; then
    rm -rf "$tmp"
    die "解压失败: $tarfile"
  fi
  [[ -f "$tmp/VERSION" && -f "$tmp/flyx-install.sh" && -f "$tmp/SHA256SUMS.txt" ]] \
    || { rm -rf "$tmp"; die "压缩包结构异常（缺少 VERSION / flyx-install.sh / SHA256SUMS.txt）"; }

  log "校验解压后的离线包（SHA256SUMS.txt）..."
  if ! verify_extracted "$tmp"; then
    rm -rf "$tmp"
    die "离线包内部文件校验失败，已中止"
  fi

  if [[ -e "$TARGET_DIR" ]]; then
    local bak="${TARGET_DIR}.bak-$(date +%Y%m%d-%H%M%S)-$$"
    log "已有目录 $TARGET_DIR，先改名备份: $bak"
    mv "$TARGET_DIR" "$bak"
  fi
  mv "$tmp" "$TARGET_DIR"
  chmod 0755 "$TARGET_DIR" 2>/dev/null || true
  chmod +x "$TARGET_DIR/flyx-install.sh" 2>/dev/null || true
  chmod +x "$TARGET_DIR"/scripts/*.sh 2>/dev/null || true
  chmod +x "$TARGET_DIR"/tools/* 2>/dev/null || true
  chmod +x "$TARGET_DIR"/agent-binaries/* 2>/dev/null || true

  cat > "$TARGET_DIR/FLYX-VERSION-INFO.txt" <<EOF
FLYX $PKG_VERSION 离线安装 — 版本文件夹信息
================================================
版本类型: $VERSION_KIND
目录位置: $TARGET_DIR
离线包:   $ASSET_NAME
SHA256:   $ASSET_SHA256
来源仓库: ${GITHUB_BASE%/}/$REPO (Release $TAG)
安装时间: $(date '+%Y-%m-%d %H:%M:%S %z')
架构:     $ARCH

说明:
  - 本目录是完整离线安装包（解压自 Release 资产），已有文件均未修改。
  - 完整性校验: bash flyx-install.sh verify
  - 本地 SSH 版默认运行: sudo bash flyx-install.sh
  - HTTP 源版分发服务:   sudo bash scripts/serve.sh start --port 8080
EOF
  log "离线包已就绪: $TARGET_DIR（$ARCH）"
}

# ---------- 获取并解压离线包 ----------
if [[ "$REDOWNLOAD" != "true" ]] && target_complete; then
  log "已存在完整离线包，跳过下载/解压: $TARGET_DIR"
else
  if [[ -n "$CACHE_TAR" ]]; then
    [[ -f "$CACHE_TAR" ]] || die "--cache-tar 文件不存在: $CACHE_TAR"
    verify_tar "$CACHE_TAR" || die "本地离线包 SHA256 不匹配: $CACHE_TAR"
    TARBALL="$CACHE_TAR"
    log "使用本地离线包: $TARBALL"
  else
    CACHE_DIR="$BASE_DIR/.cache"
    TARBALL="$CACHE_DIR/$ASSET_NAME"
    if verify_tar "$TARBALL" 2>/dev/null; then
      log "复用已下载的离线包: $TARBALL"
    else
      rm -f "$TARBALL"
      download_tar "$TARBALL"
    fi
  fi
  extract_tar "$TARBALL"
fi

# ---------- 输出公共信息 ----------
print_panel_info() {
  info "面板地址: http://<服务器IP>:6366"
  info "默认账号: admin_user / admin_user（登录后请立即修改密码）"
  info "节点分发地址: $1"
}

detect_primary_ip() {
  local ip=""
  if command -v ip >/dev/null 2>&1; then
    ip="$(ip -4 route get 1.1.1.1 2>/dev/null | awk '{for(i=1;i<=NF;i++) if($i=="src"){print $(i+1); exit}}' || true)"
  fi
  if [[ -z "$ip" ]]; then
    ip="$(hostname -I 2>/dev/null | awk '{print $1}' || true)"
  fi
  echo "${ip:-127.0.0.1}"
}

# ---------- 版本: local-ssh ----------
is_panel_run() {
  local a
  for a in "${PASS_ARGS[@]}"; do
    case "$a" in
      agent|docker|kernels|serve|serve-stop|uninstall-panel|uninstall-agent|verify|help)
        return 1 ;;
    esac
  done
  return 0
}

run_local_ssh() {
  if [[ "$NO_RUN" == "true" ]]; then
    log "已下载并校验完成（未运行）: $TARGET_DIR"
    echo ""
    echo "后续手动运行:"
    echo "  cd $TARGET_DIR"
    if (( ${#PASS_ARGS[@]} > 0 )); then
      echo "  sudo bash flyx-install.sh ${PASS_ARGS[*]}"
    else
      echo "  sudo bash flyx-install.sh              # 只装面板（默认 SQLite，6366/6365）"
      echo "  sudo bash flyx-install.sh --with-agent # 面板 + 本机 Agent"
    fi
    return 0
  fi

  log "本地 SSH 版：自动运行 $TARGET_DIR/flyx-install.sh"
  cd "$TARGET_DIR"
  if (( ${#PASS_ARGS[@]} > 0 )); then
    bash ./flyx-install.sh "${PASS_ARGS[@]}"
  else
    bash ./flyx-install.sh
  fi
  if is_panel_run; then
    echo ""
    print_panel_info "http://<服务器IP>:8080（已自动启动分发服务）"
  fi
}

# ---------- 版本: http ----------
ensure_http_serve() {
  local dir="$1"
  local mode="$SERVE_MODE"

  if curl -fsS --connect-timeout 3 "http://127.0.0.1:$SERVE_PORT/flyx-install.sh" >/dev/null 2>&1; then
    log "检测到本机端口 $SERVE_PORT 已有可用的分发服务，直接复用"
    return 0
  fi

  if [[ -z "$mode" ]]; then
    if command -v python3 >/dev/null 2>&1; then
      mode="python3"
    else
      mode="docker"
    fi
  fi

  if [[ "$mode" == "docker" ]]; then
    if ! command -v docker >/dev/null 2>&1 || ! docker info >/dev/null 2>&1; then
      log "Docker 不可用，先用离线包安装 Docker"
      ( cd "$dir" && bash ./flyx-install.sh docker )
    fi
  fi

  log "启动 HTTP 分发服务（端口 $SERVE_PORT，模式 $mode）"
  ( cd "$dir" && bash ./flyx-install.sh serve --serve-mode "$mode" --port "$SERVE_PORT" )
}

run_http() {
  if [[ "$NO_RUN" == "true" ]]; then
    log "已下载并校验完成（未运行）: $TARGET_DIR"
    echo ""
    echo "后续手动操作:"
    echo "  cd $TARGET_DIR"
    echo "  sudo bash flyx-install.sh serve --port $SERVE_PORT"
    echo "  curl -fsSL http://<服务器IP>:$SERVE_PORT/flyx-install.sh | sudo bash -s -- --url http://<服务器IP>:$SERVE_PORT"
    return 0
  fi

  command -v curl >/dev/null 2>&1 || die "HTTP 源版需要 curl，请先安装 curl"

  ensure_http_serve "$TARGET_DIR"

  local auto_url="false"
  if [[ -z "$HTTP_URL" ]]; then
    auto_url="true"
    local ip host_fmt
    ip="$(detect_primary_ip)"
    host_fmt="$ip"
    case "$host_fmt" in
      *:*) host_fmt="[$host_fmt]" ;;
    esac
    HTTP_URL="http://$host_fmt:$SERVE_PORT"
  fi
  HTTP_URL="${HTTP_URL%/}"
  if [[ "$auto_url" == "true" && ( "$HTTP_URL" == *"://127."* || "$HTTP_URL" == *"://169.254."* ) ]]; then
    echo "⚠️  自动识别的本机地址为 $HTTP_URL，其他服务器可能无法访问；建议用 --http-url 指定可达地址" >&2
  fi

  # 通过本机回环地址下载安装脚本并校验，避免 NAT 环境访问公网 IP 失败
  local local_base="http://127.0.0.1:$SERVE_PORT"
  local remote_script="$RUN_TMP/flyx-install.sh"
  local remote_sums="$RUN_TMP/SHA256SUMS.txt"

  log "HTTP 源地址: $HTTP_URL"
  curl -fsSL --connect-timeout 10 --retry 2 "$local_base/flyx-install.sh" -o "$remote_script" \
    || die "无法从分发服务读取 flyx-install.sh"
  curl -fsSL --connect-timeout 10 --retry 2 "$local_base/SHA256SUMS.txt" -o "$remote_sums" \
    || die "无法从分发服务读取 SHA256SUMS.txt"

  local want got
  want="$(awk -v p="flyx-install.sh" '$2==p {print $1; exit}' "$remote_sums")"
  [[ -n "$want" ]] || die "SHA256SUMS.txt 中没有 flyx-install.sh 的校验值"
  got="$(sha_of "$remote_script")"
  [[ "$got" == "$want" ]] || die "HTTP 分发的 flyx-install.sh 校验失败"

  if [[ "$SERVE_ONLY" == "true" ]]; then
    echo ""
    log "HTTP 分发服务已启动（仅分发，不安装面板）"
    info "文件目录: $TARGET_DIR"
    info "分发地址: $HTTP_URL"
    info "面板服务器安装命令:"
    echo "    curl -fsSL $HTTP_URL/flyx-install.sh | sudo bash -s -- --url $HTTP_URL"
    info "节点服务器安装 Agent 命令（替换 <面板IP>:6365 和 <服务器密钥>）:"
    echo "    curl -fsSL $HTTP_URL/flyx-install.sh | sudo bash -s -- --url $HTTP_URL agent -a <面板IP>:6365 -s <服务器密钥>"
    return 0
  fi

  log "HTTP 源版：通过 HTTP 地址自动安装面板（--url $HTTP_URL）"
  chmod +x "$remote_script" 2>/dev/null || true
  if (( ${#PASS_ARGS[@]} > 0 )); then
    bash "$remote_script" --url "$HTTP_URL" "${PASS_ARGS[@]}"
  else
    bash "$remote_script" --url "$HTTP_URL"
  fi
  if is_panel_run; then
    echo ""
    print_panel_info "$HTTP_URL"
  fi
  info "HTTP 分发服务仍在本机 $SERVE_PORT 端口运行，可用于后续节点安装"
}

echo "FLYX $PKG_VERSION 离线安装 — GitHub 一键脚本（$VERSION_KIND，$ARCH）"
echo ""

case "$VERSION_KIND" in
  local-ssh) run_local_ssh ;;
  http)      run_http ;;
  *) die "未知版本: $VERSION_KIND" ;;
esac
