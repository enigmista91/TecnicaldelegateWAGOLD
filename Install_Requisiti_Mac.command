#!/bin/bash
cd "$(dirname "$0")"
AUTO_MODE=0
if [ "$1" = "--auto" ]; then
    AUTO_MODE=1
fi

export PATH="$(pwd)/nodejs/bin:/usr/local/bin:/opt/homebrew/bin:$HOME/.nvm/versions/node/$(ls "$HOME/.nvm/versions/node" 2>/dev/null | tail -n 1)/bin:$PATH"
clear
echo "========================================================"
echo "       WA GOLD - TECHNICAL DELEGATE DASHBOARD"
echo "         Installazione automatica requisiti (Mac)"
echo "========================================================"
echo ""

if ! command -v node >/dev/null 2>&1; then
    echo "[INFO] Node.js non rilevato su questo Mac."
    echo "Scarico automaticamente Node.js portatile nella cartella del programma..."
    echo ""
    LTS=$(curl -fsSL https://nodejs.org/dist/index.tab | awk -F'\t' '$1 ~ /^v/ && $10 != "-" && $10 != "lts" {print $1; exit}')
    if [ -z "$LTS" ]; then
        LTS="v22.12.0"
    fi
    ARCH="x64"
    if [ "$(uname -m)" = "arm64" ]; then
        ARCH="arm64"
    fi
    URL="https://nodejs.org/dist/${LTS}/node-${LTS}-darwin-${ARCH}.tar.gz"
    echo "Download Node.js ${LTS} (${ARCH}) in corso..."
    rm -rf nodejs_tmp nodejs
    mkdir -p nodejs_tmp
    if curl -fsSL "$URL" -o /tmp/wagold_node_portable.tar.gz && tar -xzf /tmp/wagold_node_portable.tar.gz -C nodejs_tmp; then
        INNER=$(find nodejs_tmp -maxdepth 1 -mindepth 1 -type d | head -n 1)
        mv "$INNER" nodejs
        rm -rf nodejs_tmp /tmp/wagold_node_portable.tar.gz
        export PATH="$(pwd)/nodejs/bin:$PATH"
        echo "Node.js portatile pronto!"
    else
        rm -rf nodejs_tmp /tmp/wagold_node_portable.tar.gz
        echo "[ERRORE] Impossibile scaricare Node.js automaticamente."
        echo "Scarica e installa Node.js (versione LTS) da: https://nodejs.org/it"
        open "https://nodejs.org/it" 2>/dev/null || true
        read -p "Premi Invio per uscire..."
        exit 1
    fi
fi

echo "[OK] Node.js pronto ($(node -v))."
echo ""
echo "Installazione delle librerie (Playwright e Dexie) in corso..."
npm install
if [ $? -ne 0 ]; then
    echo ""
    echo "[ERRORE] Installazione fallita! Verifica la connessione a internet e riprova."
    read -p "Premi Invio per uscire..."
    exit 1
fi

echo ""
echo "========================================================"
echo " Tutto installato con successo!"
if [ "$AUTO_MODE" -eq 0 ]; then
    echo " Ora puoi avviare l'applicazione facendo doppio clic su:"
    echo " Avvia_Scraping_FIDAL_Mac.command"
fi
echo "========================================================"
echo ""
if [ "$AUTO_MODE" -eq 0 ]; then
    read -p "Premi Invio per uscire..."
fi
