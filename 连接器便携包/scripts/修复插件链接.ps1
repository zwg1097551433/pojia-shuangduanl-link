# 修复插件链接.ps1 — 插件装好了但左侧栏不显示时用它
# 原因：安装时漏建了 node_modules\dsh-connector 链接，DSH 找不到插件包就静默跳过。
$ErrorActionPreference = 'Continue'
Write-Host "=== 修复 DSH 插件链接 ===" -ForegroundColor Cyan
Write-Host ""

$DSH_HOME = Join-Path $env:USERPROFILE '.dsh'
$PLUGIN   = Join-Path $DSH_HOME 'connector-plugin'
$PROF     = Join-Path $DSH_HOME 'profiles\desktop'
$PJ       = Join-Path $PROF 'package.json'
$NM       = Join-Path $PROF 'node_modules'
$LINK     = Join-Path $NM 'dsh-connector'

Write-Host "[1/4] 检查插件文件"
if (-not (Test-Path $PLUGIN)) {
  Write-Host ("  [失败] 找不到插件目录: " + $PLUGIN) -ForegroundColor Red
  Write-Host "         说明插件根本没装，请先运行「安装.bat」" -ForegroundColor Yellow
  Read-Host "回车退出"; exit 1
}
if (-not (Test-Path (Join-Path $PLUGIN 'package.json'))) {
  Write-Host "  [失败] 插件目录里没有 package.json，安装不完整" -ForegroundColor Red
  Read-Host "回车退出"; exit 1
}
Write-Host ("  OK: " + $PLUGIN) -ForegroundColor Green

Write-Host "[2/4] 检查 profile"
if (-not (Test-Path $PJ)) {
  Write-Host ("  [失败] 找不到 desktop profile: " + $PJ) -ForegroundColor Red
  Write-Host "         请先启动一次 DeepSeek 再试" -ForegroundColor Yellow
  Read-Host "回车退出"; exit 1
}
Write-Host ("  OK: " + $PJ) -ForegroundColor Green

Write-Host "[3/4] 创建 node_modules 链接"
if (-not (Test-Path $NM)) { New-Item -ItemType Directory -Force -Path $NM | Out-Null }
$need = $true
if (Test-Path $LINK) {
  if (Test-Path (Join-Path $LINK 'package.json')) {
    Write-Host "  链接已存在且有效，跳过" -ForegroundColor DarkGray
    $need = $false
  } else {
    Write-Host "  链接存在但无效，重建" -ForegroundColor Yellow
    try { Remove-Item $LINK -Recurse -Force -ErrorAction SilentlyContinue } catch {}
  }
}
if ($need) {
  try {
    New-Item -ItemType Junction -Path $LINK -Target $PLUGIN -ErrorAction Stop | Out-Null
    Write-Host ("  已创建: node_modules\dsh-connector -> " + $PLUGIN) -ForegroundColor Green
  } catch {
    Write-Host ("  [失败] " + $_.Exception.Message) -ForegroundColor Red
    Write-Host "         尝试改用管理员权限重跑本脚本" -ForegroundColor Yellow
    Read-Host "回车退出"; exit 1
  }
}

Write-Host "[4/4] 校验"
$ok = (Test-Path (Join-Path $LINK 'package.json')) -and (Test-Path (Join-Path $LINK 'client.js'))
if ($ok) {
  Write-Host "  链接有效（package.json + client.js 可读）" -ForegroundColor Green
} else {
  Write-Host "  校验未通过" -ForegroundColor Red
  Read-Host "回车退出"; exit 1
}

Write-Host ""
Write-Host "=== 修复完成 ===" -ForegroundColor Green
Write-Host "现在请完全退出 DeepSeek（托盘右键退出）再重新打开，" -ForegroundColor Yellow
Write-Host "左侧栏应该出现「连接器」。" -ForegroundColor Yellow
Write-Host ""
$r = Read-Host "现在重启 DeepSeek 吗？(Y/N)"
if ($r -match '^[Yy]') {
  $EXE = ''
  foreach ($p in (Get-Process 'DeepSeek Harness' -ErrorAction SilentlyContinue)) { try { if ($p.Path) { $EXE = $p.Path; break } } catch {} }
  if (-not $EXE) {
    foreach ($c in @('F:\deepseek\DeepSeek Harness.exe', (Join-Path $env:LOCALAPPDATA 'Programs\DeepSeek Harness\DeepSeek Harness.exe'))) { if (Test-Path $c) { $EXE = $c; break } }
  }
  if ($EXE) {
    Get-Process 'DeepSeek Harness' -ErrorAction SilentlyContinue | ForEach-Object { try { Stop-Process -Id $_.Id -Force } catch {} }
    Start-Sleep -Seconds 2
    Remove-Item Env:\ELECTRON_RUN_AS_NODE -ErrorAction SilentlyContinue
    Start-Process -FilePath $EXE
    Write-Host "已重启" -ForegroundColor Green
  } else {
    Write-Host "找不到 DeepSeek，请手动重启" -ForegroundColor Yellow
  }
}
Read-Host "回车退出"