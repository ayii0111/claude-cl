# cl 一鍵安裝（Windows PowerShell 5.1 / PowerShell 7）
#   從 repo 內執行（.\install.ps1）：以當前原始碼編譯後安裝（需要 Go）
#   透過 irm <url> | iex 執行：下載 GitHub Release 中的 Windows 執行檔後安裝
# 環境變數 CL_DOWNLOAD_URL：指定執行檔網址，並強制走下載模式
$ErrorActionPreference = 'Stop'

$ReleaseUrl = 'https://github.com/ayii0111/claude-cl/releases/latest/download'
$InstallDir = Join-Path $env:LOCALAPPDATA 'claude-cl'
$ExePath = Join-Path $InstallDir 'cl.exe'

function Get-RepoDir {
  if ($env:CL_DOWNLOAD_URL -or -not $PSScriptRoot) { return $null }
  if ((Test-Path (Join-Path $PSScriptRoot 'go.mod')) -and (Test-Path (Join-Path $PSScriptRoot 'main.go'))) {
    return $PSScriptRoot
  }
  return $null
}

function Build-FromSource($repo, $out) {
  if (-not (Get-Command go -ErrorAction SilentlyContinue)) { throw '從原始碼安裝需要 Go（https://go.dev/dl/）' }
  $version = 'dev'
  if (Get-Command git -ErrorAction SilentlyContinue) {
    $v = git -C $repo describe --tags --match 'v*' --always --dirty 2>$null
    if ($LASTEXITCODE -eq 0 -and $v) { $version = $v }
  }
  Push-Location $repo
  try {
    go build -trimpath -ldflags "-s -w -X main.version=$version" -o $out .
    if ($LASTEXITCODE -ne 0) { throw '編譯失敗' }
  } finally {
    Pop-Location
  }
}

function Get-ReleaseFile($out) {
  $arch = if ($env:PROCESSOR_ARCHITECTURE -eq 'ARM64') { 'arm64' } else { 'amd64' }
  $url = if ($env:CL_DOWNLOAD_URL) { $env:CL_DOWNLOAD_URL } else { "$ReleaseUrl/cl-windows-$arch.exe" }
  [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
  Invoke-WebRequest -Uri $url -OutFile $out -UseBasicParsing
  if (-not (Test-Path $out) -or (Get-Item $out).Length -eq 0) { throw "下載執行檔失敗：$url" }
}

function Add-UserPath {
  $userPath = [Environment]::GetEnvironmentVariable('Path', 'User')
  $parts = @($userPath -split ';' | Where-Object { $_ })
  if ($parts -notcontains $InstallDir) {
    [Environment]::SetEnvironmentVariable('Path', (($parts + $InstallDir) -join ';'), 'User')
    Write-Host "✓ 已加入使用者 PATH：$InstallDir"
  }
}

function Install-Cl {
  New-Item -ItemType Directory -Force -Path $InstallDir | Out-Null
  $tmp = "$ExePath.tmp"
  try {
    $repo = Get-RepoDir
    if ($repo) {
      Write-Host '→ 從原始碼編譯'
      Build-FromSource $repo $tmp
    } else {
      Write-Host '→ 下載執行檔'
      Get-ReleaseFile $tmp
    }
    Move-Item -Force $tmp $ExePath
  } finally {
    Remove-Item -LiteralPath $tmp -ErrorAction SilentlyContinue
  }
  Write-Host "✓ 已安裝：$ExePath"

  Add-UserPath

  if (-not (Get-Command claude -ErrorAction SilentlyContinue)) {
    Write-Host '! 找不到 claude 指令，cl 需要 Claude Code' -ForegroundColor Yellow
  }
  Write-Host '✅ 完成！開新的 PowerShell 視窗後執行 cl 即可使用'
}

# Everything runs from here, so a truncated `irm | iex` download can't half-execute.
Install-Cl
