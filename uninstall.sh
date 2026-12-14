#!/bin/sh
# cl 一鍵移除：移除指令與安裝檔
set -eu

SHARE_DIR="$HOME/.local/share/claude-cl"
DIST_DEST="$SHARE_DIR/cl"
BIN_PATH="$HOME/.local/bin/cl"

main() {
  if [ -L "$BIN_PATH" ] && [ "$(readlink "$BIN_PATH")" = "$DIST_DEST" ]; then
    rm -f "$BIN_PATH"
    echo "✓ 已移除指令：$BIN_PATH"
  elif [ -e "$BIN_PATH" ] || [ -L "$BIN_PATH" ]; then
    echo "! $BIN_PATH 不屬於本工具，已保留"
  fi

  if [ -d "$SHARE_DIR" ]; then
    rm -f "$DIST_DEST"
    rmdir "$SHARE_DIR" 2>/dev/null || echo "! $SHARE_DIR 內還有其他檔案，已保留"
    echo "✓ 已移除安裝檔：$DIST_DEST"
  fi
  echo '✅ 已移除 cl'
}

main "$@"
