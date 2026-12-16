# Digital-Werkstatt – Plan

Stand: 12.12.2026 · Version 0.1.0 · Haltepunkt 1 (Version 0.2.0 mit dem Bereich Schaltfunktion: siehe STATUS.md)

## 1. Werkzeuge (geprüft)

| Werkzeug | Befund |
|---|---|
| MATLAB | R2026b (26.2) unter `/Applications/MATLAB_R2026b.app`, Stapelbetrieb mit `matlab -batch` funktioniert |
| git | 2.54 |
| gh | 2.92, angemeldet |
| node | 24.21 (für `node --test`) |
| poppler | `pdfinfo`, `pdffonts`, `pdftoppm` für die PDF-Prüfung |

Nur R2026b ist installiert. Die Weichen für R2023b–R2024b sind eingebaut, aber lokal nicht prüfbar (siehe Risiken).

## 2. Architektur

```
DigitalWerkstatt.m        Start der App (setzt den Pfad)            – Phase 4
+dw/+sim                  Simulationskern ohne GUI
+dw/+blocks               je Bausteintyp eine Definition (Registrierung liest den Ordner)
+dw/+io                   Laden, Normalisieren, Speichern (JSON)
+dw/+ui                   TimingDiagram (ein Achsenobjekt), später Werkbank, Werkstatt, Übungen
+dw/+draw                 Schaltplan: Layout und IEC-Symbole
+dw/+export               Document (A4-Seiten), protocol, worksheet
+dw/+i18n                 Translator
shared/                   i18n, exercises, examples, reference, version.json – einzige Quelle für MATLAB und Web
config/dw-config.json     Schule, Logo, Akzentfarbe, Standardsprache
web/                      Web-Version (Phase 8), liest shared/ direkt
tests/                    matlab.unittest
docs/samples/             Muster-PDFs und Bilder
```

### Simulationskern

- `net = dw.sim.compile(circuit)` übersetzt die Schaltung in Indexlisten. Signale: zuerst die Eingänge, dann alle Bausteinausgänge.
- `state = dw.sim.reset(net)`, `[state, rec] = dw.sim.step(net, state, levels)` für den Live-Betrieb.
- `result = dw.sim.simulate(circuit, stimulus, nSteps)` für den Stapelbetrieb; liefert Matrix aller Signale, Zählerstände, Marken „instabil“ und „verboten“ sowie die geordneten Spuren für das Diagramm.
- Je Schritt: Eingänge übernehmen, dann Delta-Zyklen. In jedem Delta-Zyklus werden alle Bausteine aus den Werten des vorherigen Zyklus berechnet (keine Abhängigkeit von der Reihenfolge; der Test `orderIndependent` dreht die Bausteinliste um). Nach 200 Zyklen ohne Ruhe gilt der Schritt als instabil; schraffiert werden nur die Signale, die in den letzten 8 Zyklen noch gewechselt haben.
- Flanke: Vergleich des Takteingangs mit dem Wert, den der Baustein im vorherigen Delta-Zyklus gesehen hat; bei k = 0 keine Flanke.
- Ein Bausteintyp ist eine Datei in `+dw/+blocks` mit `type`, `category`, `symbol`, `params`, `pins`, `init`, `eval`. Neue Typen (NAND, XOR, D-Flipflop, Zeitglieder) brauchen nur eine weitere Datei – und das Gegenstück in JavaScript.

### Zeitablaufdiagramm

Klasse `dw.ui.TimingDiagram` auf einem einzigen Achsenobjekt (klassische Achse oder `uiaxes`). Die Achse rechnet in typografischen Punkten, dadurch sieht das Diagramm am Bildschirm und im PDF gleich aus. Alle Grafikobjekte entstehen einmal; `update` schreibt nur Daten des sichtbaren Ausschnitts hinein (die Geschwindigkeit hängt nicht von der Gesamtlänge ab). Klicks meldet `ClickedFcn(k, spur)`; Ziehen wird nirgends gebraucht. Stile: `screen`, `beamer`, `print` (schwarz-weiß).

### PDF

`dw.export.Document` baut jede Seite auf einer unsichtbaren klassischen Figur in A4 (Seitenachse in Millimetern), Text wird mit der echten Schrift vermessen und umbrochen, Tabellen sind gezeichnet. Ausgabe mit `exportgraphics(..., ContentType="vector", Append=true, Padding="figure")`. Geprüft mit `pdfinfo`/`pdffonts`: 595 × 842 pt, Helvetica eingebettet.

