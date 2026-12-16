# Status

Stand: 16.12.2026 · Phasen 1–10 erledigt, Version 0.4.0 (Zugang, Lizenz, Stick-Fassung). Haltepunkt 2 freigegeben: Repository **öffentlich** https://github.com/temmchen/digital-werkstatt, Web-Version auf GitHub Pages https://temmchen.github.io/digital-werkstatt/web/

## Erledigt

- **Simulationskern** `+dw/+sim` mit Bausteinregistrierung `+dw/+blocks` (UND, ODER, NICHT, RS-Flipflop, Vorwärts-/Rückwärtszähler), Delta-Zyklen, Grenze 200 Zyklen, keine Flanke bei k = 0. Referenzfälle R1–R6.
- **MATLAB-App** `DigitalWerkstatt` mit Werkbank, Schaltungs-Werkstatt (Platzieren, Verbinden, Verschieben, Löschen, Rückgängig/Wiederholen, Prüfen, Wahrheitstabelle, Laden/Speichern, Beispiele, automatische Sicherung), Übungen (Tipps, Kontrolle, Lösung, Zählerstände eintragen, Bau- und Fehler-Übungen in der Werkstatt) und Export (8 Ausgabearten). Einstellungen DE/FR, 0/1 oder L/H, Hilfe, Präsentationsmodus.
- **Skript-Schnittstelle** `dw.load`, `dw.run`, `dw.show`, `dw.table`; Beispielskripte je Stufe in `examples/de` und `examples/fr`; Beispielschaltungen in `shared/examples`.
- **Übungskatalog:** 37 Übungen in 5 Stufen (DE/FR), Typen Z, W, B, F, G, D, Französisch gegengelesen; Katalog `shared/catalog.json`.
- **Export:** Protokoll, Arbeitsblatt, Lösung und Ergebnisblatt immer auf genau einer DIN-A4-Seite (Hochformat). Zu lange Blätter werden als Ganzes verkleinert (MATLAB `dw.export.onePage`, Web `fitToPage`). Diagramm als PDF, PNG, SVG, CSV, TikZ; Schaltung als JSON.
- **Web-Version** `web/` ohne Build-Schritt, offline, keine Cookies, kein Tracking; bitgleich zu MATLAB (Referenzfälle, alle Übungen, Leitungsführung). `?lang=fr`, Direktlinks `#exercise=…`, `#worksheet=…`, `#solution=…`. Meldung mit „Neu laden“, falls ein Programmteil nicht geladen werden kann. Testserver `web/tools/serve.py`.
- **Tests:** MATLAB (`runtests('tests')`: Referenzfälle, Bausteine, Übungen, Export inkl. Einseiten-Prüfung aller Blätter, Sprachdateien, GUI-Rauchtest, Skripte) und Node.js (`cd web && npm test`).
- **GitHub-Abläufe** `.github/workflows/tests.yml` (Node.js; MATLAB R2023b und aktuell, im privaten Repository nur mit Lizenz-Token) und `pages.yml` (nur von Hand, erst nach Freigabe).
- README (kurz, DE, FR), CHANGELOG, Bildschirmfotos in `docs/img`.
- Doku DE/FR in `docs/de` und `docs/fr` (Schülerheft, Lehrerhandbuch, Simulationsmodell, Dateiformat), Französisch gegengelesen; Checkliste `docs/TEST_MATLAB_ONLINE.md`.
- GitHub: Repository öffentlich, Pages eingerichtet; Ablauf „Tests“ grün für Web, MATLAB R2023b und MATLAB aktuell.
- **Version 0.2.0 – Schaltfunktion** (MATLAB `+dw/+logic`, `dw.ui.LogicView`; Web `web/js/core/logic.js`, `web/js/ui/logic.js`): Gleichung oder Wahrheitstabelle → Schaltung, DNF (disjunktive Normalform), vereinfachte Gleichung (Quine-McCluskey mit exakter Überdeckung), Zeitablaufdiagramm; Animation durch die Tabelle (binär/Gray-Code, ⚡ bei Ausgangsänderung). MATLAB und Web erzeugen dieselben Schaltungen (Referenz `shared/logic/reference.json`, Test `TestLogic`, Web `logic.test.mjs`). Fehler `h.Value` an einem Button (LiveSim) behoben.
- **Version 0.4.0 – Zugang, Lizenz, Stick-Fassung:** Zugangs-Tor `web/js/zugang/` (aus der Smarthome-Werkstatt bzw. Werkbank übernommen, Software `digital`, Ablage `digital-werkstatt.zugang.*`), eingebunden in `web/js/app.js` › `checkAccess()` vor dem Start; Schalter `"aktiv"` in `config/zugang.json` (noch `false`, bis der Dienst 1.4.0 `digital` kennt), Beschreibung `docs/ZUGANG.md`, Tests `web/test/zugang.test.mjs`. Lizenz „Alle Rechte vorbehalten – Nutzung nur mit Zugang“ (`LICENSE` DE/FR, README, Handbücher, Schülerfassung). Stick-Fassung `web/tools/stick.mjs` → `stick/Digital-Werkstatt.html` (eine Datei, file://, 29 Module, Daten aus `shared/catalog.json` eingebettet) + `stick/LIESMICH.txt`; Browser-Prüfung `web/test/stick.check.mjs` in Chromium, Firefox und WebKit grün (Stick und Tor auf nachgebildeter Pages-Seite).
- **Version 0.3.1 – Querstrich auch in der Eingabe:** `toBars`/`barAt` in `web/js/core/notation.js` + `web/js/ui/barinput.js`, MATLAB `dw.logic.toBars` (Modus `'last'` für den Knopf), `dw.ui.barFont`. Bausteinnummer im Web-Schaltplan über dem Rahmen.
- **Version 0.3.0 – Querstrich und Typ G:** NICHT wird nur in der Anzeige als Querstrich gezeigt (intern bleibt `¬`): Web `web/js/core/notation.js` (Seiten-Beobachter in `app.js`), MATLAB `dw.logic.notTree/toHtml/toLatex/toUnicode/barSpans/fromBars`, `dw.ui.richText` (uihtml), PDF-Striche in `dw.export.Document`. Übungstyp G (`task.find`): `checkEquation`, `findSolutionText`, `findTable` in `web/js/core/exercise.js` und `+dw/+exercise`; Übungen 1.8, 2.9, 2.10.
- **Schülerfassung ohne MATLAB:** https://github.com/temmchen/digital-werkstatt-schueler, Seite https://temmchen.github.io/digital-werkstatt-schueler/ – erzeugt mit `node web/tools/schuelerfassung.mjs`.
- **Phase 10 – Zweitprüfung** (unabhängig): nichts Kritisches; Bitgleichheit an 9 neuen Schaltungen bestätigt. Behoben: Kopfzeile bei langen Titeln, Web-Start bei gesperrtem/beschädigtem Browserspeicher, „Prüfen“ in MATLAB und Web gleich (leerer Stimulus = Verläufe der Schaltung), Aufgabenfeld `locked` gegen den Modulo-Trick in 4.5/4.6, Schaltplan bei Zeichenaufgaben, Mindestgröße 50 % beim Einpassen, Taktgeber-Angabe in der Bausteinliste, Tipps 3.3/4.7, Musterverläufe 2.6/5.1/5.3, leerer Parameter im Web, tote Verweise, lastabhängiger Zeittest, Skript-Test schreibt nicht mehr ins Repository, README-Hinweis „offline“, Prüfpunkt Ersatzschrift ∧ ∨ ¬, neuere GitHub-Aktionen.

## Abweichungen und Hinweise (keine stillen Abstriche)

- Negierte Eingänge sind intern eigene NICHT-Glieder (PLAN.md, Frage 1).
- A4-Export für R2023b–R2024b über `print` mit A4-Papierformat (PLAN.md, Risiko 2), geprüft durch den GitHub-Lauf mit R2023b.
- MATLAB Online ist hier nicht prüfbar: Checkliste `docs/TEST_MATLAB_ONLINE.md`.
- Zu lange Blätter werden höchstens auf die halbe Größe verkleinert; nur sehr große eigene Schaltungen (z. B. 6 Eingänge, 64 Tabellenzeilen) gehen dann auf eine zweite Seite. Alle Übungen und Beispiele sind eine Seite.
- Nicht geändert (aus der Zweitprüfung): Bausteine heißen im Schaltplan B1, B2 … wie die Melder B1, B2 in einigen Übungen (Umbenennen wäre ein Formatbruch); automatische Anordnung für Schaltungen ohne Koordinaten (nur Skripte) ist einfach, Leitungen können sich kreuzen.
- Sehr große erzeugte Schaltungen (lange DNF mit 5–6 Eingängen) können vereinzelt eine Leitung behalten, die der Verleger nicht kreuzungsfrei legt (rot gestrichelt); alle Referenzfälle sind sauber.
- Ordner `build/` (Probeskripte, Probebilder, PDFs) ist von Git ausgenommen.

## Offen

- Zugangs-Tor einschalten: nach dem Deploy des Dienstes 1.4.0 (Software `digital`) in `config/zugang.json` `"aktiv": true` setzen, Schülerfassung neu erzeugen, beide Repositorys pushen, Pages-Ablauf der vollen Fassung von Hand starten.
- Test in MATLAB Online nach `docs/TEST_MATLAB_ONLINE.md` (durch eine Lehrkraft).

## Befehle

    matlab -batch "r = runtests('tests'); disp(table(r))"
    cd web && npm test
    python3 web/tools/serve.py      # dann http://127.0.0.1:8742/web/
    node web/tools/stick.mjs        # Stick-Fassung stick/Digital-Werkstatt.html (--ziel <Ordner>)
    node web/test/stick.check.mjs   # Browser-Prüfung (Playwright)
