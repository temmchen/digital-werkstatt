// Builds the student edition: the web version only, without MATLAB, for a public
// repository of its own (temmchen/digital-werkstatt-schueler).
//
//   node web/tools/schuelerfassung.mjs [target folder]     (default: ../digital-werkstatt-schueler)
//
// The target is emptied except for .git and then filled from this repository:
// web (without the MATLAB comparison test and the stick tool), shared, config (with the
// access gate switch config/zugang.json), the student guides in German and French
// (browser parts only), screenshots, LICENSE, README and the two GitHub workflows
// (tests, Pages). Nothing is edited by hand in the target.
import { cpSync, existsSync, mkdirSync, readdirSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { dirname, join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const root = resolve(dirname(fileURLToPath(import.meta.url)), '..', '..');
export const REPO = 'temmchen/digital-werkstatt-schueler';
export const PAGES = 'https://temmchen.github.io/digital-werkstatt-schueler/';
const FULL = 'https://github.com/temmchen/digital-werkstatt';

// Text changes in the student guides. Every "from" must exist exactly once, so a
// changed guide makes the build fail instead of leaving MATLAB text behind.
const GUIDES = {
  'docs/de/Schuelerheft.md': [
    ['Es gibt zwei Wege. Beide zeigen dieselben fünf Bereiche.\n\n- **Im Browser (Web-Version):** Deine Lehrkraft nennt dir eine Adresse. Du öffnest sie in einem aktuellen Browser. Du musst nichts installieren.\n- **In MATLAB:** Du gibst im Befehlsfenster `DigitalWerkstatt` ein und drückst die Eingabetaste. Es öffnet sich ein Fenster. In MATLAB Online (MATLAB im Browser) ist es derselbe Befehl.',
      `Öffne in einem aktuellen Browser (Safari, Chrome, Edge oder Firefox) die Adresse\n\n**<${PAGES}>**\n\nDu musst nichts installieren. Beim ersten Öffnen meldest du dich mit dem Zugang an, den dir deine Lehrkraft gibt (Einladung per QR-Code oder Anmeldename und Passwort). Das Programm speichert nichts über dich; Einstellungen wie die Sprache bleiben nur in deinem Browser.`],
    ['| `Diagramm (PDF)` (MATLAB) oder `Diagramm (SVG)` (Browser) |', '| `Diagramm (SVG)` |'],
    ['**In MATLAB** landen die Dateien im Ordner, der bei `Ordner` steht. Das ist zu Beginn der Unterordner `DigitalWerkstatt-Export` im aktuellen MATLAB-Ordner. In **MATLAB Online** findest du die Dateien links im Dateibereich. Mit Rechtsklick und `Herunterladen` holst du sie auf dein Gerät.\n\n**Im Browser** werden', 'Der Browser lädt'],
    ['CSV-, TikZ-, JSON-, SVG- und PNG-Dateien heruntergeladen. Die PDF-Dateien', 'CSV-, TikZ-, JSON-, SVG- und PNG-Dateien herunter (meist in den Ordner „Downloads“). Die PDF-Dateien'],
    [/### In MATLAB\n\n[^\n]*\n\n### Im Browser\n/, '### PDF erzeugen\n'],
  ],
  'docs/fr/Cahier_eleve.md': [
    ['Il y a deux possibilités. Les deux montrent les mêmes cinq zones.\n\n', ''],
    ['- **Dans le navigateur (version web) :** Ton enseignant te donne une adresse. Tu l’ouvres dans un navigateur récent. Tu n’as rien à installer.\n- **Dans MATLAB :** Tu tapes `DigitalWerkstatt` dans la fenêtre de commande et tu appuies sur la touche Entrée. Une fenêtre s’ouvre. Dans MATLAB Online (MATLAB dans le navigateur), la commande est la même.',
      `Ouvre dans un navigateur récent (Safari, Chrome, Edge ou Firefox) l’adresse\n\n**<${PAGES}?lang=fr>**\n\nTu n’as rien à installer. À la première ouverture, tu te connectes avec l’accès que te donne ton enseignant (invitation par code QR ou identifiant et mot de passe). Le programme n’enregistre rien sur toi ; les réglages comme la langue restent seulement dans ton navigateur.`],
    ['| `Chronogramme (PDF)` (MATLAB) ou `Chronogramme (SVG)` (navigateur) |', '| `Chronogramme (SVG)` |'],
    [/\*\*Dans MATLAB\*\*, les fichiers[^\n]*\n\n/, ''],
    ['**Dans le navigateur**, les fichiers CSV, TikZ, JSON, SVG et PNG sont téléchargés.', 'Le navigateur télécharge les fichiers CSV, TikZ, JSON, SVG et PNG (le plus souvent dans le dossier « Téléchargements »).'],
    [/### Dans MATLAB\n\n[^\n]*\n\n### Dans le navigateur\n/, '### Créer un PDF\n'],
  ],
};

function replaceOnce(text, from, to, file) {
  if (from instanceof RegExp) {
    const hits = text.match(new RegExp(from.source, 'g')) ?? [];
    if (hits.length !== 1) throw new Error(`${file}: pattern ${from} found ${hits.length} times`);
    return text.replace(from, to);
  }
  const n = text.split(from).length - 1;
  if (n !== 1) throw new Error(`${file}: text found ${n} times: ${from.slice(0, 60)}…`);
  return text.replace(from, () => to);
}

function guide(file) {
  let text = readFileSync(join(root, file), 'utf8');
  for (const [from, to] of GUIDES[file]) text = replaceOnce(text, from, to, file);
  if (/matlab/i.test(text)) throw new Error(`${file}: MATLAB is still mentioned`);
  return text;
}

const README = `# Digital-Werkstatt – Schülerfassung · version élève

**Digitaltechnik im Browser: Gatter, Flipflops und Zähler bauen, simulieren und im Zeitablaufdiagramm verstehen.**
**L’électronique numérique dans le navigateur : construire des portes, des bascules et des compteurs, les simuler et les comprendre dans le chronogramme.**

## ▶ Starten · Démarrer

| Deutsch | Français |
|---|---|
| **<${PAGES}>** | **<${PAGES}?lang=fr>** |

Nur mit Zugang: Deine Lehrkraft gibt dir eine Einladung (QR-Code) oder Anmeldename und Passwort. Nichts installieren, keine Cookies, keine Werbung.
Uniquement avec un accès : ton enseignant te donne une invitation (code QR) ou un identifiant et un mot de passe. Rien à installer, pas de cookies, pas de publicité.

Lehrkräfte können die Schülerfassung aus VoltJournal über **Übersicht → Tools** öffnen. Diese Freigabe gilt im aktuellen Tab und wird online geprüft.
Les enseignants peuvent ouvrir la version élève via **Aperçu → Outils** dans VoltJournal. Cet accès est vérifié en ligne dans l’onglet en cours.

![Die Schaltungs-Werkstatt](docs/img/werkstatt.png)

## Was kann ich damit machen? · Qu’est-ce que je peux faire ?

| Bereich · Zone | Deutsch | Français |
|---|---|---|
| **Werkbank · Établi** | Einen Baustein ausprobieren: Eingänge schalten, Ausgang und Wahrheitstabelle sehen. | Essayer un bloc : commuter les entrées, voir la sortie et la table de vérité. |
| **Schaltfunktion · Fonction logique** | Gleichung oder Wahrheitstabelle eingeben: Das Programm baut die Schaltung und läuft die Tabelle Zeile für Zeile durch – du siehst, wann ein Ausgang umschaltet. | Saisir une équation ou une table de vérité : le programme construit le circuit et parcourt la table ligne par ligne – tu vois quand une sortie bascule. |
| **Schaltungs-Werkstatt · Atelier** | Eigene Schaltungen bauen, prüfen, simulieren, speichern. | Construire, vérifier, simuler et enregistrer ses propres circuits. |
| **Übungen · Exercices** | 37 Übungen in 5 Stufen, mit Tipps und Kontrolle. | 37 exercices en 5 niveaux, avec indices et contrôle. |
| **Export** | Protokoll, Arbeitsblatt und Ergebnis als PDF (eine A4-Seite), Diagramm als Bild. | Compte rendu, fiche et résultat en PDF (une page A4), chronogramme en image. |

## Anleitung · Mode d’emploi

- Deutsch: [Schülerheft](docs/de/Schuelerheft.md)
- Français : [Cahier de l’élève](docs/fr/Cahier_eleve.md)

## Ohne Internet · Sans internet

Für Schul-PCs ohne Internet gibt deine Lehrkraft eine Stick-Fassung aus (eine Datei, Doppelklick).
Pour les PC de l’école sans internet, ton enseignant distribue une version sur clé USB (un fichier, double-clic).

## Hinweise · Remarques

- Diese Fassung enthält nur die Browser-Version. Die vollständige Fassung mit MATLAB-App und Lehrerhandbuch: <${FULL}>.
  Cette version ne contient que la version navigateur. La version complète avec l’application MATLAB et le manuel de l’enseignant : <${FULL}>.
- Die Digital-Werkstatt ist kein Produkt von Siemens und steht in keiner Verbindung zu Siemens. Es werden keine Schülerdaten gespeichert; ein Name auf dem Ergebnisblatt erscheint nur im Ausdruck.
  L’atelier numérique n’est pas un produit Siemens et n’a aucun lien avec Siemens. Aucune donnée d’élève n’est enregistrée ; un nom sur la feuille de résultat n’apparaît qu’à l’impression.
- Lizenz: Alle Rechte vorbehalten – Nutzung nur mit einem von Tom Bleyer erteilten Zugang (\`LICENSE\`). Der Quelltext ist einsehbar, darf aber ohne schriftliche Erlaubnis nicht genutzt, vervielfältigt, verändert oder weitergegeben werden. Stände bis Version 0.3.1 bleiben unter ihrer damaligen Lizenz (MIT bzw. CC BY-SA 4.0).
  Licence : tous droits réservés – utilisation uniquement avec un accès accordé par Tom Bleyer (\`LICENSE\`). Le code source est consultable, mais ne peut être ni utilisé, ni reproduit, ni modifié, ni transmis sans autorisation écrite. Les versions jusqu’à 0.3.1 restent sous leur licence d’alors (MIT ou CC BY-SA 4.0).

Diese Fassung wird aus <${FULL}> erzeugt; Änderungen bitte dort.
Cette version est produite à partir de <${FULL}> ; merci d’y proposer les modifications.
`;

const TESTS_YML = `# Runs the tests of the web version (Node.js, no dependencies).
name: Tests

on:
  push:
  pull_request:
  workflow_dispatch:

jobs:
  web:
    name: Web (Node.js)
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v7
      - uses: actions/setup-node@v7
        with:
          node-version: 24
      - run: npm test
        working-directory: web
`;

const PAGES_YML = `# Publishes the web version on GitHub Pages after every push to main.
name: Pages

on:
  push:
    branches: [main]
  workflow_dispatch:

permissions:
  contents: read
  pages: write
  id-token: write

concurrency:
  group: pages
  cancel-in-progress: true

jobs:
  deploy:
    runs-on: ubuntu-latest
    environment:
      name: github-pages
      url: \${{ steps.deployment.outputs.page_url }}
    steps:
      - uses: actions/checkout@v7
      - name: Assemble site (web, shared, config)
        run: |
          mkdir -p site
          cp -R web shared config site/
          rm -rf site/web/test site/web/tools
          printf '<!DOCTYPE html><meta charset="utf-8"><title>Digital-Werkstatt</title><script>location.replace("web/" + location.search + location.hash)</script><meta http-equiv="refresh" content="0; url=web/"><a href="web/">Digital-Werkstatt</a>\\n' > site/index.html
      - uses: actions/configure-pages@v6
      - uses: actions/upload-pages-artifact@v5
        with:
          path: site
      - id: deployment
        uses: actions/deploy-pages@v5
`;

export function build(target) {
  target = resolve(target);
  if (target === root || root.startsWith(`${target}/`)) throw new Error('target must be outside the repository');
  mkdirSync(target, { recursive: true });
  for (const entry of readdirSync(target)) if (entry !== '.git') rmSync(join(target, entry), { recursive: true, force: true });

  const copy = (from, to = from) => cpSync(join(root, from), join(target, to), { recursive: true });
  copy('web');
  rmSync(join(target, 'web', 'test', 'route.test.mjs'));            // compares with MATLAB output
  rmSync(join(target, 'web', 'tools', 'schuelerfassung.mjs'));       // this builder
  rmSync(join(target, 'web', 'test', 'schueler.test.mjs'));          // and its test
  rmSync(join(target, 'web', 'tools', 'stick.mjs'));                 // stick edition: full version only
  rmSync(join(target, 'web', 'test', 'stick.check.mjs'));
  copy('shared');
  copy('config');
  copy('LICENSE');
  for (const img of readdirSync(join(root, 'docs', 'img'))) copy(join('docs', 'img', img));
  for (const file of Object.keys(GUIDES)) {
    mkdirSync(dirname(join(target, file)), { recursive: true });
    writeFileSync(join(target, file), guide(file));
  }
  writeFileSync(join(target, 'README.md'), README);
  writeFileSync(join(target, '.gitignore'), '.DS_Store\nnode_modules/\n');
  mkdirSync(join(target, '.github', 'workflows'), { recursive: true });
  writeFileSync(join(target, '.github', 'workflows', 'tests.yml'), TESTS_YML);
  writeFileSync(join(target, '.github', 'workflows', 'pages.yml'), PAGES_YML);
  return target;
}

if (process.argv[1] && resolve(process.argv[1]) === fileURLToPath(import.meta.url)) {
  const target = build(process.argv[2] ?? join(root, '..', 'digital-werkstatt-schueler'));
  console.log(`Schülerfassung: ${target}`);
  if (!existsSync(join(target, '.git'))) console.log('(noch kein Git-Repository im Ziel)');
}