## 3. Dateiformat `digital-werkstatt/1`

```json
{
  "format": "digital-werkstatt/1",
  "title":   { "de": "…", "fr": "…" },
  "inputs":  [ { "id": "I1", "name": "S1", "type": "switch|pushbutton_no|pushbutton_nc|clock|const",
                 "period": 2, "high": 1, "value": 0, "x": 0, "y": 2 } ],
  "outputs": [ { "id": "Q1", "name": "K1", "x": 14, "y": 2 } ],
  "blocks":  [ { "id": "B1", "type": "and|or|not|rs|counter_up|counter_down", "x": 7, "y": 1,
                 "inputs": 2, "negated": [2],
                 "priority": "reset|set|none",
                 "bits": 4, "edge": "rising|falling", "start": 0, "modulo": 10, "threshold": 8 } ],
  "wires":   [ { "from": "I1", "to": "B1.1" }, { "from": "B1.Q", "to": "Q1" } ],
  "probes":  [ { "id": "M1", "name": "Zwischenwert", "source": "B1.Q" } ],
  "stimulus": { "I1": "0100011000" },
  "steps": 10
}
```

- Pins: Gatter `1…4` → `Q`; RS `S`, `R` → `Q`, `NQ`; Zähler `C`, `R` → `Q0…Q7`, optional `GE` (Zählerstand ≥ Schwelle). `"from": "B1"` ist die Kurzform für den ersten Ausgang.
- `stimulus` enthält den Signalpegel je Schritt (das, was im Diagramm steht). Der Eingangstyp bestimmt nur die Bedienung und den Ruhepegel (Öffner: 1). Hinter dem Ende der Zeichenkette: Schalter hält, Taster geht in Ruhe, Taktgeber läuft weiter.
- Taktgeber: `level(k) = mod(k, period) >= period − high` (beginnt mit 0).
- Übungsdatei `digital-werkstatt-exercise/1`: `id`, `level`, `type` (Z, W, B, F, D), `title`, `text`, `hints`, `practice` (je DE/FR), `circuit`, `stimulus`, `task`.

## 4. Phasen

| Phase | Inhalt | Stand |
|---|---|---|
| 1 | Erkundung, Plan | erledigt |
| 2 | Simulationskern, Referenztests R1–R6 | erledigt |
| 3 | Diagramm-Komponente, Muster-PDFs 3.2 und 4.1 | erledigt |
| – | **Haltepunkt 1** | freigegeben am 12.12.2026 (alle Vorschläge übernommen) |
| 4 | Werkbank | erledigt |
| 5 | Schaltungs-Werkstatt (Editor, kollisionsfreies Verlegen der Leitungen) | erledigt |
| 6 | Übungsmodus, Katalog (34 Übungen DE/FR) | erledigt |
| 7 | Export vollständig (Dialog, Logo, CSV, PNG, TikZ); jedes Blatt genau eine A4-Seite | erledigt |
| 8 | Web-Version: Kern, Referenztests, Oberfläche | erledigt |
| 9 | Doku DE/FR, CI, Repository privat auf GitHub | erledigt |
| – | **Haltepunkt 2** | freigegeben am 12.12.2026: öffentlich, Pages eingerichtet |
| 10 | Unabhängige Zweitprüfung | erledigt, Befunde behoben |

## 5. Risiken

1. **MATLAB Online** ist hier nicht prüfbar. Abgedeckt wird es durch Doku-Prüfung, CI auf `ubuntu-latest` (erst im öffentlichen Repository ohne Lizenz-Token) und die Checkliste `docs/TEST_MATLAB_ONLINE.md` (Phase 9).
2. **R2023b–R2024b:** `exportgraphics` kennt `Padding` erst seit R2025a und erzeugte unter R2023b 591 statt 595 pt Breite (GitHub-Lauf vom 12.12.2026). Darum schreiben ältere Releases einseitige Dokumente mit `print` und festem A4-Papierformat; die Seitengröße prüft der Test auf GitHub mit R2023b.
3. **Doku-Prüfung unvollständig:** Belegt sind exportgraphics (R2020a, vektorielle PDFs mit eingebetteten Schriften, `Padding`/`Width`/`Height` seit R2025a), theme (R2025a), isMATLABReleaseOlderThan (R2020b), uifigure (R2016a), requiredFilesAndProducts (R2014a), readlines/writelines, dictionary, matlab.uitest.TestCase (R2018a), die Actions `setup-matlab@v3` und `run-tests@v3`, das Link-Format „Open in MATLAB Online“. Für die einzelnen UI-Bausteine (uigridlayout, uiswitch, uilamp, uitable-Stile …) steht die Prüfung zu Beginn von Phase 4 an.
4. **Schriften:** Es wird keine Schrift gesetzt; MATLAB nimmt seine Standardschrift (hier Helvetica). Unter Linux kann die Laufweite leicht abweichen; der Umbruch misst deshalb mit der echten Schrift.
5. **Leitungsführung:** Der Schaltplan verlegt bisher einfach (Kanal je Quelle, Rückführungen unten herum). Für den Editor in Phase 5 kommt eine Verlegung, die Bausteinen ausweicht.
6. **Dauer des PDF-Exports:** etwa 2–4 s je Seite (Figur aufbauen und vektoriell schreiben).

