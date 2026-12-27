const fs = require('fs');
const { execSync } = require('child_process');

console.log("Generazione TD Dashboard 2.0...");

const iscritti = JSON.parse(fs.readFileSync('iscritti_meeting.json', 'utf8'));
let meetingInfo = { name: "Meeting Sconosciuto", url: "" };
if (fs.existsSync('meeting_info.json')) {
    meetingInfo = JSON.parse(fs.readFileSync('meeting_info.json', 'utf8'));
}

// Rilevazione metadati versione (da version.json delle Release o da Git locale)
let appVersion = { sha: null, shortSha: "dev", date: null, source: "unknown" };
try {
    if (fs.existsSync('version.json')) {
        const v = JSON.parse(fs.readFileSync('version.json', 'utf8'));
        if (v && v.sha) {
            appVersion = {
                sha: v.sha,
                shortSha: v.sha.substring(0, 7),
                date: v.date || null,
                source: "release"
            };
        }
    }
} catch (e) {}

if (!appVersion.sha) {
    try {
        const sha = execSync('git rev-parse HEAD', { stdio: ['ignore', 'pipe', 'ignore'] }).toString().trim();
        const date = execSync('git log -1 --format=%cI', { stdio: ['ignore', 'pipe', 'ignore'] }).toString().trim();
        if (sha) {
            appVersion = {
                sha,
                shortSha: sha.substring(0, 7),
                date: date || null,
                source: "git"
            };
        }
    } catch (e) {}
}

// Lettura del template dell'applicazione SPA
let html = fs.readFileSync('dashboard_app.html', 'utf8');

// Creazione del payload JSON da iniettare
const injection = `
        window.__INJECTED_MEETING__ = {
            info: ${JSON.stringify(meetingInfo)},
            races: ${JSON.stringify(iscritti)}
        };
        window.__APP_VERSION__ = ${JSON.stringify(appVersion)};
`;

// Iniezione
html = html.replace('/* __INJECT_MEETING__ */', injection);

fs.writeFileSync('td_dashboard.html', html);
console.log(`✅ Dashboard creata con successo: td_dashboard.html (versione: ${appVersion.shortSha})`);
console.log('Puoi aprire td_dashboard.html nel browser. I dati verranno salvati nel database locale!');
