@echo off
chcp 65001 >nul
title WA Gold TD Dashboard - Aggiornamento Dati
echo Avvio del pannello di controllo...
cd /d "%~dp0"

set "SKIP_UPDATE=0"
if /i "%~1"=="--skip-update" set "SKIP_UPDATE=1"

call :FIND_NODE
if errorlevel 1 goto AUTO_SETUP
if not exist "node_modules\playwright" goto AUTO_SETUP
goto CHECK_UPDATE

:AUTO_SETUP
echo.
echo [PRIMO AVVIO] Configurazione automatica dei requisiti in corso...
echo (Node.js e librerie verranno preparati automaticamente)
echo.
call "Install_Requisiti.bat" --auto
if errorlevel 1 exit /b 1
call :FIND_NODE
if errorlevel 1 (
    color 0C
    echo [ERRORE] Node.js non disponibile dopo la configurazione.
    pause
    exit /b 1
)
color 07

:CHECK_UPDATE
if "%SKIP_UPDATE%"=="1" goto READY
if not exist "auto_update.js" goto READY
node auto_update.js
if "%ERRORLEVEL%"=="42" if exist "Avvia Scraping FIDAL.bat.new" (copy /y "Avvia Scraping FIDAL.bat.new" "Avvia Scraping FIDAL.bat" >nul & del /q "Avvia Scraping FIDAL.bat.new" >nul & call "Avvia Scraping FIDAL.bat" --skip-update & exit /b)

:READY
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
if exist "%~dp0nodejs\node.exe" set "PATH=%~dp0nodejs;%PATH%"
where node >nul 2>&1
if not errorlevel 1 exit /b 0
if exist "%ProgramFiles%\nodejs\node.exe" set "PATH=%ProgramFiles%\nodejs;%PATH%"
if exist "%ProgramFiles(x86)%\nodejs\node.exe" set "PATH=%ProgramFiles(x86)%\nodejs;%PATH%"
if exist "%LOCALAPPDATA%\Programs\nodejs\node.exe" set "PATH=%LOCALAPPDATA%\Programs\nodejs;%PATH%"
if exist "%APPDATA%\nvm\current\node.exe" set "PATH=%APPDATA%\nvm\current;%PATH%"
where node >nul 2>&1
exit /b %ERRORLEVEL%
