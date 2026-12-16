# Digital-Werkstatt

[![Open in MATLAB Online](https://www.mathworks.com/images/responsive/global/open-in-matlab-online.svg)](https://matlab.mathworks.com/open/github/v1?repo=temmchen/digital-werkstatt&file=DigitalWerkstatt.m)

Die Digital-Werkstatt ist ein Lernprogramm für die Digitaltechnik im Unterricht eines Lycée technique. Alles geht per Klick: Eingänge umschalten, Schaltungen aufbauen, Zeitablaufdiagramme ablesen und zeichnen. Es gibt sie zweimal mit demselben Inhalt:

- als **MATLAB-App** (ab R2023b und in MATLAB Online, nur Grund-MATLAB, keine Toolbox),
- als **Web-Version** (HTML, CSS und JavaScript ohne Installation; offline nutzbar, keine Cookies, kein Tracking).

Beide Fassungen nutzen dieselben Dateien in `shared/` (Übungen, Beispiele, Sprachen) und rechnen bitgleich; das prüfen die Referenzfälle R1–R6.

## Die fünf Bereiche

| Bereich | Inhalt |
|---|---|
| **Werkbank** | Ein Baustein (UND, ODER, NICHT, RS-Flipflop, Vorwärts-/Rückwärtszähler) mit Schaltzeichen, Wahrheits- bzw. Zustandstabelle, Gleichung und Zeitablaufdiagramm |
| **Schaltfunktion** | Gleichung oder Wahrheitstabelle eingeben → Schaltung, Normalform (DNF, disjunktive Normalform), vereinfachte Gleichung und Zeitablaufdiagramm; die Tabelle läuft als Animation Zeile für Zeile durch (⚡ zeigt, wo ein Ausgang umschaltet) |
| **Schaltungs-Werkstatt** | Schaltungen per Klick bauen, prüfen und simulieren; Wahrheitstabelle; Laden und Speichern |
| **Übungen** | 37 Übungen in 5 Stufen: Verläufe zeichnen, Gleichungen aus dem Zeitablaufdiagramm finden, Zählerstände eintragen, Wahrheitstabellen, Schaltungen bauen, Fehler finden – mit Tipps, Kontrolle und Lösung |
| **Export** | Protokoll, Arbeitsblatt und Lösung als PDF (Portable Document Format) – eine DIN-A4-Seite, zu lange Blätter werden verkleinert –, Diagramm als SVG (Scalable Vector Graphics), PNG (Portable Network Graphics), CSV (kommagetrennte Werte) oder TikZ (für LaTeX) |

Einstellungen: Sprache Deutsch/Französisch, Pegel 0/1 oder L/H, Hilfe je Bereich, Präsentationsmodus (große Schrift für den Beamer), automatische Sicherung.

![Werkbank](docs/img/werkbank.png)

## Starten

**MATLAB:** Ordner öffnen und eingeben

    DigitalWerkstatt

**MATLAB Online:** auf das Abzeichen oben klicken, dann `DigitalWerkstatt` ausführen.

**Als Datei (MATLAB oder MATLAB Online):**

- Toolbox [`DigitalWerkstatt.mltbx`](https://github.com/temmchen/digital-werkstatt/releases/latest/download/DigitalWerkstatt.mltbx): herunterladen und doppelklicken (in MATLAB Online im Dateibereich öffnen); MATLAB installiert sie als Add-On. Danach überall `DigitalWerkstatt`.
- Ordner als [`DigitalWerkstatt.zip`](https://github.com/temmchen/digital-werkstatt/releases/latest/download/DigitalWerkstatt.zip): entpacken, in den Ordner wechseln, `DigitalWerkstatt`. Oder in einer Zeile:

      unzip('https://github.com/temmchen/digital-werkstatt/releases/latest/download/DigitalWerkstatt.zip'); cd DigitalWerkstatt; DigitalWerkstatt

Die Dateien gehören zur jeweils neuesten [Version](https://github.com/temmchen/digital-werkstatt/releases) und enthalten nur die MATLAB-App (ohne Web-Version und Tests). Bauen: `addpath tools; packageApp` (schreibt nach `dist/`).

**Web-Version:** `web/index.html` über einen Webserver öffnen (die Seite lädt Dateien aus `shared/`). Lokal im Ordner des Repositorys:

    python3 web/tools/serve.py

dann <http://127.0.0.1:8742/web/> öffnen.

**Stick-Fassung** für Schul-PCs (Doppelklick, ohne Internet, ohne Server, ohne Anmeldung): `node web/tools/stick.mjs` schreibt `stick/Digital-Werkstatt.html` (eine Datei mit allen Programmteilen und Übungen) und `stick/LIESMICH.txt`; mit `--ziel <Ordner>` zusätzlich nach `<Ordner>/Digital-Werkstatt/`. Prüfung in Chromium und Firefox: `node web/test/stick.check.mjs` (braucht Playwright). „Offline“ heißt: Die Seite braucht kein Internet und lädt nichts von fremden Servern; sie braucht aber einen Webserver (lokal genügt der Befehl oben mit Python), denn direkt als Datei (`file://`) geöffnet blockiert der Browser das Nachladen. Ohne eigene Installation geht es über GitHub Pages (mit Zugang, siehe [Lizenz](#lizenz)): <https://temmchen.github.io/digital-werkstatt/web/>. Französisch: `?lang=fr`; Direktlinks: `#exercise=3.2`, `#worksheet=3.2`, `#solution=3.2`.

## Skripte

Drei Zeilen genügen:

    c = dw.load('3_selbsthaltung');
    r = dw.run(c, 'S', '0100011000', 'R', '0001001010');
    dw.show(r)

Beispiele je Stufe in `examples/de` und `examples/fr`; `dw.table(c)` gibt die Wahrheitstabelle aus.

## Dokumentation

- [Schülerheft](docs/de/Schuelerheft.md) · [Lehrerhandbuch](docs/de/Lehrerhandbuch.md)
- [Simulationsmodell](docs/de/Simulationsmodell.md) · [Dateiformat](docs/de/Dateiformat.md)
- [Checkliste MATLAB Online](docs/TEST_MATLAB_ONLINE.md)
- [Änderungen](CHANGELOG.md)

## Tests

    matlab -batch "r = runtests('tests'); disp(table(r))"
    cd web && npm test

## Hinweise

Die Digital-Werkstatt ist kein Produkt von Siemens und steht in keiner Verbindung zu Siemens. Es werden keine Schülerdaten gespeichert; ein Name auf dem Ergebnisblatt erscheint nur im Ausdruck.

## Lizenz

Alle Rechte vorbehalten ([LICENSE](LICENSE)). Die Digital-Werkstatt darf nur mit einem von Tom Bleyer erteilten **Zugang** (Lizenz) genutzt werden: Schülerinnen, Schüler und Lehrkräfte mit Zugang nutzen die gehostete Seite bzw. die ihnen ausgegebene Fassung (Stick-Fassung, MATLAB-App) im Unterricht. Der Quelltext ist einsehbar; Nutzung, Vervielfältigung, Veränderung und Weitergabe nur mit schriftlicher Erlaubnis. Stände bis Version 0.3.1 bleiben unter ihrer damaligen Lizenz (MIT bzw. CC BY-SA 4.0).

Auf GitHub Pages fragt die Seite nach dem Zugang: Einladung per QR-Code (`?einladung=…`), Anmeldename und Passwort (`?zugang=<name>` füllt den Namen vor) oder Passkey der Lehrkraft. Lokal (`serve.py`) und in der Stick-Fassung ist keine Anmeldung nötig. Einzelheiten und Schalter: [docs/ZUGANG.md](docs/ZUGANG.md).
