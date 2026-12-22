#!/bin/bash
cd "$(dirname "$0")"
export PATH="/usr/local/bin:/opt/homebrew/bin:$HOME/.nvm/versions/node/$(ls $HOME/.nvm/versions/node 2>/dev/null | tail -n 1)/bin:$PATH"
clear
echo "========================================================"
echo "       WA GOLD - TECHNICAL DELEGATE DASHBOARD"
echo "              Aggiornamento Dati (Mac)"
echo "========================================================"
echo "Avvio del pannello di controllo..."

if ! command -v node >/dev/null 2>&1; then
    echo ""
    echo "[ERRORE] Node.js non e' installato su questo Mac!"
    echo "Scarica e installa Node.js (versione LTS) da: https://nodejs.org/it"
    echo "Poi esegui Install_Requisiti_Mac.command."
    echo ""
    read -p "Premi Invio per uscire..."
    exit 1
fi

if [ ! -d "node_modules/playwright" ]; then
    echo ""
    echo "Librerie mancanti (primo avvio). Installazione automatica in corso..."
    npm install || { echo "[ERRORE] Installazione fallita."; read -p "Premi Invio per uscire..."; exit 1; }
fi

# Chiedi URL con AppleScript GUI (popup grafico nativo Mac)
URL=$(osascript -e 'Tell application "System Events" to display dialog "Inserisci il link (URL) della pagina iscritti o del calendario FIDAL:" default answer "" with title "WA Gold TD Dashboard" buttons {"Annulla", "Ok"} default button "Ok"' -e 'text returned of result' 2>/dev/null)

if [ -z "$URL" ]; then
    echo "Operazione annullata o nessun URL inserito. Uscita in corso..."
    sleep 2
    exit 0
fi

echo ""
echo "URL ricevuto: $URL"
echo "Connessione al portale FIDAL in corso (Playwright)..."
node scrape_main.js "$URL"
if [ $? -ne 0 ]; then
    echo ""
    echo "[ERRORE] Download dei dati dal portale FIDAL non riuscito."
    read -p "Premi Invio per uscire..."
    exit 1
fi

echo ""
echo "Generazione della nuova Dashboard HTML..."
node build_dashboard.js
if [ $? -ne 0 ] || [ ! -f "td_dashboard.html" ]; then
    echo ""
    echo "[ERRORE] Impossibile generare td_dashboard.html."
    read -p "Premi Invio per uscire..."
    exit 1
fi

echo ""
echo "Fatto! Apertura interfaccia nel browser..."
open td_dashboard.html

echo ""
echo "Puoi chiudere questa finestra."
sleep 3
