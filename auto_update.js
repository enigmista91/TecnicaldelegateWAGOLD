const https = require('https');
const http = require('http');
const fs = require('fs');
const path = require('path');
const os = require('os');
const { execFileSync } = require('child_process');

const REPO = 'enigmista91/TecnicaldelegateWAGOLD';
const RELEASE_BASE = `https://github.com/${REPO}/releases/download/latest`;
const VERSION_URL = `${RELEASE_BASE}/version.json`;
const IS_WIN = process.platform === 'win32';
const ZIP_NAME = IS_WIN ? 'WA-Gold-TD-Dashboard-Windows.zip' : 'WA-Gold-TD-Dashboard-Mac.zip';
const ZIP_URL = `${RELEASE_BASE}/${ZIP_NAME}`;
const LAUNCHER_NAME = IS_WIN ? 'Avvia Scraping FIDAL.bat' : 'Avvia_Scraping_FIDAL_Mac.command';
const APP_DIR = __dirname;

// Never auto-overwrite a local Git development workspace
if (fs.existsSync(path.join(APP_DIR, '.git'))) {
    process.exit(0);
}

function fetchBuffer(url, timeoutMs = 5000, maxRedirects = 5) {
    return new Promise((resolve, reject) => {
        if (maxRedirects < 0) return reject(new Error('Troppi redirect'));
        const lib = url.startsWith('https:') ? https : http;
        const req = lib.get(url, {
            headers: { 'User-Agent': 'WA-Gold-TD-Dashboard-Updater' },
            timeout: timeoutMs
        }, (res) => {
            if ([301, 302, 303, 307, 308].includes(res.statusCode) && res.headers.location) {
                res.resume();
                const nextUrl = new URL(res.headers.location, url).toString();
                return resolve(fetchBuffer(nextUrl, timeoutMs, maxRedirects - 1));
            }
            if (res.statusCode !== 200) {
                res.resume();
                return reject(new Error(`HTTP ${res.statusCode}`));
            }
            const chunks = [];
            res.on('data', chunk => chunks.push(chunk));
            res.on('end', () => resolve(Buffer.concat(chunks)));
            res.on('error', reject);
        });
        req.on('timeout', () => {
            req.destroy();
            reject(new Error('Timeout connessione'));
        });
        req.on('error', reject);
    });
}

function readJsonSafe(filePath) {
    try {
        if (fs.existsSync(filePath)) {
            return JSON.parse(fs.readFileSync(filePath, 'utf8'));
        }
    } catch (e) {}
    return null;
}

function extractZip(zipPath, destDir) {
    if (fs.existsSync(destDir)) {
        fs.rmSync(destDir, { recursive: true, force: true });
    }
    fs.mkdirSync(destDir, { recursive: true });

    if (IS_WIN) {
        const psCmd = `Add-Type -AssemblyName System.IO.Compression.FileSystem; [System.IO.Compression.ZipFile]::ExtractToDirectory('${zipPath.replace(/'/g, "''")}', '${destDir.replace(/'/g, "''")}')`;
        execFileSync('powershell', ['-NoProfile', '-ExecutionPolicy', 'Bypass', '-Command', psCmd], { stdio: 'pipe' });
    } else {
        execFileSync('unzip', ['-oq', zipPath, '-d', destDir], { stdio: 'pipe' });
    }
}

function copyUpdateFiles(srcDir, dstDir) {
    let launcherUpdated = false;
    let depsChanged = false;

    const oldPkg = readJsonSafe(path.join(dstDir, 'package.json'));
    const newPkg = readJsonSafe(path.join(srcDir, 'package.json'));
    if (newPkg && (!oldPkg || JSON.stringify(oldPkg.dependencies || {}) !== JSON.stringify(newPkg.dependencies || {}))) {
        depsChanged = true;
    }

    const entries = fs.readdirSync(srcDir, { withFileTypes: true });
    for (const entry of entries) {
        const name = entry.name;
        // Never overwrite local runtime/user folders
        if (['node_modules', 'nodejs', 'nodejs_tmp', '.git'].includes(name)) continue;

        const srcPath = path.join(srcDir, name);
        const dstPath = path.join(dstDir, name);

        if (entry.isDirectory()) {
            if (!fs.existsSync(dstPath)) fs.mkdirSync(dstPath, { recursive: true });
            copyUpdateFiles(srcPath, dstPath);
        } else {
            const newContent = fs.readFileSync(srcPath);
            if (name === LAUNCHER_NAME) {
                const oldContent = fs.existsSync(dstPath) ? fs.readFileSync(dstPath) : null;
                if (!oldContent || !oldContent.equals(newContent)) {
                    fs.writeFileSync(dstPath + '.new', newContent);
                    launcherUpdated = true;
                }
            } else {
                fs.writeFileSync(dstPath, newContent);
                if (!IS_WIN && name.endsWith('.command')) {
                    try { fs.chmodSync(dstPath, 0o755); } catch (e) {}
                }
            }
        }
    }

    return { launcherUpdated, depsChanged };
}

(async () => {
    try {
        console.log('Controllo aggiornamenti su GitHub...');
        const remoteBuf = await fetchBuffer(VERSION_URL, 4500);
        const remoteVer = JSON.parse(remoteBuf.toString('utf8'));
        const localVer = readJsonSafe(path.join(APP_DIR, 'version.json'));

        if (!remoteVer || !remoteVer.sha) {
            process.exit(0);
        }

        if (localVer && localVer.sha === remoteVer.sha) {
            console.log(`App gia' aggiornata all'ultima versione (${remoteVer.sha.substring(0, 7)}).`);
            process.exit(0);
        }

        console.log(`Nuova versione disponibile (${remoteVer.sha.substring(0, 7)})! Aggiornamento automatico in corso...`);
        const zipBuf = await fetchBuffer(ZIP_URL, 60000);
        const tmpZip = path.join(os.tmpdir(), `wagold_update_${Date.now()}.zip`);
        const tmpDir = path.join(os.tmpdir(), `wagold_update_dir_${Date.now()}`);

        try {
            fs.writeFileSync(tmpZip, zipBuf);
            extractZip(tmpZip, tmpDir);
            const { launcherUpdated, depsChanged } = copyUpdateFiles(tmpDir, APP_DIR);

            // Persist version.json locally
            fs.writeFileSync(path.join(APP_DIR, 'version.json'), JSON.stringify(remoteVer, null, 2));

            if (depsChanged) {
                console.log('Nuove dipendenze rilevate: aggiornamento librerie (npm install)...');
                const npmCmd = IS_WIN ? 'npm.cmd' : 'npm';
                execFileSync(npmCmd, ['install'], { cwd: APP_DIR, stdio: 'inherit', shell: IS_WIN });
            }

            console.log('Aggiornamento completato con successo!');

            if (launcherUpdated) {
                // Signal launcher to atomically replace itself and restart
                process.exit(42);
            }
        } finally {
            try { if (fs.existsSync(tmpZip)) fs.unlinkSync(tmpZip); } catch (e) {}
            try { if (fs.existsSync(tmpDir)) fs.rmSync(tmpDir, { recursive: true, force: true }); } catch (e) {}
        }

        process.exit(0);
    } catch (err) {
        console.log(`Controllo aggiornamenti saltato (offline o non disponibile): ${err.message}`);
        process.exit(0);
    }
})();
