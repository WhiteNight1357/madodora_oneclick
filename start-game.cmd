@echo off
setlocal
"%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoProfile -ExecutionPolicy Bypass -File "%~dp0launch-game.ps1"
if errorlevel 1 (
    echo.
    echo 런처 실행 중 오류가 발생했습니다. 위 메시지를 확인하세요.
    pause
)
endlocal
