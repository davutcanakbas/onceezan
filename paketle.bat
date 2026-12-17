@echo off
cd /d "%~dp0"
if not exist ".venv\Scripts\python.exe" (
    echo Once .venv kur. README dosyasina bak.
    exit /b 1
)
".venv\Scripts\python.exe" -c "from onceezan.iconutil import save_ico; from pathlib import Path; save_ico(Path('onceezan.ico'))"
".venv\Scripts\pyinstaller.exe" --noconfirm --distpath build\paket --workpath build\pyinstaller OnceEzan.spec
set "ISCC=%LocalAppData%\Programs\Inno Setup 6\ISCC.exe"
if not exist "%ISCC%" set "ISCC=%ProgramFiles(x86)%\Inno Setup 6\ISCC.exe"
if not exist "%ISCC%" set "ISCC=%ProgramFiles%\Inno Setup 6\ISCC.exe"
if not exist "%ISCC%" (
    echo Inno Setup yok. Kurulum dosyasi uretilmedi.
    exit /b 1
)
"%ISCC%" onceezan.iss
echo.
echo Kurulum hazir: dist\onceezan_setup.exe
