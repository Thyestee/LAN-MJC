# Compile build/LAN-MJC-Launcher.exe avec le compilateur C# fourni avec Windows (.NET Framework 4.8).
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$csc = Join-Path $env:WINDIR 'Microsoft.NET\Framework64\v4.0.30319\csc.exe'
$out = Join-Path $root 'build'
New-Item -ItemType Directory -Force -Path $out | Out-Null

& $csc /nologo /target:winexe /optimize+ "/out:$out\LAN-MJC-Launcher.exe" "/win32icon:$PSScriptRoot\icone.ico" "/resource:$PSScriptRoot\blason.png,blason.png" `
    /r:System.Net.Http.dll /r:System.IO.Compression.dll /r:System.IO.Compression.FileSystem.dll `
    /r:System.Web.Extensions.dll /r:System.Windows.Forms.dll /r:System.Drawing.dll `
    "$PSScriptRoot\LanMjcLauncher.cs"
if ($LASTEXITCODE -ne 0) { throw 'La compilation du lanceur a échoué.' }
Write-Host "Compilé : $out\LAN-MJC-Launcher.exe"
