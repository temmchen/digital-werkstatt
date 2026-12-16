// Browser check of the stick edition and of the access gate (not part of `npm test`: needs Playwright).
//
//   node web/tools/stick.mjs && node web/test/stick.check.mjs [chromium firefox webkit]
//
// Playwright is not a dependency of this repository. The script looks for it in PLAYWRIGHT_MODULE (folder of the
// package) or in ~/Documents/GitHub/geotafel/node_modules/playwright; browsers in PLAYWRIGHT_BROWSERS_PATH
// (default ~/Library/Caches/ms-playwright-lokal).
//
// Part 1 – stick: opens stick/Digital-Werkstatt.html with file://, no network allowed. Starts without console
// errors, no sign-in mask, all five areas reachable, an exercise opens, an example loads into the workshop, the
// export area shows its buttons, French can be selected.
// Part 2 – gate on the hosted page: https://temmchen.github.io/digital-werkstatt/web/ is served from this folder
// (routing), the access service is simulated. "aktiv": false → app starts without a call to the service;
// "aktiv": true → mask, the app waits; sign-in with password (software "digital") → app starts.
import { createRequire } from 'node:module';
import { existsSync, readFileSync } from 'node:fs';
import { homedir } from 'node:os';
import { join, dirname, resolve, extname } from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';

const root = resolve(dirname(fileURLToPath(import.meta.url)), '..', '..');
process.env.PLAYWRIGHT_BROWSERS_PATH ??= join(homedir(), 'Library', 'Caches', 'ms-playwright-lokal');
const pwFolder = process.env.PLAYWRIGHT_MODULE ?? join(homedir(), 'Documents', 'GitHub', 'geotafel', 'node_modules', 'playwright');
const pw = createRequire(join(pwFolder, 'package.json'))(pwFolder);

const STICK = join(root, 'stick', 'Digital-Werkstatt.html');
if (!existsSync(STICK)) { console.log('stick/Digital-Werkstatt.html fehlt – zuerst: node web/tools/stick.mjs'); process.exit(1); }
const browsers = process.argv.slice(2).length ? process.argv.slice(2) : ['chromium', 'firefox'];
const SERVICE = 'https://werkbank-zugang.temmchen.workers.dev';
const PAGES = 'https://temmchen.github.io/digital-werkstatt/';

let failed = 0;
const check = (ok, text) => { console.log(`  ${ok ? 'ok  ' : 'FEHLER'} ${text}`); if (!ok) failed++; };

function watch(page) {
  const errors = [];
  page.on('console', (m) => { if (m.type() === 'error') errors.push(m.text()); });
  page.on('pageerror', (e) => errors.push(String(e)));
  return errors;
}

async function stick(browser) {
  const page = await browser.newPage();
  const errors = watch(page);
  const network = [];
  await page.route('**/*', (route) => {
    const u = route.request().url();
    if (/^(file|data|blob):/.test(u)) return route.continue();
    network.push(u);
    return route.abort();
  });
  await page.goto(pathToFileURL(STICK).href);
  await page.waitForFunction(() => document.querySelectorAll('#tabs [role=tab]').length === 5, null, { timeout: 15000 });
  check(await page.evaluate(() => globalThis.__DIGITAL_WERKSTATT_STICK === true), 'Stick-Kennzeichen gesetzt');
  check(await page.locator('[data-digital-werkstatt-tor]').count() === 0, 'keine Anmeldemaske');
  for (const tab of ['workbench', 'logic', 'workshop', 'exercises', 'export']) {
    await page.click(`#tab-${tab}`);
    const visible = await page.isVisible(`#view-${tab}`);
    const filled = await page.evaluate((t) => document.getElementById(`view-${t}`).textContent.trim().length > 20, tab);
    check(visible && filled, `Bereich ${tab} erreichbar`);
  }
  await page.click('#tab-exercises');
  await page.evaluate(() => { location.hash = '#exercise=2.3'; });
  await page.waitForFunction(() => window.digitalWerkstatt.exercises.current?.id === '2.3', null, { timeout: 10000 });
  check(await page.evaluate(() => document.getElementById('view-exercises').textContent.includes('2.3')), 'Übung 2.3 geöffnet');
  await page.evaluate(() => { location.hash = '#exercise=4.5'; });
  await page.waitForFunction(() => window.digitalWerkstatt.exercises.current?.id === '4.5', null, { timeout: 10000 });
  check(true, 'Übung 4.5 geöffnet');
  await page.click('#tab-workshop');
  const blocks = await page.evaluate(async () => {
    await window.digitalWerkstatt.workshop.loadExample({ value: '2_halbaddierer.json' });
    return window.digitalWerkstatt.workshop.circuit.blocks.length;
  });
  check(blocks > 0, `Beispiel in die Werkstatt geladen (${blocks} Bausteine)`);
  await page.click('#tab-export');
  check(await page.locator('#view-export button').count() >= 4, 'Export-Bereich mit Knöpfen');
  await page.selectOption('#app-settings select >> nth=0', 'fr');
  await page.waitForFunction(() => document.documentElement.lang === 'fr', null, { timeout: 10000 });
  const fr = await page.textContent('#tab-exercises');
  check(fr.trim() === 'Exercices', `Sprache FR („${fr.trim()}“)`);
  await page.click('#tab-exercises');
  check(await page.evaluate(() => document.getElementById('view-exercises').textContent.length > 50), 'Übungen auf Französisch');
  check(network.length === 0, `kein Netzzugriff${network.length ? ': ' + network.join(', ') : ''}`);
  check(errors.length === 0, `keine Konsolenfehler${errors.length ? ': ' + errors.join(' | ') : ''}`);
  await page.close();
}

