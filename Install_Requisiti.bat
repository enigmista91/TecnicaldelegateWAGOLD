@echo off
chcp 65001 >nul
title Installazione Requisiti - WA Gold TD Dashboard
color 0A
cd /d "%~dp0"

echo ========================================================
echo        WA GOLD - TECHNICAL DELEGATE DASHBOARD
echo             Installazione dei requisiti
echo ========================================================
echo.

call :FIND_NODE
if not errorlevel 1 goto NODE_OK

echo [ATTENZIONE] Node.js non e' stato trovato su questo PC.
echo Node.js e' indispensabile per scaricare i dati dal portale FIDAL.
echo.

where winget >nul 2>&1
if errorlevel 1 goto MANUAL_NODE

echo Provo a installare Node.js LTS automaticamente tramite Windows (winget)...
echo (Se Windows chiede conferma di amministratore, clicca su SI)
echo.
winget install --id OpenJS.NodeJS.LTS -e --accept-source-agreements --accept-package-agreements
echo.

call :FIND_NODE
if not errorlevel 1 goto NODE_OK

:MANUAL_NODE
color 0C
echo.
echo ========================================================
echo  ERRORE: Node.js non risulta ancora installato!
echo ========================================================
echo 1. Scarica e installa Node.js (versione LTS) da:
echo    https://nodejs.org/it
echo 2. Al termine dell'installazione di Node.js, chiudi questa
echo    finestra e riavvia "Install_Requisiti.bat".
echo.
choice /C SN /N /M "Vuoi aprire subito la pagina di download di Node.js nel browser? [S/N]: "
if errorlevel 2 goto END_FAIL
start "" "https://nodejs.org/it"

:END_FAIL
echo.
pause
exit /b 1

:NODE_OK
for /f "delims=" %%V in ('node -v') do set "NODE_VER=%%V"
echo [OK] Node.js rilevato (%NODE_VER%).
echo.
echo Installazione delle librerie (Playwright e Dexie) in corso...
echo Attendere qualche secondo...
echo.
call npm install
if errorlevel 1 (
    color 0C
    echo.
    echo [ERRORE] Installazione delle librerie fallita!
    echo Verifica la connessione a internet e riprova.
    echo.
    pause
    exit /b 1
)

echo.
echo ========================================================
echo  Requisiti installati con successo!
echo  Ora puoi avviare l'applicazione facendo doppio clic su:
echo  "Avvia Scraping FIDAL.bat"
echo ========================================================
echo.
pause
exit /b 0

:FIND_NODE
where node >nul 2>&1
if not errorlevel 1 exit /b 0
if exist "%ProgramFiles%\nodejs\node.exe" set "PATH=%ProgramFiles%\nodejs;%PATH%"
if exist "%ProgramFiles(x86)%\nodejs\node.exe" set "PATH=%ProgramFiles(x86)%\nodejs;%PATH%"
if exist "%LOCALAPPDATA%\Programs\nodejs\node.exe" set "PATH=%LOCALAPPDATA%\Programs\nodejs;%PATH%"
if exist "%APPDATA%\nvm\current\node.exe" set "PATH=%APPDATA%\nvm\current;%PATH%"
where node >nul 2>&1
exit /b %ERRORLEVEL%
