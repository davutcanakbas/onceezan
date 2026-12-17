@echo off
setlocal
set "DEST=%LOCALAPPDATA%\OnceEzan"
if not exist "%DEST%" mkdir "%DEST%"
xcopy /E /Y /I "%~dp0*" "%DEST%\" >nul
start "" "%DEST%\OnceEzan.exe"
echo.
echo Kurulum bitti. Once Ezan acildi.
echo Saat yanindaki gizli simgelerden tekrar ulasabilirsin.
echo.
pause
