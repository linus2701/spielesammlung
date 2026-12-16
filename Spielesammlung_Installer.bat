@echo off
title Spielesammlung - Installer & Updater
color 0B
echo ==================================================
echo      SPIELESAMMLUNG - INSTALLER ^& UPDATER
echo ==================================================
echo.
echo Lade die neueste Version herunter... (Kein Login noetig)
echo.

set "APP_DIR=%LOCALAPPDATA%\Spielesammlung"
set "ZIP_URL=https://github.com"
set "ZIP_FILE=%TEMP%\spielesammlung_update.zip"
set "EXTRACT_DIR=%TEMP%\spielesammlung_extract"

if not exist "%APP_DIR%" mkdir "%APP_DIR%"
if exist "%ZIP_FILE%" del /f /q "%ZIP_FILE%"
if exist "%EXTRACT_DIR%" rmdir /s /q "%EXTRACT_DIR%"

powershell -NoProfile -Command "[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12; Invoke-WebRequest -Uri '%ZIP_URL%' -OutFile '%ZIP_FILE%'"
if not exist "%ZIP_FILE%" (
    color 0C
    echo [FEHLER] Download fehlgeschlagen. Bitte Internetverbindung pruefen!
    pause
    exit /b
)

powershell -NoProfile -Command "Expand-Archive -Path '%ZIP_FILE%' -DestinationPath '%EXTRACT_DIR%' -Force"
xcopy "%EXTRACT_DIR%\spielesammlung-main\*" "%APP_DIR%\" /E /Y /I >nul

copy /Y "%~f0" "%APP_DIR%\Updater.bat" >nul

set "BROWSER=%ProgramFiles(x86)%\Microsoft\Edge\Application\msedge.exe"
if not exist "%BROWSER%" set "BROWSER=%ProgramFiles%\Microsoft\Edge\Application\msedge.exe"
if not exist "%BROWSER%" set "BROWSER=%ProgramFiles%\Google\Chrome\Application\chrome.exe"

powershell -NoProfile -Command "$ws = New-Object -ComObject WScript.Shell; $s = $ws.CreateShortcut([Environment]::GetFolderPath('Desktop') + '\Spielesammlung.lnk'); $s.TargetPath = '%BROWSER%'; $s.Arguments = '--app=\"%APP_DIR%\index.html\"'; $s.WorkingDirectory = '%APP_DIR%'; $s.IconLocation = 'shell32.dll,13'; $s.Save()"

del /f /q "%ZIP_FILE%" >nul 2>&1
rmdir /s /q "%EXTRACT_DIR%" >nul 2>&1

echo.
echo [FERTIG] Installation / Update erfolgreich!
echo Tipp: Rechtsklick auf 'Spielesammlung' auf dem Desktop -^> 'An Taskleiste anheften'.
echo.
start "" "%BROWSER%" --app="%APP_DIR%\index.html"
exit
