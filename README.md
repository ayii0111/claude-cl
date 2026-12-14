# claude-cl

`cl`：在指定目錄啟動 Claude Code，結束後呼叫端 shell 仍停在原目錄。macOS / Linux / Windows 共用同一份 Go 程式。

```
cl            於當前目錄啟動 claude
cl -r [目錄]  以 --resume 模式啟動
cl -c [目錄]  以 --continue 模式啟動
```

## 安裝

開發者（需要 Go）：
- macOS / Linux：`sh uninstall.sh && sh install.sh`
- Windows：`.\uninstall.ps1; .\install.ps1`

一般安裝：
- macOS / Linux：`curl -fsSL https://raw.githubusercontent.com/ayii0111/claude-cl/main/install.sh | sh`
- Windows：`irm https://raw.githubusercontent.com/ayii0111/claude-cl/main/install.ps1 | iex`

移除：
- macOS / Linux：`curl -fsSL https://raw.githubusercontent.com/ayii0111/claude-cl/main/uninstall.sh | sh`
- Windows：`irm https://raw.githubusercontent.com/ayii0111/claude-cl/main/uninstall.ps1 | iex`

安裝位置：
- macOS / Linux：`~/.local/share/claude-cl/cl`，連結到 `~/.local/bin/cl`
- Windows：`%LOCALAPPDATA%\claude-cl\cl.exe`，加入使用者 PATH

## 發佈 Release

```sh
for t in darwin/arm64 darwin/amd64 linux/amd64 linux/arm64 windows/amd64 windows/arm64; do
  os=${t%/*}; arch=${t#*/}; ext=; [ $os = windows ] && ext=.exe
  GOOS=$os GOARCH=$arch go build -trimpath -ldflags "-s -w -X main.version=$TAG" -o dist/cl-$os-$arch$ext .
done
gh release create $TAG dist/*
```
