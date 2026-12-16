@echo off
title Spielesammlung Installer
color 0B
echo ==================================================
echo      SPIELESAMMLUNG - INSTALLER UND UPDATER
echo ==================================================
echo.

set "APP_DIR=%LOCALAPPDATA%\Spielesammlung"
set "U1=https://github.com"
set "U2=/linus2701/spielesammlung/archive/refs/heads/main.zip"
set "ZIP_URL=%U1%%U2%"
set "ZIP_FILE=%TEMP%\spielesammlung_update.zip"
set "EXTRACT_DIR=%TEMP%\spielesammlung_extract"

if not exist "%APP_DIR%" mkdir "%APP_DIR%"
if exist "%ZIP_FILE%" del /f /q "%ZIP_FILE%"
if exist "%EXTRACT_DIR%" rmdir /s /q "%EXTRACT_DIR%"

echo Lade Dateien von GitHub herunter...
powershell -NoProfile -Command "[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12; Invoke-WebRequest -Uri '%ZIP_URL%' -OutFile '%ZIP_FILE%'"

if not exist "%ZIP_FILE%" (
    color 0C
    echo [FEHLER] Download fehlgeschlagen! Bitte Internetverbindung pruefen.
    pause
    exit /b
)

powershell -NoProfile -Command "Expand-Archive -Path '%ZIP_FILE%' -DestinationPath '%EXTRACT_DIR%' -Force"

for /d %%D in ("%EXTRACT_DIR%\*") do (
    if exist "%%D\index.html" (
        xcopy "%%D\*" "%APP_DIR%\" /E /Y /I >nul
    )
)

if not exist "%APP_DIR%\index.html" (
    color 0C
    echo [FEHLER] Entpacken fehlgeschlagen!
    pause
    exit /b
)

copy /Y "%~f0" "%APP_DIR%\Updater.bat" >nul

set "BROWSER="
if exist "%ProgramFiles%\Google\Chrome\Application\chrome.exe" set "BROWSER=%ProgramFiles%\Google\Chrome\Application\chrome.exe"
if not defined BROWSER if exist "%ProgramFiles(x86)%\Google\Chrome\Application\chrome.exe" set "BROWSER=%ProgramFiles(x86)%\Google\Chrome\Application\chrome.exe"
if not defined BROWSER if exist "%ProgramFiles(x86)%\Microsoft\Edge\Application\msedge.exe" set "BROWSER=%ProgramFiles(x86)%\Microsoft\Edge\Application\msedge.exe"
if not defined BROWSER if exist "%ProgramFiles%\Microsoft\Edge\Application\msedge.exe" set "BROWSER=%ProgramFiles%\Microsoft\Edge\Application\msedge.exe"

if not defined BROWSER (
    color 0C
    echo [FEHLER] Weder Edge noch Chrome gefunden!
    pause
    exit /b
)

powershell -NoProfile -Command "Add-Type -AssemblyName System.Drawing; $bmp = New-Object System.Drawing.Bitmap(64, 64); $g = [System.Drawing.Graphics]::FromImage($bmp); $g.SmoothingMode = 'AntiAlias'; $g.Clear([System.Drawing.Color]::FromArgb(15, 23, 42)); $pen = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(0, 210, 255), 4); $g.DrawRectangle($pen, 3, 3, 58, 58); $brush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(0, 210, 255)); $g.FillEllipse($brush, 12, 22, 18, 22); $g.FillEllipse($brush, 34, 22, 18, 22); $g.FillRectangle($brush, 20, 22, 24, 14); $dark = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(15, 23, 42)); $g.FillRectangle($dark, 19, 26, 3, 9); $g.FillRectangle($dark, 16, 29, 9, 3); $pink = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(244, 63, 94)); $g.FillEllipse($pink, 41, 26, 4, 4); $g.FillEllipse($pink, 45, 30, 4, 4); $ico = '%APP_DIR%\app_icon.ico'; $h = $bmp.GetHicon(); $ic = [System.Drawing.Icon]::FromHandle($h); $fs = New-Object System.IO.FileStream($ico, [System.IO.FileMode]::Create); $ic.Save($fs); $fs.Close();"

powershell -NoProfile -Command "$ws = New-Object -ComObject WScript.Shell; $s = $ws.CreateShortcut([Environment]::GetFolderPath('Desktop') + '\Spielesammlung.lnk'); $s.TargetPath = '%BROWSER%'; $s.Arguments = '--user-data-dir=\"%APP_DIR%\Profile\" --new-window --app=\"%APP_DIR%\index.html\"'; $s.WorkingDirectory = '%APP_DIR%'; $s.IconLocation = '%APP_DIR%\app_icon.ico'; $s.Save()"

del /f /q "%ZIP_FILE%" >nul 2>&1
rmdir /s /q "%EXTRACT_DIR%" >nul 2>&1

echo.
echo [FERTIG] Installation erfolgreich! Starte App...
start "" "%BROWSER%" --user-data-dir="%APP_DIR%\Profile" --new-window --app="%APP_DIR%\index.html"
exit
