@echo off
chcp 65001 >nul
title WA Gold TD Dashboard - Aggiornamento Dati
echo Avvio del pannello di controllo...
cd /d "%~dp0"

call :FIND_NODE
if not errorlevel 1 goto NODE_OK

color 0C
echo.
echo ========================================================
echo  ERRORE: Node.js non e' installato su questo computer!
echo ========================================================
echo Senza Node.js non e' possibile scaricare i dati FIDAL ne'
echo generare la Dashboard HTML.
echo.
echo Avvia prima "Install_Requisiti.bat" per installarlo
echo automaticamente, oppure scaricalo da: https://nodejs.org/it
echo.
choice /C SN /N /M "Vuoi avviare Install_Requisiti.bat adesso? [S/N]: "
if errorlevel 2 (
    echo.
    pause
    exit /b 1
)
call "Install_Requisiti.bat"
call :FIND_NODE
if errorlevel 1 exit /b 1
color 07

:NODE_OK
if not exist "node_modules\playwright" (
    echo.
    echo Librerie mancanti ^(primo avvio^). Installazione automatica in corso...
    call npm install
    if errorlevel 1 (
        color 0C
        echo.
        echo [ERRORE] Impossibile installare le librerie necessarie.
        echo Verifica la connessione a internet o avvia "Install_Requisiti.bat".
        echo.
        pause
        exit /b 1
    )
)

for /f "delims=" %%I in ('cscript //nologo PromptURL.vbs') do set "URL=%%I"

if "%URL%"=="" (
    echo Nessun URL inserito. Uscita in corso...
    timeout /t 2 >nul
    exit /b 0
)

echo.
echo Connessione al portale FIDAL in corso (Playwright)...
node scrape_main.js "%URL%"
if errorlevel 1 (
    color 0C
    echo.
    echo [ERRORE] Download dei dati dal portale FIDAL non riuscito.
    echo Verifica che il link inserito sia corretto e riprova.
    echo.
    pause
    exit /b 1
)

echo.
echo Generazione della nuova Dashboard HTML...
node build_dashboard.js
if errorlevel 1 (
    color 0C
    echo.
    echo [ERRORE] Impossibile generare il file td_dashboard.html.
    echo.
    pause
    exit /b 1
)

if not exist "td_dashboard.html" (
    color 0C
    echo.
    echo [ERRORE] File td_dashboard.html non trovato dopo la generazione.
    echo.
    pause
    exit /b 1
)

echo.
echo Fatto! Avvio interfaccia...
start "" "td_dashboard.html"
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
