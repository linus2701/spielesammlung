@echo off
where msedge >nul 2>&1
if %errorlevel%==0 (
    start "" msedge --app="%~dp0index.html" --window-size=1200,800
    exit /b
)
start "" chrome --app="%~dp0index.html" --window-size=1200,800
