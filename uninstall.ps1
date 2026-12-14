# cl 一鍵移除（Windows PowerShell 5.1 / PowerShell 7）
$ErrorActionPreference = 'Stop'

$InstallDir = Join-Path $env:LOCALAPPDATA 'claude-cl'

function Uninstall-Cl {
  if (Test-Path $InstallDir) {
    Remove-Item -Recurse -Force $InstallDir
    Write-Host "✓ 已移除安裝檔：$InstallDir"
  }

  $userPath = [Environment]::GetEnvironmentVariable('Path', 'User')
  $parts = @($userPath -split ';' | Where-Object { $_ })
  if ($parts -contains $InstallDir) {
    [Environment]::SetEnvironmentVariable('Path', (($parts | Where-Object { $_ -ne $InstallDir }) -join ';'), 'User')
    Write-Host "✓ 已從使用者 PATH 移除：$InstallDir"
  }
  Write-Host '✅ 已移除 cl'
}

Uninstall-Cl
