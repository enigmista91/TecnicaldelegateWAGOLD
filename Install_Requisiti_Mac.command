#!/bin/bash
cd "$(dirname "$0")"
export PATH="/usr/local/bin:/opt/homebrew/bin:$HOME/.nvm/versions/node/$(ls $HOME/.nvm/versions/node 2>/dev/null | tail -n 1)/bin:$PATH"
clear
echo "========================================================"
echo "       WA GOLD - TECHNICAL DELEGATE DASHBOARD"
echo "            Installazione dei requisiti (Mac)"
echo "========================================================"
echo ""

if ! command -v node >/dev/null 2>&1; then
    echo "[ERRORE] Node.js non e' installato su questo Mac!"
    echo "Scarica e installa Node.js (versione LTS) da: https://nodejs.org/it"
    echo "Poi chiudi questa finestra e riavvia questo file."
    echo ""
    open "https://nodejs.org/it" 2>/dev/null || true
    read -p "Premi Invio per uscire..."
    exit 1
fi

echo "[OK] Node.js rilevato ($(node -v))."
echo ""
echo "Installazione delle librerie (Playwright) in corso..."
npm install
if [ $? -ne 0 ]; then
    echo ""
    echo "[ERRORE] Installazione fallita! Verifica la connessione a internet e riprova."
    read -p "Premi Invio per uscire..."
    exit 1
fi

echo ""
echo "Requisiti installati con successo!"
echo "Ora puoi avviare l'applicazione facendo doppio clic su:"
echo "Avvia_Scraping_FIDAL_Mac.command"
echo ""
read -p "Premi Invio per uscire..."
