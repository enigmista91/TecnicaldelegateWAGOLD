# 🏅 WA Gold - Technical Delegate Dashboard

[![Guarda il video promozionale](https://img.youtube.com/vi/o6fySTXA1E0/maxresdefault.jpg)](https://youtu.be/o6fySTXA1E0)

👉 **[Clicca qui per guardare il video dimostrativo su YouTube!](https://youtu.be/o6fySTXA1E0)** &nbsp;|&nbsp; ☕ **[Offrimi un caffè (PayPal)](https://paypal.me/MMircoli)**

Un'applicazione locale stand-alone progettata per supportare i Delegati Tecnici di atletica leggera (livello World Athletics Gold) nella gestione delle competizioni, nell'applicazione del Regolamento Tecnico (TR 20 e TR 25) e nella creazione ottimizzata delle Start List.

## 🚀 Funzionalità Principali

1. **Estrazione Dati (Scraping)** 
   Estrazione automatica degli iscritti da qualsiasi pagina indice di un meeting FIDAL. Nessun inserimento manuale richiesto!
2. **Supporto Decisionale Offline**
   La dashboard HTML generata è completamente nativa, stand-alone e *client-side*, permettendo al TD di prendere decisioni anche sul campo senza connessione a internet.
3. **Seeding Automatico Corse ed Esplosione Orari per Serie (Regola TR 20)**
   - Composizione del numero esatto di batterie (Heats) basato sulle corsie a disposizione.
   - Distribuzione degli atleti a "Zig-Zag" in base al Season Best (SB).
   - Assegnazione automatica delle **corsie preferenziali** (es. 3, 4, 5, 6 su piste a 6 corsie).
   - **Gestione corsie inagibili**: possibilità di specificare un sottoinsieme di corsie attive (es. `2,3,4,5,6` se la 1 è rotta) e ricalcolo automatico dell'algoritmo di assegnazione per privilegiare il centro.
   - **Esplosione Orari Call Room per Singola Serie (Novità)**: calcolo automatico (e personalizzabile) dell'intervallo in minuti tra una serie e l'altra, con esplosione degli orari di Apertura CR1, Uscita CR2, Ingresso Pista e Partenza per ogni singola serie sia nel Foglio Gara sia nel Tabellone Call Room Live.
4. **Seeding Automatico, Divisione in Gruppi e Progressioni Concorsi (Regola TR 25 & TR 26.1)**
   - Algoritmo per **Random Draw** (sorteggio casuale consigliato per le qualificazioni).
   - Algoritmo a **Ordine Inverso** (i migliori SB saltano/lanciano per ultimi, ideale per le Finali).
   - **Suddivisione in più Gruppi per Fasce di Accredito (Novità)**: per i concorsi numerosi è possibile dividere la gara in 2, 3 o 4 Gruppi (Gruppo A con i migliori accrediti, Gruppo B con i successivi, ecc.), generando automaticamente fogli gara e fogli controllo attrezzi separati in stampa per ciascun gruppo.
   - **Validazione Progressioni (TR 26.1)** per Alto e Asta in tempo reale (incrementi di min 2cm/5cm senza mai aumentare).
   - **Decisione Battute Salto Triplo (TR 30 - Novità)**: possibilità di impostare fino a 2 battute per le gare di Salto Triplo sia direttamente dalla Panoramica Meeting sia nella pagina della gara, con stampa automatica su Riepilogo, Foglio Gara e Dispositivo Tecnico.
5. **Panoramica Avanzata e Timetable (Stima Durate)**
   - Stima automatica del **Timetable** per ogni gara in base agli iscritti, alle batterie necessarie e alla specialità.
   - **Inserimento Rapido Orari**: possibilità di inserire gli orari di gara direttamente dalla tabella riassuntiva nella Home Page (i dati si sincronizzeranno istantaneamente con la Call Room).
   - Link rapidi cliccabili per accedere immediatamente alla configurazione di ogni gara.
6. **Intervento Manuale e Persistenza**
    - Possibilità di spostare manualmente un atleta da una batteria all'altra tramite un pratico menu a tendina.
    - Tutte le serie generate e modificate vengono **salvate in cache (LocalStorage)** per non perdere i dati.
7. **Materiale per Giudici e Segreteria (Stampe Avanzate)**
    - **Riepilogo Programma Gare (Novità)**: Stampa l'intera tabella della Home Page con orari, iscritti e stime durata da consegnare a Speaker e Starter.
    - **Fogli Controllo Attrezzi per Direttore Tecnico (Novità)**: Per tutti i concorsi (lanci e salti), un pulsante dedicato genera un modulo precompilato (ordinato alfabeticamente) in cui il DT può spuntare e annotare velocemente Marca, Colore e Peso degli attrezzi portati dagli atleti.
    - Fogli Gara formattati per i salti in estensione e lanci (3+3 prove).
    - Fogli Gara dinamici per Alto/Asta con griglia basata sulle progressioni inserite.
    - **Fogli Contagiri Cartacei** (800m-10000m) con due stili disponibili (Normale FIDAL e World Athletics pre-compilato).
    - Integrazione diretta (pulsante) con la **Web App Contagiri Elettronico**.
    - **Stampe Pulite e Ottimizzate**: menù e bottoni superflui (es. Sincronizza WISE, barra laterale) scompaiono automaticamente su carta, fornendo tabelle nitide e pronte per essere consegnate ai colleghi.
8. **Controllo Scarpe (Regola TR 5)**
    - Strumento rapido integrato per consultare il database ufficiale *WA Shoe CertCheck*.
    - Riepilogo sempre aggiornato degli spessori massimi ammessi in pista e pedana (incluse le regolamentazioni armonizzate).
9. **Ricerca Atleti e Squalifiche Doping (AIU)**
    - Collegamenti rapidi ai database ufficiali FIDAL e World Athletics (Rankings) per consultare i profili e le schede degli atleti.
    - Modulo rosso "Sanzioni Disciplinari" che si collega direttamente alla *Global List of Ineligible Persons* gestita dall'Athletics Integrity Unit (AIU).

## 💡 Nuove Funzionalità (Architettura 2.0 SPA)

- **Database Locale Offline (IndexedDB)**: Mantieni in memoria lo storico di tutti i meeting scaricati senza dipendere da internet, passando da uno all'altro istantaneamente.
- **Call Room Live Avanzata**: 
  - Calcoli differenziati e simultanei in base alla specialità (es. le corse chiamano a -30', i lanci a -45', l'asta a -60').
  - Cruscotto intelligente con semafori colorati che indica lo stato live di ogni gara.
- **Sincronizzazione SIGMA/WISE**: Cliccando il pulsante apposito, la Dashboard interroga in background la piattaforma federale: se una gara ha già i risultati pubblicati, verrà segnata come completata e depennata dalla Call Room in tempo reale.
- **Dispositivo Tecnico della Manifestazione (PDF) & Appunti Privati TD**: Gestione separata tra il **Dispositivo Tecnico pubblico** (con campo norme dedicato, sincronizzazione automatica di Orari Call Room, Progressioni Alto/Asta e Battute Triplo, firma con Nome del Delegato Tecnico in calce ed esportazione diretta in **PDF**) e gli **Appunti Privati del TD** (organigramma giurie, piano radio e contatti medico/organizzatore, esclusi dal PDF pubblico).

## 📥 Come Scaricare e Utilizzare il Tool

Il programma non richiede installazioni complesse o configurazioni da terminale. Puoi scaricare l'ultima versione "Pronta all'Uso" direttamente dalla sezione **Releases**.

### 1. Scaricare la Release
1. Vai nella pagina [Releases](../../releases/latest) del repository su GitHub.
2. Sotto la voce **Assets**, scarica il pacchetto `.zip` corretto in base al tuo computer:
   - `WA-Gold-TD-Dashboard-Windows.zip` se hai un PC Windows.
   - `WA-Gold-TD-Dashboard-Mac.zip` se hai un Mac.
3. Estrai (unzip) la cartella sul tuo Desktop o dove preferisci.

### 2. Primo Avvio (Installazione Automatica — Zero Configurazione!)
Non è più necessario installare manualmente Node.js: al primo avvio il programma **scarica e configura tutto da solo** in modalità portatile dentro la cartella (senza bisogno di permessi di amministratore né riavvii).
1. Apri la cartella estratta e fai **doppio clic** su:
   - Su **Windows**: `Install_Requisiti.bat` *(oppure direttamente `Avvia Scraping FIDAL.bat`, che eseguirà il setup al primo avvio)*
   - Su **Mac**: `Install_Requisiti_Mac.command` *(su Mac potrebbe essere necessario cliccare col tasto destro e scegliere "Apri" la prima volta per confermare l'apertura).*
2. Attendi qualche secondo: verranno scaricati automaticamente **Node.js portatile** (se non già presente sul PC) e le librerie necessarie.

### 3. Utilizzo Quotidiano (Scaricare un meeting e Auto-Aggiornamento)
Per ogni nuovo meeting che vuoi gestire:
1. Fai **doppio clic** sul lanciatore:
   - Su **Windows**: `Avvia Scraping FIDAL.bat`
   - Su **Mac**: `Avvia_Scraping_FIDAL_Mac.command`
2. **Aggiornamento Automatico**: ad ogni avvio il programma verifica in 1 secondo se è uscita una nuova versione su GitHub e si **aggiorna automaticamente** da solo (senza toccare i tuoi dati salvati e saltando il controllo se sei offline sul campo).
3. Si aprirà una finestrella di sistema che ti chiederà di incollare l'**URL del meeting**.
   *(Puoi incollare sia il link generale della gara dal calendario FIDAL, es. `https://www.fidal.it/calendario/GARA/REG44935`, sia quello specifico degli iscritti `IndexPerGara.html`).*
4. Premi **OK**. L'applicazione scaricherà in automatico e in modo invisibile i dati aggiornati degli iscritti.
5. Pochi istanti dopo, si aprirà il tuo browser web direttamente sulla **TD Dashboard** popolata coi dati!


## 🗺️ Roadmap & Sviluppi Futuri
- [ ] **Pubblicazione e Streaming Andamento Orari su Pagina Web Esterna**: Possibilità di trasmettere in tempo reale dalla Dashboard del TD a una pagina web pubblica l'andamento aggiornato degli orari delle gare/serie e lo stato live della Call Room (architettura di trasmissione dati da definire).

## 💻 Requisiti Tecnici
- Sistema Operativo: Windows o macOS
- Node.js installato
- Connessione a internet (solo nella fase di caricamento dei dati iniziale)

## 🤝 Contribuire (Per Sviluppatori)
Le Pull Request (PR) sono ben accette! 
Se desideri contribuire al codice sorgente: fai un clone della repository (non scaricare lo zip delle Release).
Per mantenere l'ordine e la qualità del progetto, ti chiediamo di seguire queste due semplici regole:
1. Ogni Pull Request deve essere sempre corredata da una **Issue** aperta in precedenza.
2. I merge delle PR verranno approvati ed effettuati **esclusivamente dal proprietario (owner)** del repository.

Ogni push su branch master con il tag di versione aggiornato (es. `v1.0.1`) rigenera in automatico tramite Github Actions le Release pubbliche.

## ☕ Supporta il Progetto

Questo strumento è completamente gratuito e sviluppato nel tempo libero per aiutare i Delegati Tecnici e i giudici sul campo.  
Se la dashboard ti fa risparmiare tempo durante i meeting, puoi offrirmi un caffè qui:

[![Offrimi un caffè su PayPal](https://img.shields.io/badge/PayPal-Offrimi%20un%20caff%C3%A8%20%E2%98%95-00457C?style=for-the-badge&logo=paypal&logoColor=white)](https://paypal.me/MMircoli)

👉 **[paypal.me/MMircoli](https://paypal.me/MMircoli)**

## ⚖️ Licenza e Disclaimer
Questo progetto è distribuito con licenza **[Creative Commons Attribution-NonCommercial-ShareAlike 4.0 International (CC BY-NC-SA 4.0)](https://creativecommons.org/licenses/by-nc-sa/4.0/)**.

Puoi condividere e modificare il materiale, a patto di citare l'autore, non utilizzarlo per scopi commerciali e distribuire le modifiche con la stessa licenza.

*Questo software è un progetto non ufficiale, sviluppato esclusivamente come strumento di ausilio tecnico-decisionale. I dati prelevati pubblicamente dalla FIDAL restano proprietà intellettuale della Federazione (L. 633/1941) e non devono essere usati per scopi commerciali di terze parti o ripubblicazione non autorizzata.*
