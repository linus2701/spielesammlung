$Host.UI.RawUI.WindowTitle = "Spielesammlung - Installer"
Clear-Host
Write-Host "==================================================" -ForegroundColor Cyan
Write-Host "         SPIELESAMMLUNG - INSTALLER" -ForegroundColor Cyan
Write-Host "=================================================="
Write-Host ""

$appDir = Join-Path $env:LOCALAPPDATA "Spielesammlung"
$sourceDir = Split-Path -Parent $PSCommandPath

if (-not (Test-Path (Join-Path $sourceDir "index.html"))) {
    Write-Host "[FEHLER] index.html fehlt im entpackten Ordner." -ForegroundColor Red
    Read-Host "Druecke Enter zum Beenden"
    exit 1
}

New-Item -ItemType Directory -Path $appDir -Force | Out-Null

Write-Host "Installiere/aktualisiere die Spielesammlung..." -ForegroundColor Yellow
$itemsToCopy = @(
    "index.html",
    "config.js",
    "assets",
    "spiele",
    "Spielesammlung.bat"
)

foreach ($item in $itemsToCopy) {
    $source = Join-Path $sourceDir $item
    $destination = Join-Path $appDir $item
    if (Test-Path $source) {
        if (Test-Path $destination) {
            if ((Get-Item $source) -is [System.IO.DirectoryInfo]) {
                Copy-Item -Path "$source\*" -Destination $destination -Recurse -Force
            } else {
                Copy-Item -Path $source -Destination $destination -Force
            }
        } elseif ((Get-Item $source) -is [System.IO.DirectoryInfo]) {
            Copy-Item -Path $source -Destination $appDir -Recurse -Force
        } else {
            Copy-Item -Path $source -Destination $appDir -Force
        }
    }
}

Remove-Item (Join-Path $appDir "Updater.bat") -Force -ErrorAction SilentlyContinue
Remove-Item (Join-Path $appDir "Updater.ps1") -Force -ErrorAction SilentlyContinue

$browser = @(
    "$env:ProgramFiles\Google\Chrome\Application\chrome.exe",
    "${env:ProgramFiles(x86)}\Google\Chrome\Application\chrome.exe",
    "$env:ProgramFiles\Microsoft\Edge\Application\msedge.exe",
    "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe"
) | Where-Object { Test-Path $_ } | Select-Object -First 1

if (-not $browser) {
    Write-Host "[FERTIG] Installation abgeschlossen. Chrome oder Edge wurde nicht gefunden." -ForegroundColor Green
    Read-Host "Druecke Enter zum Beenden"
    exit 0
}

Write-Host "Erstelle Desktop-Verknuepfung..." -ForegroundColor Yellow
try {
    Add-Type -AssemblyName System.Drawing
    $bmp = New-Object System.Drawing.Bitmap(64, 64)
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.Clear([System.Drawing.Color]::FromArgb(15, 23, 42))
    $brush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(0, 210, 255))
    $g.FillEllipse($brush, 10, 22, 18, 22)
    $g.FillEllipse($brush, 36, 22, 18, 22)
    $g.FillRectangle($brush, 19, 22, 26, 14)
    $icoPath = Join-Path $appDir "app_icon.ico"
    $hIcon = $bmp.GetHicon()
    $icon = [System.Drawing.Icon]::FromHandle($hIcon)
    $fs = New-Object System.IO.FileStream($icoPath, [System.IO.FileMode]::Create)
    $icon.Save($fs)
    $fs.Close()
    $g.Dispose()
    $bmp.Dispose()

    $shortcutPath = Join-Path ([Environment]::GetFolderPath('Desktop')) "Spielesammlung.lnk"
    $ws = New-Object -ComObject WScript.Shell
    $shortcut = $ws.CreateShortcut($shortcutPath)
    $shortcut.TargetPath = $browser
    $shortcut.Arguments = "--user-data-dir=`"$appDir\Profile`" --new-window --app=`"$appDir\index.html`""
    $shortcut.WorkingDirectory = $appDir
    $shortcut.IconLocation = $icoPath
    $shortcut.Save()
} catch {
    Write-Host "[Hinweis] Desktop-Verknuepfung konnte nicht erstellt werden." -ForegroundColor Yellow
}

Write-Host ""
Write-Host "[FERTIG] Installation erfolgreich! Starte Spielesammlung..." -ForegroundColor Green
Start-Sleep -Seconds 1
Start-Process -FilePath $browser -ArgumentList "--user-data-dir=`"$appDir\Profile`" --new-window --app=`"$appDir\index.html`""