## 6. Fragen zu Haltepunkt 1 (entschieden)

Antwort vom 12.12.2026: Freigabe, weiter ohne Rückfragen. Damit gelten alle Vorschläge unten so, wie sie umgesetzt sind: negierte Eingänge als eigene NICHT-Glieder; verdeckte Testverläufe ohne gleichzeitige Wechsel; R setzt auf den Startwert; Stimulus = Signalpegel; Vorrang mit „1“ am dominanten Eingang (IEC); Lösungsblatt ohne Aufgabentext; Lizenz MIT bzw. CC BY-SA 4.0; Glossar wie angegeben; Schule und Logo bleiben leer und werden in `config/dw-config.json` eingetragen.

Nachtrag 12.12.2026: Jedes Druckblatt (Arbeitsblatt, Lösung, Protokoll, Ergebnis) passt auf genau eine DIN-A4-Seite im Hochformat; zu lange Blätter werden gleichmäßig verkleinert.

1. **Modell, negierte Eingänge.** Mit dem Modell wörtlich nach Abschnitt 4 wird R3 (Selbsthaltung) im Schritt 7 „instabil“, wenn ¬R als negierter Eingang des UND-Glieds gezeichnet ist: S und R fallen gleichzeitig, ODER und UND tauschen dann endlos ihre Werte. Mit eigenem NICHT-Glied tritt das nicht auf. Vorschlag (umgesetzt): Ein negierter Eingang ist intern ein eigenes NICHT-Glied mit eigenem Delta-Zyklus. Beide Zeichenweisen verhalten sich dann gleich, R1–R6 bestehen, das Modell bleibt deterministisch und von der Reihenfolge unabhängig.
2. **Echte Wettläufe bleiben sichtbar.** Beispiel 3.4 „Ein dominant“ Q = S1 ∨ (Q ∧ ¬S0): Werden S1 und S0 im selben Schritt von 1 auf 0 losgelassen, fällt Q ab (der Haltepfad ist zwei Glieder lang) – anders als beim setzdominanten Flipflop-Baustein. Das ist physikalisch richtig. Im Schrittmodus (eine Änderung je Schritt) tritt es nicht auf. Sollen die verdeckten Testverläufe der Bau-Übungen gleichzeitige Wechsel vermeiden? (Vorschlag: ja.)
3. **Zähler-Rücksetzen:** R setzt auf den Startwert (bei Startwert 0 also auf 0). Oder soll R immer auf 0 setzen?
4. **Stimulus = Signalpegel:** Bei einem Öffner steht im Diagramm in Ruhe 1, der Tastendruck ist ein 0-Impuls. Einverstanden?
5. **RS-Symbol:** Der Vorrang ist nach IEC mit „1“ am dominanten Eingang gekennzeichnet (R1 bzw. S1). Gewünscht, oder lieber ausgeschrieben?
6. **Lösungsblatt:** enthält Schaltplan, Lösung und Erläuterung, aber nicht den Aufgabentext. Gewünscht?
7. **Lizenz:** Code MIT, Übungen und Texte CC BY-SA 4.0 – bitte bestätigen. *Geändert am 16.12.2026 (Version 0.4.0): Alle Rechte vorbehalten, Nutzung nur mit einem erteilten Zugang (`LICENSE`, `docs/ZUGANG.md`).*
8. **Glossar** aus Abschnitt 11 – bitte bestätigen. Zusätzlich verwendet: Protokoll – compte rendu; Schaltplan – logigramme; Praxisbezug – lien avec la pratique; Bausteinliste – liste des blocs.
9. **Schule und Logo** für `config/dw-config.json` (bisher leer).
