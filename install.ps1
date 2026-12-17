$Host.UI.RawUI.WindowTitle = "Spielesammlung - Installer & Updater"
Clear-Host
Write-Host "==================================================" -ForegroundColor Cyan
Write-Host "     SPIELESAMMLUNG - INSTALLER UND UPDATER" -ForegroundColor Cyan
Write-Host "==================================================" -ForegroundColor Cyan
Write-Host ""

$appDir = Join-Path $env:LOCALAPPDATA "Spielesammlung"
$u1 = "https://github.com"
$u2 = "/linus2701/spielesammlung/archive/refs/heads/main.zip"
$zipUrl = $u1 + $u2

$zipFile = Join-Path $env:TEMP "spielesammlung_update.zip"
$extractDir = Join-Path $env:TEMP "spielesammlung_extract"

if (-not (Test-Path $appDir)) { New-Item -ItemType Directory -Path $appDir -Force | Out-Null }
if (Test-Path $zipFile) { Remove-Item $zipFile -Force }
if (Test-Path $extractDir) { Remove-Item $extractDir -Recurse -Force }

Write-Host "Lade aktuelle Version von GitHub herunter..." -ForegroundColor Yellow
try {
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
    Invoke-WebRequest -Uri $zipUrl -OutFile $zipFile -UseBasicParsing
} catch {
    Write-Host "[FEHLER] Download fehlgeschlagen! Bitte Internetverbindung pruefen." -ForegroundColor Red
    Read-Host "Druecke Enter zum Beenden"
    exit 1
}

Write-Host "Entpacke Dateien..." -ForegroundColor Yellow
Expand-Archive -Path $zipFile -DestinationPath $extractDir -Force

$sourceFolder = Get-ChildItem -Path $extractDir -Directory | Where-Object { Test-Path (Join-Path $_.FullName "index.html") } | Select-Object -First 1

if ($null -eq $sourceFolder) {
    Write-Host "[FEHLER] index.html im Archiv nicht gefunden!" -ForegroundColor Red
    Read-Host "Druecke Enter zum Beenden"
    exit 1
}

Copy-Item -Path "$($sourceFolder.FullName)\*" -Destination $appDir -Recurse -Force
Copy-Item -Path $PSCommandPath -Destination (Join-Path $appDir "Updater.ps1") -Force
$browserPaths = @(
    "$env:ProgramFiles\Google\Chrome\Application\chrome.exe",
    "${env:ProgramFiles(x86)}\Google\Chrome\Application\chrome.exe",
    "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe",
    "$env:ProgramFiles\Microsoft\Edge\Application\msedge.exe"
)

$browser = $browserPaths | Where-Object { Test-Path $_ } | Select-Object -First 1

if ($null -eq $browser) {
    Write-Host "[FEHLER] Weder Google Chrome noch Microsoft Edge gefunden!" -ForegroundColor Red
    Read-Host "Druecke Enter zum Beenden"
    exit 1
}

Write-Host "Erstelle App-Icon und Desktop-Verknuepfung..." -ForegroundColor Yellow
Add-Type -AssemblyName System.Drawing
$bmp = New-Object System.Drawing.Bitmap(64, 64)
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.SmoothingMode = 'AntiAlias'
$g.Clear([System.Drawing.Color]::FromArgb(15, 23, 42))

$pen = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(0, 210, 255), 4)
$g.DrawRectangle($pen, 3, 3, 58, 58)

$brush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(0, 210, 255))
$g.FillEllipse($brush, 12, 22, 18, 22)
$g.FillEllipse($brush, 34, 22, 18, 22)
$g.FillRectangle($brush, 20, 22, 24, 14)

$dark = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(15, 23, 42))
$g.FillRectangle($dark, 19, 26, 3, 9)
$g.FillRectangle($dark, 16, 29, 9, 3)

$pink = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(244, 63, 94))
$g.FillEllipse($pink, 41, 26, 4, 4)
$g.FillEllipse($pink, 45, 30, 4, 4)

$icoPath = Join-Path $appDir "app_icon.ico"
$hIcon = $bmp.GetHicon()
$icon = [System.Drawing.Icon]::FromHandle($hIcon)
$fs = New-Object System.IO.FileStream($icoPath, [System.IO.FileMode]::Create)
$icon.Save($fs)
$fs.Close()
$g.Dispose()
$bmp.Dispose()

