# Status

Stand: 12.12.2026 · Haltepunkt 1 erreicht, Freigabe steht aus.

## Erledigt

- Arbeitsordner `~/Developer/digital-werkstatt` mit Git (lokal, noch kein GitHub-Repository).
- `shared/`: Referenzfälle R1–R6, Übungen 3.2 und 4.1 (DE/FR), Sprachdateien `de.json`/`fr.json`, `version.json`.
- Simulationskern `+dw/+sim` mit Bausteinregistrierung `+dw/+blocks` (UND, ODER, NICHT, RS-Flipflop, Vorwärts-/Rückwärtszähler).
- Zeitablaufdiagramm `dw.ui.TimingDiagram` (Stile screen, beamer, print; 0/1 und L/H; Bus-Spur dez/bin/hex; Flankenpfeile; Schraffur; Messcursor; leere Spuren für Arbeitsblätter).
- Schaltplan `dw.draw.schematic` mit IEC-Symbolen.
- PDF: `dw.export.protocol`, `dw.export.worksheet` (Aufgabe und Lösung); Muster in `docs/samples/`.
- Tests: 24 Tests grün (`matlab -batch "runtests('tests')"`): Referenzfälle, Reihenfolge-Unabhängigkeit, alle Bausteine und Parameter, Sprachdateien, Export, keine Toolbox.

## Abweichungen und Hinweise (keine stillen Abstriche)

- Negierte Eingänge sind intern eigene NICHT-Glieder (siehe PLAN.md, Frage 1).
- A4-Export für R2023b–R2024b nur über einen ungeprüften Behelf (PLAN.md, Risiko 2).
- Doku-Prüfung der UI-Bausteine steht noch aus (PLAN.md, Risiko 3).
- Leitungsführung im Schaltplan noch einfach, weicht Bausteinen nicht aus.
- Ordner `build/` (Probeskripte und Probebilder) ist von Git ausgenommen und kann gelöscht werden.

## Offen

Phasen 4–10 laut PLAN.md: App-Start `DigitalWerkstatt.m`, Werkbank, Schaltungs-Werkstatt, Übungsmodus mit vollständigem Katalog, Export-Dialog/CSV/PNG, Web-Version, Doku, CI, GitHub (privat), Checkliste MATLAB Online, Zweitprüfung.

## Nächste Schritte

1. Antworten auf die offenen Fragen in PLAN.md einarbeiten.
2. Phase 4: UI-Bausteine in der Doku prüfen, dann Werkbank bauen.

## Befehle

    matlab -batch "r = runtests('tests'); disp(table(r))"
    matlab -batch "addpath(pwd); dw.export.worksheet('shared/exercises/3.2_rs_priority.json', 'test.pdf')"