const TYPES = { '.html': 'text/html', '.js': 'text/javascript', '.json': 'application/json', '.css': 'text/css', '.svg': 'image/svg+xml', '.png': 'image/png' };

/** Serves this folder as the hosted page; config/zugang.json with "aktiv" as given; simulated service. */
async function hosted(browser, aktiv) {
  const context = await browser.newContext();
  const page = await context.newPage();
  const errors = watch(page);
  const calls = [];
  await context.route(`${PAGES}**`, (route) => {
    const path = decodeURIComponent(new URL(route.request().url()).pathname.replace('/digital-werkstatt/', '')) || 'index.html';
    if (path === 'config/zugang.json') {
      const k = JSON.parse(readFileSync(join(root, 'config', 'zugang.json'), 'utf8'));
      return route.fulfill({ status: 200, contentType: 'application/json', body: JSON.stringify({ ...k, aktiv }) });
    }
    const file = join(root, path.endsWith('/') ? path + 'index.html' : path);
    if (!file.startsWith(root) || !existsSync(file)) return route.fulfill({ status: 404, body: '' });
    return route.fulfill({ status: 200, contentType: TYPES[extname(file)] ?? 'application/octet-stream', body: readFileSync(file) });
  });
  const cors = { 'Access-Control-Allow-Origin': 'https://temmchen.github.io', 'Access-Control-Allow-Headers': 'Content-Type, Authorization', 'Access-Control-Allow-Methods': 'POST, OPTIONS' };
  await context.route(`${SERVICE}/**`, (route) => {
    const req = route.request();
    if (req.method() === 'OPTIONS') return route.fulfill({ status: 204, headers: cors });
    const path = new URL(req.url()).pathname;
    const body = req.postData() ? JSON.parse(req.postData()) : {};
    calls.push({ path, body });
    const json = (status, data) => route.fulfill({ status, headers: { ...cors, 'Content-Type': 'application/json' }, body: JSON.stringify(data) });
    if (path === '/api/lage') return json(200, { antraege: false });
    if (path === '/api/lizenz/anmelden') {
      return body.software === 'digital' && body.kennung === 'probe-3a' && body.passwort === 'nur-ein-test'
        ? json(200, { zeichen: 'probezeichen', bis: Date.now() + 3600e3, name: 'Probe 3A', art: 'schueler' })
        : json(401, { fehler: 'anmeldung' });
    }
    if (path === '/api/zeichen/pruefen') return json(200, { gueltig: body.zeichen === 'probezeichen' && body.software === 'digital', name: 'Probe 3A', art: 'schueler', zeichen: 'probezeichen', bis: Date.now() + 3600e3 });
    return json(404, { fehler: 'unbekannt' });
  });
  await page.goto(`${PAGES}web/?zugang=probe-3a`);
  if (!aktiv) {
    await page.waitForFunction(() => document.querySelectorAll('#tabs [role=tab]').length === 5, null, { timeout: 15000 });
    check(calls.length === 0, '"aktiv": false → App startet ohne Aufruf des Dienstes');
  } else {
    await page.waitForSelector('[data-digital-werkstatt-tor]', { state: 'attached', timeout: 15000 }); // host element has no own box
    check(await page.evaluate(() => document.querySelectorAll('#tabs [role=tab]').length === 0), '"aktiv": true → Maske, App wartet');
    const title = await page.evaluate(() => document.querySelector('[data-digital-werkstatt-tor]').shadowRoot.querySelector('h1')?.textContent);
    check(title === 'Digital-Werkstatt', `Maske mit Titel „${title}“`);
    check(await page.inputValue('#dw-tor-kennung') === 'probe-3a', '?zugang= füllt den Anmeldenamen vor');
    await page.fill('#dw-tor-passwort', 'nur-ein-test');
    await page.press('#dw-tor-passwort', 'Enter');
    await page.waitForFunction(() => document.querySelectorAll('#tabs [role=tab]').length === 5, null, { timeout: 15000 });
    const login = calls.find((c) => c.path === '/api/lizenz/anmelden');
    check(login?.body.software === 'digital', 'Anmeldung sendet software "digital"; App startet danach');
    check(!page.url().includes('zugang='), '?zugang= aus der Adresse entfernt');
    // reload: the stored token is checked again (software "digital") and the app starts without the mask
    await page.waitForLoadState('networkidle'); // a fetch cut off by the reload is not an error of the app
    calls.length = 0;
    await page.reload();
    await page.waitForFunction(() => document.querySelectorAll('#tabs [role=tab]').length === 5, null, { timeout: 15000 });
    check(calls.some((c) => c.path === '/api/zeichen/pruefen' && c.body.software === 'digital'), 'Neu laden: Zeichen geprüft, ohne Maske frei');
  }
  check(errors.length === 0, `keine Konsolenfehler${errors.length ? ': ' + errors.join(' | ') : ''}`);
  await context.close();
}

for (const name of browsers) {
  console.log(`${name}:`);
  const browser = await pw[name].launch();
  try {
    await stick(browser);
    await hosted(browser, false);
    await hosted(browser, true);
  } catch (err) {
    check(false, String(err.message ?? err).split('\n')[0]);
  } finally {
    await browser.close();
  }
}
console.log(failed ? `${failed} Prüfung(en) fehlgeschlagen` : 'alles in Ordnung');
process.exit(failed ? 1 : 0);
