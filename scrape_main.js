const { chromium } = require('playwright');
const fs = require('fs');

const args = process.argv.slice(2);
let RAW_URL = 'https://www.fidal.it/risultati/2026/REG44788/Iscrizioni/IndexPerGara.html'; // Fallback
if (args.length > 0 && args[0].trim() !== '') {
    RAW_URL = args[0].trim();
}

async function launchBrowser() {
    const attempts = [
        { label: 'Microsoft Edge', options: { headless: false, channel: 'msedge' } },
        { label: 'Google Chrome', options: { headless: false, channel: 'chrome' } },
        { label: 'Chromium', options: { headless: false } }
    ];
    let lastError = null;
    for (const attempt of attempts) {
        try {
            console.log(`Avvio browser (${attempt.label})...`);
            return await chromium.launch(attempt.options);
        } catch (err) {
            lastError = err;
            console.warn(`Browser ${attempt.label} non disponibile, provo il successivo...`);
        }
    }
    throw lastError;
}

async function resolveCandidates(page, rawUrl) {
    if (rawUrl.toLowerCase().includes('iscrizioni/indexpergara.html')) {
        return [rawUrl];
    }

    const candidates = [];
    const addCandidate = (u) => {
        if (u && !candidates.includes(u)) candidates.push(u);
    };

    const codeMatch = rawUrl.match(/(REG\d+|COD\d+|NAZ\d+|INT\d+)/i);
    const code = codeMatch ? codeMatch[0].toUpperCase() : null;
    const urlYearMatch = rawUrl.match(/\/(20\d{2})\//);
    let detectedYear = urlYearMatch ? urlYearMatch[1] : null;

    // If user pasted a FIDAL calendar page, inspect it to grab the real "Iscritti" link and real event year
    if (rawUrl.toLowerCase().includes('fidal.it/calendario')) {
        console.log('Pagina calendario FIDAL rilevata. Ricerca link Iscritti e anno manifestazione...');
        try {
            await page.goto(rawUrl, { waitUntil: 'domcontentloaded', timeout: 30000 });
            await page.waitForTimeout(1500);

            const pageInfo = await page.evaluate(() => {
                const anchors = Array.from(document.querySelectorAll('a[href]')).map(a => ({
                    href: a.href,
                    text: (a.innerText || '').trim().toLowerCase()
                }));
                const bodyText = document.body ? document.body.innerText : '';
                return { anchors, bodyText };
            });

            // 1. Direct IndexPerGara.html link on the calendar page
            const directIndex = pageInfo.anchors.find(a => a.href.toLowerCase().includes('iscrizioni/indexpergara.html'));
            if (directIndex) {
                addCandidate(directIndex.href);
            }

            // 2. Any /Iscrizioni/ link (e.g. Index.html or folder root)
            const iscrittiLink = pageInfo.anchors.find(a => a.href.toLowerCase().includes('/iscrizioni'));
            if (iscrittiLink) {
                const base = iscrittiLink.href.replace(/[^/]*\.html?$/i, '').replace(/\/?$/, '/');
                addCandidate(base + 'IndexPerGara.html');
            }

            // 3. Any /risultati/YYYY/CODE/ link
            const risultatiLink = pageInfo.anchors.find(a => /\/risultati\/20\d{2}\//i.test(a.href));
            if (risultatiLink) {
                const m = risultatiLink.href.match(/(https?:\/\/[^/]+\/risultati\/20\d{2}\/[^/]+)/i);
                if (m) addCandidate(`${m[1]}/Iscrizioni/IndexPerGara.html`);
            }

            // 4. Extract real event year from DATA SVOLGIMENTO (e.g. 03/01/2027)
            const dateMatch = pageInfo.bodyText.match(/DATA\s+SVOLGIMENTO[\s\S]{0,60}?\b\d{2}\/\d{2}\/(20\d{2})\b/i)
                || pageInfo.bodyText.match(/\b\d{2}\/\d{2}\/(20\d{2})\b/);
            if (dateMatch) {
                detectedYear = dateMatch[1];
                console.log(`Anno manifestazione rilevato dalla pagina calendario: ${detectedYear}`);
            }
        } catch (err) {
            console.warn('Impossibile leggere la pagina calendario, procedo con normalizzazione URL:', err.message);
        }
    }

    if (code) {
        const currentYear = new Date().getFullYear();
        const yearsToTry = [];
        if (detectedYear) yearsToTry.push(Number(detectedYear));
        if (!yearsToTry.includes(currentYear)) yearsToTry.push(currentYear);
        if (!yearsToTry.includes(currentYear + 1)) yearsToTry.push(currentYear + 1);
        if (!yearsToTry.includes(currentYear - 1)) yearsToTry.push(currentYear - 1);

        for (const y of yearsToTry) {
            addCandidate(`https://www.fidal.it/risultati/${y}/${code}/Iscrizioni/IndexPerGara.html`);
        }
    } else {
        addCandidate(rawUrl);
    }

    return candidates;
}

(async () => {
    let browser;
    try {
        browser = await launchBrowser();
        const context = await browser.newContext({
            userAgent: 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/117.0.0.0 Safari/537.36'
        });
        const page = await context.newPage();

        const candidates = await resolveCandidates(page, RAW_URL);
        let INDEX_URL = candidates[0];
        let links = [];

        for (const candidateUrl of candidates) {
            console.log(`Verifica pagina iscritti: ${candidateUrl}`);
            const response = await page.goto(candidateUrl, { waitUntil: 'domcontentloaded', timeout: 30000 }).catch(() => null);
            await page.waitForTimeout(1500);

            if (response && response.status() >= 400) {
                console.warn(`Pagina non trovata (HTTP ${response.status()}): ${candidateUrl}`);
                continue;
            }

            const foundLinks = await page.$$eval("a[href^='GaraL']", elements =>
                elements.map(el => el.getAttribute('href'))
            ).catch(() => []);

            if (foundLinks.length > 0) {
                INDEX_URL = candidateUrl;
                links = foundLinks;
                console.log(`URL iscritti valido trovato: ${INDEX_URL}`);
                break;
            }
        }

        if (links.length === 0) {
            throw new Error(`Nessuna gara trovata per "${RAW_URL}". Verifica che l'elenco iscritti sia gia' stato pubblicato sul portale FIDAL.`);
        }

        const BASE_URL = INDEX_URL.substring(0, INDEX_URL.lastIndexOf('/') + 1);
        const meetingName = await page.$eval('header h4 strong', el => el.innerText.trim()).catch(() => "Meeting FIDAL");
        fs.writeFileSync('meeting_info.json', JSON.stringify({ name: meetingName, url: INDEX_URL }));
        console.log(`Meeting: ${meetingName}`);
        console.log(`Found ${links.length} race links.`);

        const reportData = [];

        for (const link of links) {
            const url = BASE_URL + link;
            console.log(`Scraping ${url}...`);

            await page.goto(url, { waitUntil: 'domcontentloaded', timeout: 30000 });
            await page.waitForTimeout(500); // slight pause to ensure table is rendered

            // Extract race name
            const raceName = await page.$eval('.jumbotron h3 strong', el => el.innerText.trim()).catch(() => "Gara Sconosciuta");

            // Extract participants
            const participants = await page.$$eval('table.table tbody tr', rows => {
                const data = [];
                for (const row of rows) {
                    const cells = row.querySelectorAll('td');
                    if (cells.length >= 6) {
                        const nominativoElement = cells[1].querySelector('a');
                        const nominativo = nominativoElement ? nominativoElement.innerText.trim() : cells[1].innerText.trim();
                        const fidal_link = nominativoElement ? nominativoElement.getAttribute('href') : '';
                        if (!nominativo) continue; // Skip empty rows or totals

                        data.push({
                            pettorale: cells[0].innerText.trim(),
                            nominativo: nominativo,
                            fidal_link: fidal_link,
                            anno_nascita: cells[2].innerText.trim(),
                            categoria: cells[3].innerText.trim(),
                            societa: cells[4].innerText.trim(),
                            accredito: cells[5].innerText.trim()
                        });
                    }
                }
                return data;
            });

            reportData.push({
                id_gara: link,
                nome_gara: raceName,
                numero_iscritti: participants.length,
                iscritti: participants
            });
        }

        console.log(`Finished scraping ${reportData.length} races. Saving to iscritti_meeting.json...`);
        fs.writeFileSync('iscritti_meeting.json', JSON.stringify(reportData, null, 2));

        await browser.close();
    } catch (err) {
        console.error('Errore durante lo scraping:', err.message || err);
        if (browser) {
            await browser.close().catch(() => {});
        }
        process.exit(1);
    }
})();
