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

set "BROWSER=%ProgramFiles(x86)%\Microsoft\Edge\Application\msedge.exe"
if not exist "%BROWSER%" set "BROWSER=%ProgramFiles%\Microsoft\Edge\Application\msedge.exe"
if not exist "%BROWSER%" set "BROWSER=%ProgramFiles%\Google\Chrome\Application\chrome.exe"

powershell -NoProfile -Command "$ws = New-Object -ComObject WScript.Shell; $s = $ws.CreateShortcut([Environment]::GetFolderPath('Desktop') + '\Spielesammlung.lnk'); $s.TargetPath = '%BROWSER%'; $s.Arguments = '--app=\"%APP_DIR%\index.html\"'; $s.WorkingDirectory = '%APP_DIR%'; $s.IconLocation = 'shell32.dll,13'; $s.Save()"

del /f /q "%ZIP_FILE%" >nul 2>&1
rmdir /s /q "%EXTRACT_DIR%" >nul 2>&1

echo.
echo [FERTIG] Installation erfolgreich! Starte App...
start "" "%BROWSER%" --app="%APP_DIR%\index.html"
exit
