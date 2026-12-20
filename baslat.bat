@echo off
rem Backend ve frontend'i ayri pencerelerde baslatir, hazir olunca Edge'de acar.
rem Durdurmak icin acilan iki pencereyi kapatin.
setlocal
title Sinav Planlama Sistemi

if not exist "%~dp0backend\venv\Scripts\python.exe" (
    echo HATA: backend\venv bulunamadi. Once README.md icindeki kurulumu yapin.
    pause
    exit /b 1
)
if not exist "%~dp0frontend\node_modules" (
    echo HATA: frontend\node_modules bulunamadi. Once frontend klasorunde "npm install" calistirin.
    pause
    exit /b 1
)

rem Zaten calisan sunucu ikinci kez baslatilmaz
curl.exe -s -o nul --max-time 2 http://localhost:8000/docs
if errorlevel 1 start "Backend" /D "%~dp0backend" cmd /k "venv\Scripts\python.exe -m uvicorn app.main:app --reload"

curl.exe -s -o nul --max-time 2 http://localhost:5173
if errorlevel 1 start "Frontend" /D "%~dp0frontend" cmd /k "npm run dev -- --strictPort"

echo Sunucular bekleniyor...
for /l %%i in (1,1,60) do (
    curl.exe -s -o nul --max-time 2 http://localhost:8000/docs && curl.exe -s -o nul --max-time 2 http://localhost:5173 && goto hazir
    ping -n 2 127.0.0.1 >nul
)

echo HATA: Sunucular acilmadi. Backend ve Frontend pencerelerindeki hataya bakin.
pause
exit /b 1

:hazir
start "" msedge http://localhost:5173
