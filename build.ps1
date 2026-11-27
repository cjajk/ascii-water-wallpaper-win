# 编译 ASCII水面壁纸.exe（.NET Framework csc，不需要装 SDK）
$ErrorActionPreference = 'Stop'
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$csc = 'C:\Windows\Microsoft.NET\Framework\v4.0.30319\csc.exe'
if (-not (Test-Path $csc)) { throw "找不到 csc：$csc（需要 .NET Framework 4.x）" }

Get-Process -Name 'ASCII水面壁纸' -ErrorAction SilentlyContinue | Stop-Process -Force
Start-Sleep -Milliseconds 800

& $csc /nologo /target:winexe /platform:x86 /optimize+ /codepage:65001 `
  /out:"$here\bin\ASCII水面壁纸.exe" `
  /r:"$here\bin\Microsoft.Web.WebView2.Core.dll" `
  /r:"$here\bin\Microsoft.Web.WebView2.WinForms.dll" `
  /r:System.Windows.Forms.dll /r:System.Drawing.dll `
  "$here\src\Wallpaper.cs"

if (Test-Path "$here\bin\ASCII水面壁纸.exe") {
  "编译完成: {0:N0} B" -f (Get-Item "$here\bin\ASCII水面壁纸.exe").Length
} else { throw '编译失败' }
