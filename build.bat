@echo off
setlocal enabledelayedexpansion
echo === Build (Windows) ===

if not exist index.html ( echo index.html manquant & exit /b 1 )
if not exist style.css  ( echo style.css manquant & exit /b 1 )
if not exist script.js  ( echo script.js manquant & exit /b 1 )

if exist dist rmdir /s /q dist
mkdir dist
copy /y index.html dist\ >nul
copy /y style.css  dist\ >nul
copy /y script.js  dist\ >nul

REM Crée un ZIP via powershell
powershell -Command "Compress-Archive -Path dist\* -DestinationPath site-vitrine.zip -Force"
echo OK: site-vitrine.zip créé
