# Status

Stand: 12.12.2026 · Phasen 1–9 erledigt, **Haltepunkt 2** erreicht. Repository privat: https://github.com/temmchen/digital-werkstatt

## Erledigt

- **Simulationskern** `+dw/+sim` mit Bausteinregistrierung `+dw/+blocks` (UND, ODER, NICHT, RS-Flipflop, Vorwärts-/Rückwärtszähler), Delta-Zyklen, Grenze 200 Zyklen, keine Flanke bei k = 0. Referenzfälle R1–R6.
- **MATLAB-App** `DigitalWerkstatt` mit Werkbank, Schaltungs-Werkstatt (Platzieren, Verbinden, Verschieben, Löschen, Rückgängig/Wiederholen, Prüfen, Wahrheitstabelle, Laden/Speichern, Beispiele, automatische Sicherung), Übungen (Tipps, Kontrolle, Lösung, Zählerstände eintragen, Bau- und Fehler-Übungen in der Werkstatt) und Export (8 Ausgabearten). Einstellungen DE/FR, 0/1 oder L/H, Hilfe, Präsentationsmodus.
- **Skript-Schnittstelle** `dw.load`, `dw.run`, `dw.show`, `dw.table`; Beispielskripte je Stufe in `examples/de` und `examples/fr`; Beispielschaltungen in `shared/examples`.
- **Übungskatalog:** 34 Übungen in 5 Stufen (DE/FR), Französisch gegengelesen; Katalog `shared/catalog.json`.
- **Export:** Protokoll, Arbeitsblatt, Lösung und Ergebnisblatt immer auf genau einer DIN-A4-Seite (Hochformat). Zu lange Blätter werden als Ganzes verkleinert (MATLAB `dw.export.onePage`, Web `fitToPage`). Diagramm als PDF, PNG, SVG, CSV, TikZ; Schaltung als JSON.
- **Web-Version** `web/` ohne Build-Schritt, offline, keine Cookies, kein Tracking; bitgleich zu MATLAB (Referenzfälle, alle Übungen, Leitungsführung). `?lang=fr`, Direktlinks `#exercise=…`, `#worksheet=…`, `#solution=…`. Meldung mit „Neu laden“, falls ein Programmteil nicht geladen werden kann. Testserver `web/tools/serve.py`.
- **Tests:** MATLAB (`runtests('tests')`: Referenzfälle, Bausteine, Übungen, Export inkl. Einseiten-Prüfung aller Blätter, Sprachdateien, GUI-Rauchtest, Skripte) und Node.js (`cd web && npm test`: 51 Tests).
- **GitHub-Abläufe** `.github/workflows/tests.yml` (Node.js; MATLAB R2023b und aktuell, im privaten Repository nur mit Lizenz-Token) und `pages.yml` (nur von Hand, erst nach Freigabe).
- README (kurz, DE, FR), CHANGELOG, Bildschirmfotos in `docs/img`.
- Doku DE/FR in `docs/de` und `docs/fr` (Schülerheft, Lehrerhandbuch, Simulationsmodell, Dateiformat), Französisch gegengelesen; Checkliste `docs/TEST_MATLAB_ONLINE.md`.
- GitHub: Repository privat angelegt; Ablauf „Tests“ grün (Web); MATLAB-Ablauf läuft erst öffentlich oder mit Lizenz-Token.

## Abweichungen und Hinweise (keine stillen Abstriche)

- Negierte Eingänge sind intern eigene NICHT-Glieder (PLAN.md, Frage 1).
- A4-Export für R2023b–R2024b über `print` mit A4-Papierformat (PLAN.md, Risiko 2), geprüft durch den GitHub-Lauf mit R2023b.
- MATLAB Online ist hier nicht prüfbar: Checkliste `docs/TEST_MATLAB_ONLINE.md`.
- Sehr lange Blätter (z. B. Protokoll mit 200 Schritten) werden stark verkleinert, bleiben aber eine Seite.
- Ordner `build/` (Probeskripte, Probebilder, PDFs) ist von Git ausgenommen.

## Offen

- Haltepunkt 2: Abschlussbericht, Frage nach Veröffentlichung und Pages.
- Phase 10: unabhängige Zweitprüfung.

## Befehle

    matlab -batch "r = runtests('tests'); disp(table(r))"
    cd web && npm test
    python3 web/tools/serve.py      # dann http://127.0.0.1:8742/web/
