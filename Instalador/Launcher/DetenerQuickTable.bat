@echo off
echo Deteniendo QuickTable...
taskkill /F /IM QuickTableProyect.exe >nul 2>&1
if %ERRORLEVEL% EQU 0 (echo Detenido correctamente.) else (echo No estaba en ejecucion.)
timeout /t 2 >nul
