# Änderungen / Modifications

## 0.4.0 – 16.12.2026

- **Zugang** / **accès** (Web): Die gehosteten Seiten (volle Fassung und Schülerfassung) fragen vor dem Start nach einem von Tom Bleyer erteilten Zugang – dasselbe Zugangs-Tor wie in der Werkbank Elektrotechnik, Software `digital`, eigene Ablage im Browser. Einladung per QR-Code (`?einladung=`), Anmeldename und Passwort (`?zugang=`), Passkey der Lehrkraft, Zugang beantragen. Lokal, mit `file://` und in der Stick-Fassung ist alles frei. Schalter `"aktiv"` in `config/zugang.json` (ausgeliefert mit `false`), Beschreibung in `docs/ZUGANG.md`. Les pages hébergées demandent un accès accordé par Tom Bleyer.
- **Lizenz** / **licence**: Alle Rechte vorbehalten – Nutzung nur mit Zugang (`LICENSE`, DE/FR). Stände bis 0.3.1 bleiben unter MIT bzw. CC BY-SA 4.0; `LICENSE-CONTENT.md` entfällt. Tous droits réservés – utilisation uniquement avec un accès.
- **Stick-Fassung** / **version sur clé USB**: `node web/tools/stick.mjs` baut `stick/Digital-Werkstatt.html` – eine Datei für den Doppelklick am Schul-PC, ohne Internet, Server, Installation und Anmeldung (alle Programmteile, Übungen, Beispiele und Sprachen eingebettet), dazu `stick/LIESMICH.txt`; `--ziel <Ordner>` kopiert nach `<Ordner>/Digital-Werkstatt/`. Browser-Prüfung `web/test/stick.check.mjs` (Chromium, Firefox, WebKit).
- Web: Dateien werden über `web/js/load.js` geladen (auf dem Stick aus der Seite selbst). Die Weiterleitung von GitHub Pages behält `?…` und `#…` (Einladungslinks auf die Startadresse).

## 0.3.1 – 12.12.2026

- **Querstrich auch im Eingabefeld** / **barre aussi dans le champ de saisie** (MATLAB und Web): Das Zeichen ¬ ist für Lernende nicht mehr zu sehen. Der Knopf mit dem Querstrich setzt NICHT über den Buchstaben vor der Schreibmarke oder über den markierten Teil; getipptes `!B`, `¬B`, `B'` oder `!(A ∨ B)` wird sofort zu B̅ bzw. A̅∨̅B̅. MATLAB-Eingabefelder mit Menlo (Mac) bzw. Consolas (Windows), damit der Strich über dem Buchstaben steht. Intern bleibt `¬`.
- Web, Schaltungs-Werkstatt: Die Bausteinnummer (B1, B2 …) steht wieder über dem Rahmen statt darauf.
- Lösungsblatt Typ G: Überschrift „Schaltfunktion“ statt „Deine Gleichung“; Arbeitsblätter zu eigenen Schaltungen im Export laufen wieder (fehlendes Feld `find`).

## 0.3.0 – 12.12.2026

- **NICHT als Querstrich** / **NON comme barre** (MATLAB und Web): Ā statt ¬A, ein Strich über der ganzen Klammer bei ¬(A ∧ B), gestapelte Striche bei doppelter Verneinung – in Gleichungen, Übungstexten, Tabellenköpfen, Schaltplan, Zeitablaufdiagramm, Arbeitsblättern (PDF und Druck) und TikZ (`\overline`). Getippt wird weiter `¬`, `!` oder `'`; Text mit Querstrich (A̅) wird ebenfalls verstanden. Vorschau in der Schreibweise des Unterrichts unter dem Eingabefeld.
- Neuer Übungstyp **G – Gleichung finden** / nouveau genre **G – trouver l’équation**: Das Zeitablaufdiagramm ist vorgegeben, die Lernenden schreiben die Verknüpfung. Kontrolle Schritt für Schritt mit dem Verlauf der eigenen Gleichung (Q*), Lösung als kürzeste passende Gleichung, Arbeitsblatt ohne Schaltplan. Neue Übungen 1.8, 2.9 und 2.10 (insgesamt 37).

## 0.2.0 – 12.12.2026

- Neuer Bereich **Schaltfunktion** / nouvelle zone **Fonction logique** (MATLAB und Web): Gleichung oder Wahrheitstabelle (mit × für beliebig) → Schaltung, Wahrheitstabelle, Normalform (DNF), vereinfachte Gleichung (Quine-McCluskey) und Zeitablaufdiagramm. Animation „Tabelle durchlaufen“: Zeile für Zeile, binär oder im Gray-Code, mit Pegeln im Schaltplan, wachsendem Diagramm und ⚡ bei jeder Änderung eines Ausgangs. Übergabe aus Werkstatt und Werkbank, Direktlink `#logic=` (Web).
- MATLAB und Web erzeugen dieselben Schaltungen; Referenzfälle in `shared/logic/reference.json`.
- MATLAB: Fehler „Unrecognized property 'Value' for class 'matlab.ui.control.Button'“ beim Wechsel der Eingangsart in der Werkbank behoben.
- Web: Direktlink auf eine Übung zeigt wieder die richtige Übung (nicht 1.1).
- MATLAB-App auch als Datei: Toolbox `DigitalWerkstatt.mltbx` und `DigitalWerkstatt.zip` in den GitHub-Versionen (`tools/packageApp.m`); Start in MATLAB Online auch mit `unzip(…)` in einer Zeile.
- Schülerfassung ohne MATLAB als eigenes öffentliches Repository (`web/tools/schuelerfassung.mjs`).

## 0.1.0 – 12.12.2026

Erste Fassung / Première version.

- Simulationskern mit Delta-Zyklen (MATLAB und JavaScript bitgleich, Referenzfälle R1–R6).
- MATLAB-App mit Werkbank, Schaltungs-Werkstatt, Übungen und Export; Einstellungen DE/FR, 0/1 oder L/H, Präsentationsmodus, automatische Sicherung.
- Web-Version ohne Installation (offline, keine Cookies, kein Tracking), Direktlinks auf Übungen und Druckblätter.
- 34 Übungen in 5 Stufen (DE/FR) mit automatischer Kontrolle.
- Druck und PDF: Protokoll, Arbeitsblatt, Lösung und Ergebnisblatt auf einer DIN-A4-Seite (zu lange Blätter werden bis zur halben Größe verkleinert).
- Nach der Zweitprüfung: Kopfzeile kürzt lange Titel, Web startet auch bei gesperrtem Browserspeicher, „Prüfen“ in MATLAB und Web gleich, Aufgabenfeld `locked` (4.5, 4.6), Schaltplan bei Zeichenaufgaben, bessere Musterverläufe 2.6, 5.1, 5.3, PDF-Ausgabe vor R2025a mit `print` (A4 exakt).
- Skript-Schnittstelle `dw.load`, `dw.run`, `dw.show`, `dw.table` mit Beispielen je Stufe (DE/FR).
- Tests (MATLAB und Node.js) und automatische Prüfung auf GitHub.