$desktopPath = [Environment]::GetFolderPath('Desktop')
$shortcutPath = Join-Path $desktopPath "Spielesammlung.lnk"
$ws = New-Object -ComObject WScript.Shell
$shortcut = $ws.CreateShortcut($shortcutPath)
$shortcut.TargetPath = $browser
$shortcut.Arguments = "--user-data-dir=`"$appDir\Profile`" --new-window --app=`"$appDir\index.html`""
$shortcut.WorkingDirectory = $appDir
$shortcut.IconLocation = $icoPath
$shortcut.Save()

Remove-Item $zipFile -Force -ErrorAction SilentlyContinue
Remove-Item $extractDir -Recurse -Force -ErrorAction SilentlyContinue

Write-Host ""
Write-Host "[FERTIG] Installation erfolgreich! Starte Spielesammlung..." -ForegroundColor Green
Start-Sleep -Seconds 1
Start-Process -FilePath $browser -ArgumentList "--user-data-dir=`"$appDir\Profile`" --new-window --app=`"$appDir\index.html`""
$browserPaths = @(
    "$env:ProgramFiles\Google\Chrome\Application\chrome.exe",
    "${env:ProgramFiles(x86)}\Google\Chrome\Application\chrome.exe",
    "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe",
    "$env:ProgramFiles\Microsoft\Edge\Application\msedge.exe"
)

$browser = $browserPaths | Where-Object { Test-Path $_ } | Select-Object -First 1

if ($null -eq $browser) {
    Write-Host "[FEHLER] Weder Google Chrome noch Microsoft Edge gefunden!" -ForegroundColor Red
    Read-Host "Druecke Enter zum Beenden"
    exit 1
}

Write-Host "Erstelle App-Icon und Desktop-Verknuepfung..." -ForegroundColor Yellow
Add-Type -AssemblyName System.Drawing
$bmp = New-Object System.Drawing.Bitmap(64, 64)
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.SmoothingMode = 'AntiAlias'
$g.Clear([System.Drawing.Color]::FromArgb(15, 23, 42))

$pen = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(0, 210, 255), 4)
$g.DrawRectangle($pen, 3, 3, 58, 58)

$brush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(0, 210, 255))
$g.FillEllipse($brush, 12, 22, 18, 22)
$g.FillEllipse($brush, 34, 22, 18, 22)
$g.FillRectangle($brush, 20, 22, 24, 14)

$dark = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(15, 23, 42))
$g.FillRectangle($dark, 19, 26, 3, 9)
$g.FillRectangle($dark, 16, 29, 9, 3)

$pink = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(244, 63, 94))
$g.FillEllipse($pink, 41, 26, 4, 4)
$g.FillEllipse($pink, 45, 30, 4, 4)

$icoPath = Join-Path $appDir "app_icon.ico"
$hIcon = $bmp.GetHicon()
$icon = [System.Drawing.Icon]::FromHandle($hIcon)
$fs = New-Object System.IO.FileStream($icoPath, [System.IO.FileMode]::Create)
$icon.Save($fs)
$fs.Close()
$g.Dispose()
$bmp.Dispose()

$desktopPath = [Environment]::GetFolderPath('Desktop')
$shortcutPath = Join-Path $desktopPath "Spielesammlung.lnk"
$ws = New-Object -ComObject WScript.Shell
$shortcut = $ws.CreateShortcut($shortcutPath)
$shortcut.TargetPath = $browser
$shortcut.Arguments = "--user-data-dir=`"$appDir\Profile`" --new-window --app=`"$appDir\index.html`""
$shortcut.WorkingDirectory = $appDir
$shortcut.IconLocation = $icoPath
$shortcut.Save()

Remove-Item $zipFile -Force -ErrorAction SilentlyContinue
Remove-Item $extractDir -Recurse -Force -ErrorAction SilentlyContinue

Write-Host ""
Write-Host "[FERTIG] Installation erfolgreich! Starte Spielesammlung..." -ForegroundColor Green
Start-Sleep -Seconds 1
Start-Process -FilePath $browser -ArgumentList "--user-data-dir=`"$appDir\Profile`" --new-window --app=`"$appDir\index.html`""
$updaterBat = @"
@echo off
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0Updater.ps1"
"@
Set-Content -Path (Join-Path $appDir "Updater.bat") -Value $updaterBat -Encoding ASCII
