@echo off
cd /d "%~dp0"
set "PYTHONUTF8=1"
where py >nul 2>&1
if errorlevel 1 (python codex_iq3.py) else (py -3 codex_iq3.py)
if errorlevel 1 pause
