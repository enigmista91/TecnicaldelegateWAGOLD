@echo off
chcp 65001 >nul
set "AUTO_MODE=0"
if /i "%~1"=="--auto" set "AUTO_MODE=1"

title Installazione Requisiti - WA Gold TD Dashboard
color 0A
cd /d "%~dp0"

echo ========================================================
echo        WA GOLD - TECHNICAL DELEGATE DASHBOARD
echo             Installazione automatica requisiti
echo ========================================================
echo.

call :FIND_NODE
if not errorlevel 1 goto NODE_OK

echo [INFO] Node.js non rilevato su questo PC.
echo Scarico automaticamente Node.js portatile nella cartella del programma
echo (non servono permessi di amministratore ne' riavvii)...
echo.

powershell -NoProfile -ExecutionPolicy Bypass -Command "$ErrorActionPreference='Stop'; $ProgressPreference='SilentlyContinue'; [Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12; $lts='v22.12.0'; try { $lines=(Invoke-WebRequest -UseBasicParsing 'https://nodejs.org/dist/index.tab').Content -split [char]10; foreach($l in $lines){ $c=$l -split [char]9; if($c.Count -ge 10 -and $c[0] -like 'v*' -and $c[9].Trim() -ne '-' -and $c[9].Trim() -ne 'lts'){ $lts=$c[0].Trim(); break } } } catch {}; $arch=if($env:PROCESSOR_ARCHITECTURE -eq 'ARM64'){'arm64'}elseif([Environment]::Is64BitOperatingSystem){'x64'}else{'x86'}; $url='https://nodejs.org/dist/'+$lts+'/node-'+$lts+'-win-'+$arch+'.zip'; $zip=Join-Path $env:TEMP 'wagold_node_portable.zip'; $tmp=Join-Path (Get-Location) 'nodejs_tmp'; $dest=Join-Path (Get-Location) 'nodejs'; Write-Host ('Download Node.js '+$lts+' ('+$arch+') in corso...'); Invoke-WebRequest -UseBasicParsing -Uri $url -OutFile $zip; Write-Host 'Estrazione di Node.js in corso...'; if(Test-Path $tmp){ Remove-Item -Recurse -Force $tmp }; if(Test-Path $dest){ Remove-Item -Recurse -Force $dest }; Add-Type -AssemblyName System.IO.Compression.FileSystem; [System.IO.Compression.ZipFile]::ExtractToDirectory($zip, $tmp); $inner=Get-ChildItem -Directory $tmp | Select-Object -First 1; Move-Item -Path $inner.FullName -Destination $dest; Remove-Item -Force $zip; Remove-Item -Recurse -Force $tmp; Write-Host 'Node.js portatile pronto!'"

call :FIND_NODE
if not errorlevel 1 goto NODE_OK

echo.
echo [INFO] Download portatile non riuscito. Provo con Windows (winget)...
where winget >nul 2>&1
if errorlevel 1 goto MANUAL_NODE

winget install --id OpenJS.NodeJS.LTS -e --accept-source-agreements --accept-package-agreements
echo.

call :FIND_NODE
if not errorlevel 1 goto NODE_OK

:MANUAL_NODE
color 0C
echo.
echo ========================================================
echo  ERRORE: Impossibile installare Node.js automaticamente!
echo ========================================================
echo Verifica la connessione a internet oppure:
echo 1. Scarica e installa Node.js (versione LTS) da:
echo    https://nodejs.org/it
echo 2. Al termine, riavvia "Install_Requisiti.bat".
echo.
choice /C SN /N /M "Vuoi aprire la pagina di download di Node.js nel browser? [S/N]: "
if errorlevel 2 goto END_FAIL
start "" "https://nodejs.org/it"

:END_FAIL
echo.
pause
exit /b 1

:NODE_OK
for /f "delims=" %%V in ('node -v') do set "NODE_VER=%%V"
echo [OK] Node.js pronto (%NODE_VER%).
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
echo  Tutto installato con successo!
if "%AUTO_MODE%"=="0" (
    echo  Ora puoi avviare l'applicazione facendo doppio clic su:
    echo  "Avvia Scraping FIDAL.bat"
)
echo ========================================================
echo.
if "%AUTO_MODE%"=="0" pause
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
