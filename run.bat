@echo off
setlocal
cd /d "%~dp0"

if not exist "node_modules" (
    echo Installing Node.js dependencies...
    call npm install
    if errorlevel 1 (
        echo Failed to install dependencies.
        pause
        exit /b 1
    )
)

echo Starting TharunSpeed at http://localhost:3000 ...
call npm start