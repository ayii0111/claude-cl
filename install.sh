#!/bin/sh
# cl 一鍵安裝（macOS / Linux；Windows 請用 install.ps1）
#   從 repo 內執行（sh install.sh）：以當前原始碼編譯後安裝（需要 Go）
#   透過 curl | sh 執行：下載 GitHub Release 中對應平台的執行檔後安裝
# 環境變數 CL_DOWNLOAD_URL：指定執行檔網址，並強制走下載模式
set -eu

RELEASE_URL='https://github.com/ayii0111/claude-cl/releases/latest/download'
SHARE_DIR="$HOME/.local/share/claude-cl"
DIST_DEST="$SHARE_DIR/cl"
BIN_DIR="$HOME/.local/bin"
BIN_PATH="$BIN_DIR/cl"

fail() {
  echo "✗ $1" >&2
  exit 1
}

check_bin_path() {
  if [ -e "$BIN_PATH" ] || [ -L "$BIN_PATH" ]; then
    [ "$(readlink "$BIN_PATH" 2>/dev/null || true)" = "$DIST_DEST" ] \
      || fail "$BIN_PATH 已存在且不屬於本工具，為避免覆蓋已中止"
  fi
}

# Prints the repo root when running from a local checkout; prints nothing otherwise.
find_repo_dir() {
  [ -z "${CL_DOWNLOAD_URL:-}" ] || return 0
  [ -f "$0" ] || return 0
  repo_dir=$(cd "$(dirname "$0")" && pwd)
  if [ -f "$repo_dir/go.mod" ] && [ -f "$repo_dir/main.go" ]; then
    echo "$repo_dir"
  fi
}

build_from_source() {
  command -v go >/dev/null 2>&1 || fail '從原始碼安裝需要 Go（https://go.dev/dl/）'
  version=$(git -C "$1" describe --tags --match 'v*' --always --dirty 2>/dev/null || echo dev)
  (cd "$1" && go build -trimpath -ldflags "-s -w -X main.version=$version" -o "$2" .) \
    || fail '編譯失敗'
}

release_asset() {
  case "$(uname -s)" in
    Darwin) os=darwin ;;
    Linux) os=linux ;;
    *) fail "不支援的系統：$(uname -s)；Windows 請改用 install.ps1" ;;
  esac
  case "$(uname -m)" in
    arm64 | aarch64) arch=arm64 ;;
    x86_64 | amd64) arch=amd64 ;;
    *) fail "不支援的 CPU 架構：$(uname -m)" ;;
  esac
  echo "cl-$os-$arch"
}

download_release() {
  command -v curl >/dev/null 2>&1 || fail '下載需要 curl'
  url="${CL_DOWNLOAD_URL:-$RELEASE_URL/$(release_asset)}"
  curl -fsSL "$url" -o "$1" || fail "下載執行檔失敗：$url"
  [ -s "$1" ] || fail '下載到的執行檔是空的'
}

main() {
  check_bin_path
  repo_dir=$(find_repo_dir)

  mkdir -p "$SHARE_DIR" "$BIN_DIR"
  tmp_file="$DIST_DEST.tmp.$$"
  trap 'rm -f "$tmp_file"' EXIT

  if [ -n "$repo_dir" ]; then
    echo '→ 從原始碼編譯'
    build_from_source "$repo_dir" "$tmp_file"
  else
    echo '→ 下載執行檔'
    download_release "$tmp_file"
  fi

  chmod 755 "$tmp_file"
  mv "$tmp_file" "$DIST_DEST"
  ln -sf "$DIST_DEST" "$BIN_PATH"
  echo "✓ 已安裝指令：$BIN_PATH"

  case ":$PATH:" in
    *":$BIN_DIR:"*) ;;
    *) echo "! $BIN_DIR 不在 PATH 中，請自行加入" ;;
  esac
  command -v claude >/dev/null 2>&1 || echo '! 找不到 claude 指令，cl 需要 Claude Code'
  echo '✅ 完成！執行 cl 即可使用'
}

# Everything runs from here, so a truncated `curl | sh` download can't half-execute.
main "$@"
