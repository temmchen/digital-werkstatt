# Digital-Werkstatt – Lehrerhandbuch

Dieses Handbuch richtet sich an Lehrkräfte, die die Digital-Werkstatt im Unterricht der Digitaltechnik einsetzen (Lycée technique). Für Schülerinnen und Schüler gibt es das [Schülerheft](Schuelerheft.md). Das Simulationsmodell steht in [Simulationsmodell.md](Simulationsmodell.md), die Dateiformate stehen in [Dateiformat.md](Dateiformat.md).

> **Hinweis zur Marke:** Die Digital-Werkstatt ist kein Produkt von Siemens und steht in keiner Verbindung zu Siemens. Begriffe wie LOGO! werden nicht verwendet. Die Bausteine heißen UND, ODER, NICHT, RS-Flipflop, Vorwärtszähler und Rückwärtszähler; ihre Schaltzeichen folgen der Normung der IEC (*International Electrotechnical Commission*).

## Inhalt

1. [Überblick](#1-überblick)
2. [Einsatz im Unterricht](#2-einsatz-im-unterricht)
3. [MATLAB und MATLAB Online](#3-matlab-und-matlab-online)
4. [Die Web-Version](#4-die-web-version)
5. [Einstellungen](#5-einstellungen)
6. [Datenschutz](#6-datenschutz)
7. [Eigene Übungen anlegen](#7-eigene-übungen-anlegen)
8. [Die Skript-Schnittstelle](#8-die-skript-schnittstelle)
9. [Übersicht der 37 Übungen](#9-übersicht-der-37-übungen)
10. [Tests und Lizenz](#10-tests-und-lizenz)

---

## 1. Überblick

Die Digital-Werkstatt ist ein Lernprogramm für Schaltungen mit UND, ODER, NICHT, RS-Flipflop (Speicherbaustein mit den Eingängen S = Setzen und R = Rücksetzen) und Zählern. Es gibt sie in zwei Fassungen mit demselben Inhalt:

| Fassung | Start | Besonderheit |
|---|---|---|
| **MATLAB-App** | Befehl `DigitalWerkstatt` | PDF-Dateien werden direkt geschrieben. Läuft auch in MATLAB Online. |
| **Web-Version** | Datei `web/index.html` über einen Webserver | Ohne Installation, ohne Anmeldung, offline nutzbar. PDF über den Druckdialog des Browsers. |

Beide Fassungen lesen dieselben Dateien im Ordner `shared/` (Übungen, Beispiele, Sprachtexte, Referenzfälle). Die Simulation rechnet in beiden Fassungen bitgleich (siehe [Simulationsmodell](Simulationsmodell.md)).

Das Programm hat fünf Bereiche (Reiter):

| Bereich | Zweck |
|---|---|
| **Werkbank** | Einen einzelnen Baustein untersuchen: Parameter, Schaltzeichen, Tabelle, Zeitablaufdiagramm. |
| **Schaltfunktion** | Aus einer Gleichung oder Wahrheitstabelle die Schaltung, die Normalform (DNF, disjunktive Normalform), die vereinfachte Gleichung und das Zeitablaufdiagramm erzeugen; die Tabelle Zeile für Zeile als Animation durchlaufen. |
| **Schaltungs-Werkstatt** | Eigene Schaltungen als Funktionsplan zeichnen, prüfen und simulieren. |
| **Übungen** | 37 Aufgaben in 5 Stufen mit automatischer Kontrolle, Tipps und Arbeitsblättern. |
| **Export** | Protokoll, Arbeitsblatt, Lösung, Diagramm (PDF, PNG bzw. SVG), Rohdaten (CSV), TikZ und Schaltung (JSON). |

Sprachen: Deutsch und Französisch. Die Umschaltung wirkt sofort auf Oberfläche, Übungstexte und PDF-Dateien.

---

## 2. Einsatz im Unterricht

### Beamer und Präsentationsmodus

- Mit der Taste **Präsentation** in der Kopfzeile werden Schrift und Bedienelemente größer, und das Zeitablaufdiagramm wechselt in einen Stil mit kräftigeren Linien für den Beamer (Projektor). Ein zweiter Klick schaltet zurück.
- Die **Werkbank** eignet sich zum Einführen eines Bausteins vor der Klasse: Baustein wählen, Parameter einstellen, Eingänge klicken. Jeder Klick ist ein Schritt, das Diagramm wächst mit, und in der Tabelle zeigt ein Pfeil die gültige Zeile.
- Wählen Sie die Betriebsart **Plan**, wenn Sie einen Eingangsverlauf vorab festlegen möchten: Sie klicken im Diagramm in die Spuren der Eingänge, die Ausgänge werden für den ganzen Verlauf neu berechnet. So können Sie die Klasse zuerst den Ausgang schätzen lassen.
- Mit der Betriebsart **Lauf** laufen die Schritte von selbst (0,2 s bis 2 s je Schritt). Der Lauf hält nach 2 Minuten ohne Bedienung an.
- Der **Cursor** (Klick auf einen Schritt im Diagramm) lässt Schaltplan, Lampen und Tabelle den Zustand in diesem Schritt zeigen. Das ist hilfreich, um einen Moment gemeinsam zu besprechen.
- Pegel lassen sich mit der Auswahl **Pegel** als `0 / 1` oder `L / H` anzeigen. Die Wahl gilt auch für alle PDF-Dateien.

### Arbeitsblätter und Lösungen drucken

**Zu einer Übung** (Bereich Übungen, Taste oben rechts neben den Kontrollen):

- `Arbeitsblatt (PDF)`: Aufgabentext, Schaltplan bzw. Wahrheitstabelle bzw. leere Spuren zum Einzeichnen, Praxisbezug. Bei einer Bauaufgabe zeigt das Blatt nur die vorgegebenen Ein- und Ausgänge. Bei einer Fehlersuche zeigt es die fehlerhafte Schaltung.
- `Lösung (PDF)`: Schaltplan, ausgefüllte Tabelle, ausgefülltes Diagramm, Erläuterung (die Tipps der Übung) und Praxisbezug. Das Lösungsblatt enthält weder den Aufgabentext noch die Felder für Name, Klasse und Datum.
- `Mein Ergebnis (PDF)`: zeigt die Eintragungen einer Schülerin oder eines Schülers mit den Punkten; falsche Schritte sind schraffiert.

**Zu einer eigenen Schaltung** (Bereich Export, Quelle `Schaltung aus der Werkstatt`): `Arbeitsblatt (PDF)` und `Lösung (PDF)` erzeugen aus beliebigen Schaltungen ein Blatt. Alle Ausgänge sind zu zeichnen, ein Zähler zum Eintragen der Zählerstände, und bei Schaltungen ohne Speicher gibt es zusätzlich eine leere Wahrheitstabelle. Die Verläufe stammen aus der letzten Simulation in der Werkstatt. Damit können Sie eigene Aufgaben in wenigen Minuten erstellen: Schaltung in der Werkstatt zeichnen, simulieren und die Eingangsverläufe festlegen (Betriebsart Plan), dann im Bereich Export das Blatt erzeugen.

**Jedes Blatt ist genau eine DIN-A4-Seite** (Hochformat). Ist der Inhalt länger, wird das ganze Blatt gleichmäßig verkleinert (Text, Schaltplan und Diagramm zusammen). Bei sehr langen Eingangsverläufen werden die Blätter dadurch klein, höchstens bis auf die halbe Größe; nur sehr große eigene Schaltungen (etwa 6 Eingänge mit 64 Tabellenzeilen) gehen dann auf eine zweite Seite. Alle 37 Übungen passen auf eine Seite. Halten Sie die Verläufe daher möglichst bei etwa 16 bis 32 Schritten.

Das Protokoll (`Protokoll (PDF)`) enthält den Schaltplan, die Bausteinliste, bei Schaltungen ohne Speicher die Schaltfunktion und die Wahrheitstabelle, das Zeitablaufdiagramm und fünf freie Zeilen für Beobachtungen.

### Direktlinks an die Klasse verteilen (Web-Version)

Die Web-Version öffnet auf Wunsch gleich eine bestimmte Übung. Hängen Sie an die Adresse an:

| Anhang | Wirkung |
|---|---|
| `#workbench`, `#workshop`, `#exercises`, `#export` | öffnet den Bereich |
| `#exercise=3.2` | öffnet Übung 3.2 |
| `#worksheet=3.2` | öffnet den Druckdialog mit dem Arbeitsblatt zu Übung 3.2 |
| `#solution=3.2` | öffnet den Druckdialog mit der Lösung zu Übung 3.2 |
| `?lang=fr` (vor dem `#`) | Französisch statt Deutsch |

Beispiel: `https://temmchen.github.io/digital-werkstatt/web/?lang=fr#exercise=3.2` öffnet die Übung 3.2 auf Französisch. Das ist die Adresse nach der Veröffentlichung auf GitHub Pages; liegt die Seite anderswo, ändert sich der Teil vor `/web/` (Abschnitt 4).

Wenn Sie den Link `#worksheet=…` oder `#solution=…` verteilen, öffnet sich bei den Empfängern sofort der Druckdialog ihres Browsers. Sie wählen dort **Als PDF sichern**.

### Vorschlag für den Ablauf

| Stufe | Inhalt | Methoden |
|---|---|---|
| 1 Grundglieder | UND, ODER, NICHT, Wahrheitstabelle, einfache Steuerungen | Werkbank an der Wand vorführen (1.1), Verläufe zeichnen (1.2 bis 1.4), Tabelle ausfüllen (1.5), zwei Bauaufgaben (1.6, 1.7) |
| 2 Verknüpfungen | NAND, NOR, Schaltfunktionen, De Morgan, Halbaddierer, Fehlersuche | Verläufe zeichnen (2.1, 2.2, 2.4; bei 2.2 dazu die Tabelle), Bauen (2.3, 2.5 bis 2.7), Fehlersuche (2.8) |
| 3 Speicher | RS-Flipflop, Vorrang, Selbsthaltung | Verläufe zeichnen (3.1, 3.2), Flipflop und Selbsthaltung aus Gattern bauen (3.3, 3.4), Anwendungen (3.5 bis 3.7) |
| 4 Zähler | Vorwärts-/Rückwärtszähler, Flanken, Modulo | Verläufe und Zählerstände eintragen (4.1 bis 4.4), Zähler bauen (4.5 bis 4.8) |
| 5 Anwendungen | Förderband, Füllstand, Tor, freie Aufgabe | Bauaufgaben (5.1 bis 5.3), Projekt mit Protokoll (5.4) |

Die Reihenfolge ist ein Vorschlag. Jede Übung lässt sich einzeln aufrufen.

### Schaltfunktionen: Gleichung, Tabelle und Animation

Der Bereich **Schaltfunktion** verbindet die drei Darstellungen einer kombinatorischen Schaltung: Gleichung, Wahrheitstabelle und Schaltung, dazu das Zeitablaufdiagramm.

- **Gleichung → Tabelle, Schaltung, Diagramm:** z. B. Q = A ∧ B̅ ∨ C. Erlaubt sind auch `& | ! * + '` und die Wörter UND/ODER/NICHT/XOR (französisch ET/OU/NON). Mehrere Ausgänge: eine Gleichung je Zeile. Höchstens 6 Eingänge.
- **Tabelle → Gleichung, Schaltung, Diagramm:** 1 bis 5 Eingänge, 1 bis 3 Ausgänge; Ausgangswerte 0, 1 oder × (beliebig). Die Schaltung entsteht wahlweise aus der vereinfachten Gleichung (Verfahren nach Quine und McCluskey, kleinste Zahl von Termen, dann von Variablen) oder aus der Normalform (DNF).
- **Animation:** `▶ Abspielen` läuft Zeile für Zeile durch die Tabelle. Tabelle, Schaltplan (Pegel in Farbe) und Diagramm zeigen dieselbe Zeile; ein Satz nennt die geänderten Eingänge und Ausgänge, `⚡` markiert eine Änderung am Ausgang. Mit der Reihenfolge **Gray-Code** ändert sich je Schritt nur ein Eingang – gut, um Ursache und Wirkung zu besprechen.
- Aus der Werkstatt (`Als Schaltfunktion`) und der Werkbank (`Tabelle durchlaufen`) kommt die aktuelle Schaltung direkt in diesen Bereich; `In der Werkstatt öffnen` geht den umgekehrten Weg.
- Direktlink in der Web-Version: `#logic=` und die Gleichung, z. B. `…/web/#logic=S%20%3D%20A%20%E2%8A%95%20B%3B%20C%20%3D%20A%20%E2%88%A7%20B` (Halbaddierer).

- **Schreibweise:** NICHT erscheint überall als Querstrich über dem Buchstaben oder über der ganzen Klammer (B̄, Ā ∧ B̄ mit einem Strich über der Klammer) – in Gleichungen, Tabellenköpfen, Schaltplan, Zeitablaufdiagramm, Arbeitsblättern und TikZ-Ausgabe (`\overline`). Auch im Eingabefeld steht der Querstrich: Der Knopf mit dem Querstrich setzt ihn über den Buchstaben vor der Schreibmarke oder über den markierten Teil; getipptes `!B`, `¬B`, `B'` oder `!(A ∨ B)` wird sofort umgewandelt. Intern (Dateien, JSON, Tests) bleibt `¬`.
- **Übungen vom Typ G (Gleichung finden):** Das Zeitablaufdiagramm ist ganz vorgegeben, die Schaltung bleibt verborgen (auch auf dem Arbeitsblatt). Die Lernenden lesen die Wahrheitstabelle aus dem Diagramm ab und schreiben die Gleichung. Die Kontrolle rechnet die Gleichung in jedem Schritt nach; jede passende Gleichung zählt, nicht nur die Musterlösung. Die Spur Q\* zeigt den Verlauf der eigenen Gleichung, falsche Schritte sind schraffiert. Kommen nicht alle Eingangskombinationen im Diagramm vor, sind die fehlenden frei (×); die Musterlösung nutzt sie zur Vereinfachung. Eigene Aufgaben dieser Art: in der Übungsdatei `"task": { "find": ["Q1"] }` (siehe Dateiformat).

Unterrichtsideen: eine Gleichung vorgeben und die Tabelle vorhersagen lassen, dann mit der Animation kontrollieren; eine Tabelle mit × eintragen und vergleichen, wie kurz die vereinfachte Gleichung gegenüber der Normalform wird; De Morgan prüfen, indem zwei Gleichungen als Q1 und Q2 eingegeben werden und die Ausgänge in jeder Zeile gleich sind.

### Selbstkontrolle und Leistungsnachweis

- Die Schülerinnen und Schüler kontrollieren sich selbst: `Kontrolle` markiert falsche Schritte und nennt die Punkte; `Tipp` zeigt die Hinweise nacheinander; `Lösung zeigen` trägt die Lösung ein.
- Die Punkte gelten nur, solange das Programm geöffnet ist. Das Programm speichert keine Ergebnisse. Wer ein Ergebnis abgeben soll, erzeugt `Mein Ergebnis (PDF)` und trägt vorher im Bereich Export Schule, Klasse und Namen ein.
- Eine Note oder eine Bewertung berechnet das Programm nicht.

---

## 3. MATLAB und MATLAB Online

### Voraussetzungen

- MATLAB; **keine Zusatzprodukte (Toolboxen)** nötig. Ein Test prüft das.
- Entwickelt und geprüft wurde die App mit MATLAB R2026b. Für ältere Versionen ab R2023b sind Behelfe eingebaut, die aber nicht geprüft sind.

### Lokal starten

1. Öffnen Sie MATLAB und wechseln Sie in den Ordner der Digital-Werkstatt (der Ordner mit der Datei `DigitalWerkstatt.m`).
2. Geben Sie im Befehlsfenster ein: `DigitalWerkstatt`
3. Die Funktion setzt den Suchpfad selbst. Es öffnet sich ein Fenster mit den fünf Bereichen.

Weitere Aufrufe:

```matlab
app = DigitalWerkstatt;                          % liefert das App-Objekt
DigitalWerkstatt('Language', 'fr')               % Start auf Französisch
DigitalWerkstatt('Visible', false)               % Fenster zunächst unsichtbar (für Tests)
DigitalWerkstatt('DataFolder', pwd)              % Ordner für Einstellungen und Sicherung
```

### Als Datei: Toolbox oder ZIP

Ohne Git und ohne Repository geht es mit einer der beiden Dateien der neuesten [Version](https://github.com/temmchen/digital-werkstatt/releases) (nur die MATLAB-App, ohne Web-Version und Tests):

| Datei | So geht es |
|---|---|
| [`DigitalWerkstatt.mltbx`](https://github.com/temmchen/digital-werkstatt/releases/latest/download/DigitalWerkstatt.mltbx) (Toolbox) | Doppelklick bzw. in MATLAB öffnen → MATLAB installiert sie als Add-On (Verwaltung unter **Add-Ons**). Danach in jedem Ordner `DigitalWerkstatt`. Gut für die Rechner im Fachraum. |
| [`DigitalWerkstatt.zip`](https://github.com/temmchen/digital-werkstatt/releases/latest/download/DigitalWerkstatt.zip) (Ordner) | Entpacken, in den Ordner wechseln, `DigitalWerkstatt`. Nichts wird installiert. |

In MATLAB und in MATLAB Online lädt diese eine Zeile die neueste Fassung und startet sie:

```matlab
unzip('https://github.com/temmchen/digital-werkstatt/releases/latest/download/DigitalWerkstatt.zip'); cd DigitalWerkstatt; DigitalWerkstatt
```

In MATLAB Online kann man die Datei `DigitalWerkstatt.mltbx` auch in den Dateibereich hochladen und dort mit Doppelklick installieren.

### MATLAB Online

MATLAB Online ist MATLAB im Browser. Sie brauchen ein MathWorks-Konto mit Zugang zu MATLAB Online.

1. Öffnen Sie das Repository der Digital-Werkstatt in MATLAB Online. Im README des Repositorys steht dafür der Link **Open in MATLAB Online**.
2. Warten Sie, bis der Ordner im Dateibereich links angezeigt wird. Wechseln Sie in diesen Ordner (er ist der aktuelle Ordner).
3. Geben Sie im Befehlsfenster `DigitalWerkstatt` ein. Die App öffnet sich in einem eigenen Fensterbereich im Browser.
4. Beim Export (PDF, CSV, PNG, TikZ, JSON) werden die Dateien in den Ordner `DigitalWerkstatt-Export` im aktuellen Ordner geschrieben. Sie sehen sie links im Dateibereich. Mit Rechtsklick und **Herunterladen** holen Sie sie auf Ihr Gerät. Das Programm zeigt diesen Hinweis nach jedem Export an.
5. Beachten Sie, dass MATLAB Online nach einer Zeit ohne Aktivität die Sitzung beenden kann. Laden Sie wichtige Dateien daher herunter.

Eine Checkliste für den Test in MATLAB Online steht in [`docs/TEST_MATLAB_ONLINE.md`](../TEST_MATLAB_ONLINE.md).

### Bedienungshinweise für MATLAB

- Die Schaltungs-Werkstatt sichert die aktuelle Schaltung laufend in einer Datei im MATLAB-Einstellungsordner und öffnet sie beim nächsten Start wieder.
- Beim `Laden …` und `Speichern …` in der Werkstatt öffnet sich der Dateidialog von MATLAB. Die Dateien haben die Endung `.json`.

---

## 4. Die Web-Version

### Eigenschaften

- Läuft in jedem aktuellen Browser, ohne Installation und ohne Anmeldung.
- Nach dem Laden braucht sie kein Netz mehr. Die Seite lädt nur Dateien aus dem eigenen Ordner, keine Schriften oder Skripte von anderen Servern.
- Keine Cookies, kein Tracking, keine Zählpixel.
- Sie hat keinen Build-Schritt und keine Abhängigkeiten.

### Lokal starten (Webserver nötig)

Die Seite lädt Dateien aus dem Ordner `shared/` und `config/`. Aus Sicherheitsgründen erlaubt der Browser das nicht, wenn Sie `web/index.html` einfach per Doppelklick öffnen. Es muss ein Webserver laufen. Der mitgelieferte Server braucht Python 3:

1. Öffnen Sie ein Terminal im Ordner der Digital-Werkstatt.
2. Geben Sie ein: `python3 web/tools/serve.py`
3. Öffnen Sie im Browser: `http://127.0.0.1:8742/web/`

Einen anderen Anschluss (Port) wählen Sie mit `python3 web/tools/serve.py 8080`. Der Server hört nur auf dem eigenen Rechner (`127.0.0.1`) und merkt sich keine Seiten zwischen (so sehen Sie jede Änderung sofort).

### Veröffentlichen mit GitHub Pages

Das Repository enthält den Workflow `Pages` (`.github/workflows/pages.yml`). Er stellt die Web-Version bereit:

1. Das Repository muss öffentlich sein, und in den Einstellungen des Repositorys muss unter *Pages* als Quelle **GitHub Actions** gewählt sein.
2. Starten Sie den Workflow von Hand: *Actions › Pages › Run workflow*.
3. Der Workflow kopiert die Ordner `web`, `shared` und `config` in eine Seite (ohne Tests und Werkzeuge) und stellt sie bereit. Die Startseite der Veröffentlichung leitet automatisch auf `web/` weiter.
4. Die Adresse zeigt GitHub im Lauf des Workflows an. Die Direktlinks aus Abschnitt 2 hängen Sie an `https://temmchen.github.io/digital-werkstatt/web/` an.

Wenn Sie die Seite auf einem anderen Webserver bereitstellen wollen: Die drei Ordner `web`, `shared` und `config` müssen nebeneinander liegen, so wie im Repository.

### Unterschiede zur MATLAB-App

| Thema | MATLAB | Web |
|---|---|---|
| PDF | Datei wird direkt geschrieben | Druckdialog des Browsers, Auswahl **Als PDF sichern**, Papierformat A4 |
| Diagramm als Datei | PDF und PNG | SVG und PNG |
| Schaltung laden/speichern | Dateidialog | Dateiauswahl / Download |
| Einstellungen | Datei im MATLAB-Einstellungsordner | Speicher des Browsers (`localStorage`) |
| `config/dw-config.json` | Schule, Logo, Akzentfarbe, Standardsprache | nur das Feld `school` |

---

## 5. Einstellungen

### In der Kopfzeile

| Einstellung | Auswahl | Hinweis |
|---|---|---|
| Sprache | Deutsch, Français | wird gemerkt |
| Pegel | `0 / 1`, `L / H` | wird gemerkt; gilt auch für die PDF-Dateien |
| Präsentation | ein / aus | wird nicht gemerkt (jeder Start beginnt in normaler Größe) |
| Hilfe | – | kurzer Hilfetext zum aktuellen Bereich |

Beim Start gilt die Sprache aus der gemerkten Wahl, sonst aus `defaultLanguage` in `config/dw-config.json` (MATLAB), sonst Deutsch. In der Web-Version legt `?lang=fr` die Sprache beim Aufruf fest.

### Die Konfigurationsdatei `config/dw-config.json`

```json
{
  "school": "",
  "logo": "",
  "accentColor": "#8E1B6B",
  "defaultLanguage": "de"
}
```

| Feld | Bedeutung |
|---|---|
| `school` | Name der Schule. Steht oben rechts auf jedem PDF. Ein Eintrag im Feld `Schule` im Bereich Export hat Vorrang (nur MATLAB). |
| `logo` | Pfad zu einer Bilddatei, relativ zum Ordner der Digital-Werkstatt. Wird links neben dem Schulnamen auf die PDF-Dateien der MATLAB-App gesetzt, wenn die Datei existiert. |
| `accentColor` | Farbe für Überschriften und Hervorhebungen in der MATLAB-App, als `#RRGGBB`. |
| `defaultLanguage` | `de` oder `fr` (MATLAB). |

### Automatische Sicherung

- Die **Schaltungs-Werkstatt** sichert nach jeder Änderung die aktuelle Schaltung und stellt sie beim nächsten Start wieder her. Das gilt nicht, solange Sie eine Übung bearbeiten.
- MATLAB: Dateien `DigitalWerkstatt-autosave.json` und `DigitalWerkstatt-settings.json` im MATLAB-Einstellungsordner (`prefdir`), bzw. im Ordner, den Sie mit `'DataFolder'` angeben.
- Web: Schlüssel `digital-werkstatt.autosave` und `digital-werkstatt.settings` im `localStorage` des Browsers.

### Exportordner

Im Bereich Export legt das Feld **Ordner** fest, wohin die MATLAB-App schreibt. Voreinstellung: `DigitalWerkstatt-Export` im aktuellen MATLAB-Ordner. Der Ordner wird bei Bedarf angelegt. Dateinamen haben die Form `<Art>_<Titel>_<Datum>.<Endung>`, bei Arbeitsblättern aus dem Bereich Übungen `<Art>_<Übung>_<Datum>.pdf`, zum Beispiel `worksheet_3-2_2026-12-12.pdf`.

---

## 6. Datenschutz

Die Digital-Werkstatt speichert **keine Daten über Schülerinnen und Schüler**.

| Angabe | Wird gespeichert? |
|---|---|
| Name (Feld im Bereich Export) | **Nein.** Er steht nur auf dem Ausdruck. Er bleibt im Arbeitsspeicher, solange das Programm offen ist, und wird nie in eine Datei oder den Speicher des Browsers geschrieben. |
| Eintragungen in Übungen, Punkte, Tipps | **Nein.** Sie gelten nur, solange das Programm geöffnet ist. |
| Schule und Klasse (Felder im Bereich Export) | Ja, zusammen mit Sprache und Pegel, damit Sie sie nicht jedes Mal neu eingeben müssen. |
| Die zuletzt bearbeitete Schaltung der Werkstatt | Ja (automatische Sicherung, siehe oben). Sie enthält nur die Schaltung. |

Hinweise:

- Die Web-Version arbeitet ohne Cookies und ohne Tracking. Sie sendet keine Daten an andere Server; sie lädt nur Dateien von dem Server, von dem die Seite selbst kommt.
- Auf **gemeinsam genutzten Rechnern** bleiben Schule und Klasse sowie die letzte Schaltung für die nächste Person sichtbar. In der Web-Version löschen Sie sie über die Browser-Funktion „Website-Daten löschen“. In MATLAB löschen Sie die beiden Dateien im Einstellungsordner.
- Ausdrucke und PDF-Dateien enthalten den Namen, den die Schülerin oder der Schüler eingegeben hat. Diese Dateien liegen im Exportordner bzw. im Download-Ordner des Browsers und gehören zur Verantwortung der jeweiligen Person.

---

## 7. Eigene Übungen anlegen

Eine Übung ist eine JSON-Datei (JSON steht für *JavaScript Object Notation*, ein einfaches Textformat) im Ordner `shared/exercises/`. Beide Fassungen lesen sie. Die Beschreibung des Formats finden Sie in [Dateiformat.md](Dateiformat.md). Hier die wichtigsten Schritte.

### Felder

| Feld | Bedeutung |
|---|---|
| `format` | immer `"digital-werkstatt-exercise/1"` |
| `id` | Nummer der Übung als `"Stufe.Nummer"`, zum Beispiel `"1.8"` |
| `level` | Stufe 1 bis 5 |
| `type` | `"Z"` Verläufe zeichnen, `"W"` Wahrheitstabelle, `"B"` Schaltung bauen, `"F"` Fehler finden, `"D"` Vorführung oder freie Aufgabe |
| `title`, `text`, `practice` | Texte je Sprache: `{ "de": "…", "fr": "…" }` |
| `hints` | Tipps je Sprache als Liste: `{ "de": ["…", "…"], "fr": ["…", "…"] }` |
| `circuit` | die **Musterschaltung** im Format `digital-werkstatt/1` |
| `stimulus` | Eingangsverläufe der Musterschaltung (eine Zeichenkette aus `0` und `1` je Eingang, ein Zeichen je Schritt) |
| `task` | was die Schülerinnen und Schüler tun (siehe unten) |

Felder von `task`:

| Feld | Bedeutung |
|---|---|
| `draw` | Liste von Ausgangs-Kennungen (`"Q1"`), deren Verlauf gezeichnet wird |
| `counters` | Liste von Zähler-Kennungen (`"B1"`), deren Zählerstände eingetragen werden |
| `table` | `true`: Wahrheitstabelle ausfüllen (nur für Schaltungen ohne Speicher, bis 6 Eingänge) |
| `build` | `true`: Schaltung nach der Musterschaltung bauen |
| `blocks` | Liste der erlaubten Bausteine bei Bauaufgaben: `"and"`, `"or"`, `"not"`, `"rs"`, `"counter_up"`, `"counter_down"` |
| `test` | verdeckter Testverlauf für Bauaufgaben mit Speicher oder Zähler (wie `stimulus`) |
| `faulty` | Schaltung mit einem Fehler (Fehlersuche); die Musterschaltung steht in `circuit` |
| `free` | `true`: freie Aufgabe ohne Kontrolle |

Die **Lösung** steht nie in der Datei. Das Programm berechnet sie immer durch Simulation der Musterschaltung. Bauaufgaben ohne Speicher werden gegen **alle** Kombinationen der Eingänge geprüft; bei Speichern und Zählern gilt der Testverlauf `task.test` (ohne ihn der `stimulus`).

### Ein vollständiges Kurzbeispiel

Die folgende Aufgabe 1.8 verlangt, den Verlauf von Q = A ∨ ¬B zu zeichnen. Speichern Sie sie als `shared/exercises/1.8_or_not.json`.

```json
{
  "format": "digital-werkstatt-exercise/1",
  "id": "1.8",
  "level": 1,
  "type": "Z",
  "title": { "de": "ODER mit negiertem Eingang", "fr": "OU avec une entrée inversée" },
  "text": {
    "de": "Die Schaltung bildet Q = A ∨ ¬B. Zeichne den Verlauf von Q.",
    "fr": "Le circuit réalise Q = A ∨ ¬B. Trace le chronogramme de Q."
  },
  "hints": {
    "de": [ "Berechne zuerst ¬B für jeden Schritt.",
            "Q ist 1, sobald A = 1 ist oder ¬B = 1 ist." ],
    "fr": [ "Calcule d’abord ¬B pour chaque pas.",
            "Q vaut 1 dès que A = 1 ou ¬B = 1." ]
  },
  "practice": {
    "de": "Eine Meldung soll kommen, wenn ein Schalter gesetzt oder ein zweiter nicht gesetzt ist.",
    "fr": "Un message doit partir quand un interrupteur est activé ou qu’un second ne l’est pas."
  },
  "circuit": {
    "format": "digital-werkstatt/1",
    "title": { "de": "Q = A ∨ ¬B", "fr": "Q = A ∨ ¬B" },
    "inputs": [ { "id": "I1", "name": "A", "type": "switch", "x": 0, "y": 2 },
                { "id": "I2", "name": "B", "type": "switch", "x": 0, "y": 7 } ],
    "outputs": [ { "id": "Q1", "name": "Q", "x": 20, "y": 4 } ],
    "blocks": [ { "id": "B1", "type": "not", "x": 7, "y": 6 },
                { "id": "B2", "type": "or", "x": 13, "y": 3 } ],
    "wires": [ { "from": "I1", "to": "B2.1" },
               { "from": "I2", "to": "B1.1" },
               { "from": "B1", "to": "B2.2" },
               { "from": "B2", "to": "Q1" } ]
  },
  "stimulus": { "I1": "0011", "I2": "0101" },
  "task": { "draw": [ "Q1" ] }
}
```

Die Musterlösung lautet `Q = 1011` (Schritte k = 0 bis 3). Dieses Beispiel wurde mit beiden Fassungen geprüft.

### Regeln und Ablauf

Die Tests des Programms prüfen jede Übungsdatei. Beachten Sie:

1. Der **Dateiname** beginnt mit der Nummer: `1.8_or_not.json`.
2. Titel, Aufgabentext und Praxisbezug sind in **Deutsch und Französisch** ausgefüllt.
3. Es gibt **mindestens zwei Tipps**, in beiden Sprachen gleich viele.
4. Die Musterschaltung hat **keinen offenen Anschluss** (ein nicht benutzter Rücksetzeingang eines Zählers darf offen bleiben), ist mit dem `stimulus` **stabil** (keine Schraffur) und ihre Leitungen lassen sich verlegen. Bausteine dürfen sich nicht überdecken. Als Orientierung für die Plätze dienen die vorhandenen Übungen: Eingänge bei `x = 0`, Bausteine ab `x = 7`, Ausgänge weiter rechts, Zeilen im Abstand von 2 bis 3.
5. Stufe `level` nur 1 bis 5. Für eine weitere Stufe müssten Sie den Text `exercise.levelN` in beiden Sprachdateien unter `shared/i18n/` ergänzen.
6. Für die Web-Version erzeugen Sie danach den Katalog neu: `node web/tools/catalog.mjs` im Ordner der Digital-Werkstatt. Er schreibt `shared/catalog.json`. Ohne diesen Schritt kennt die Web-Version die neue Übung nicht, und der Web-Test `catalog` meldet einen Fehler.
7. Lassen Sie danach die Tests laufen (Abschnitt 10).

### Bauaufgaben mit Fehlersuche

Für eine Fehlersuche (`type` `"F"`) kopieren Sie die Musterschaltung nach `task.faulty` und ändern genau ein Gatter. Setzen Sie außerdem `"build": true` und `blocks`, damit die Palette die richtigen Bausteine anbietet. Als Vorlage dient die Übung 2.8.

---

## 8. Die Skript-Schnittstelle

Für Vorführungen und eigene Auswertungen steht eine kurze Schnittstelle bereit. Sie braucht keine Oberfläche. Führen Sie die Skripte im Ordner der Digital-Werkstatt aus (oder fügen Sie ihn mit `addpath` hinzu).

| Funktion | Zweck |
|---|---|
| `c = dw.load(name)` | Liest eine Schaltung: eine JSON-Datei, den Namen eines Beispiels (`'3_selbsthaltung'`) oder die Nummer einer Übung (`'3.2'`, ergibt die Musterschaltung mit ihren Eingangsverläufen). |
| `r = dw.run(c, 'A', '0110', ...)` | Simuliert die Schaltung. Eingänge nennen Sie bei ihrem Namen (`'A'`) oder ihrer Kennung (`'I1'`). Jedes Zeichen der Zeichenkette ist ein Schritt k = 0, 1, 2, … `'Steps', n` legt die Länge fest. Ohne Verläufe gelten die in der Schaltung gespeicherten. |
| `dw.show(r)` | Öffnet ein Fenster mit Schaltplan und Zeitablaufdiagramm. Optionen: `'LevelNames', 'LH'`, `'Language', 'fr'`. |
| `dw.table(c)` | Wahrheitstabelle einer Schaltung ohne Speicher (bis 6 Eingänge) als MATLAB-Tabelle; ohne Ausgabeargument wird sie ausgedruckt. |

Das Ergebnis `r` enthält unter anderem `r.steps` (Zahl der Schritte), `r.matrix` (alle Signale je Schritt), `r.unstable` (je Schritt: instabil), `r.counters` (Zählerstände je Schritt und Baustein) und `r.traces` (die Spuren für das Diagramm). Einen einzelnen Ausgang als Zeichenfolge liefert `dw.sim.signalString(r, 'Q1')`.

Fehler tragen eine Kennung, die Sie mit `try … catch` abfragen können: `dw:load:notFound`, `dw:run:unknownInput`, `dw:run:badPattern`, `dw:table:notCombinational`.

### Beispiele aus `examples/de`

Im Ordner `examples/de` liegen fünf Skripte, eines je Stufe. Jedes öffnet ein Fenster.

**Stufe 1 – Grundglieder (`stufe1_grundglieder.m`)**

```matlab
c = dw.load('1_und_oder_nicht');
r = dw.run(c, 'A', '00110110', 'B', '01011100');
dw.show(r)

% Wahrheitstabelle im Befehlsfenster:
dw.table(c)

% Ein einzelner Ausgang als Folge von 0 und 1:
disp(dw.sim.signalString(r, 'Q1'))
```

**Stufe 2 – Halbaddierer (`stufe2_halbaddierer.m`)** erzeugt zusätzlich Arbeitsblatt und Lösung als PDF-Dateien im aktuellen Ordner:

```matlab
c = dw.load('2_halbaddierer');
r = dw.run(c, 'A', '0011', 'B', '0101');
dw.show(r)
dw.table(c)

ex = dw.export.asExercise(c, 'Halbaddierer');
dw.export.worksheet(ex, 'halbaddierer_arbeitsblatt.pdf');
dw.export.worksheet(ex, 'halbaddierer_loesung.pdf', 'Solution', true);
```

**Stufe 3 – Selbsthaltung (`stufe3_selbsthaltung.m`)**: Der Ausgang hält sich über die Rückführung selbst. Ein negierter Eingang (Kreis am UND) verhält sich wie ein eigenes NICHT-Glied.

```matlab
c = dw.load('3_selbsthaltung');
r = dw.run(c, 'S', '0100011000', 'R', '0001001010');
dw.show(r)
disp(dw.sim.signalString(r, 'Q1'))      % 0110010000
```

Im Verlauf sind S und R im Schritt k = 6 gleichzeitig 1. Der Ausgang wird dort 0: Das Rücksetzen gewinnt.

**Stufe 4 – Zähler modulo 10 (`stufe4_zaehler.m`)**: Ein 4-Bit-Zähler wird bei Zählerstand 10 über ein UND-Glied zurückgesetzt. Der Taktgeber läuft von selbst weiter, `'Steps'` legt die Länge fest.

```matlab
c = dw.load('4_zaehler_modulo10');
r = dw.run(c, 'Steps', 30);
dw.show(r, 'LevelNames', 'LH')
disp(r.counters(:, 1).')               % Zählerstände des Zählers B1
```

**Stufe 5 – Förderband mit Stückzähler (`stufe5_foerderband.m`)** erzeugt ein Protokoll:

```matlab
c = dw.load('5_foerderband');
r = dw.run(c);
dw.show(r)
dw.export.protocol(c, 'foerderband_protokoll.pdf', 'Result', r);
```

Die französischen Fassungen liegen in `examples/fr`.

### Weitere Befehle

```matlab
% Arbeitsblatt oder Lösung zu einer Übung, direkt über die Nummer:
meta = struct('school', 'Lycée technique', 'class', 'Klasse A', 'date', '12.12.2026');
dw.export.worksheet('3.2', 'blatt_3-2.pdf', 'Language', 'de', 'Meta', meta);
dw.export.worksheet('3.2', 'loesung_3-2.pdf', 'Solution', true);

% Rohdaten und LaTeX-Code des Diagramms (Endung bestimmt die Art: pdf, png, csv, tex):
r = dw.run('3.2');
dw.export.diagram(r, 'verlauf.csv');
dw.export.diagram(r, 'verlauf.tex');

% Schaltung als Datei sichern:
dw.io.saveCircuit(dw.load('3_selbsthaltung'), 'selbsthaltung.json');
```

Die CSV-Datei beginnt mit der Zeile `k;…` und enthält je Schritt eine Zeile. Die Werte sind durch Semikolon getrennt (CSV: *comma-separated values*, hier mit Semikolon). Die Zählerspur enthält die Zählerstände als Zahlen.

---

## 9. Übersicht der 37 Übungen

Typ: **Z** = Verläufe zeichnen, **W** = Wahrheitstabelle, **B** = Schaltung bauen, **F** = Fehler finden, **G** = Gleichung aus dem Zeitablaufdiagramm finden, **D** = Vorführung oder freie Aufgabe.

| Nr. | Titel | Typ | Aufgabentyp |
|---|---|---|---|
| 1.1 | Erkunden: UND, ODER, NICHT | D | Vorführung |
| 1.2 | UND-Gatter: Zeitablaufdiagramm | Z | Verläufe zeichnen |
| 1.3 | ODER-Gatter: Zeitablaufdiagramm | Z | Verläufe zeichnen |
| 1.4 | NICHT-Gatter: Zeitablaufdiagramm | Z | Verläufe zeichnen |
| 1.5 | UND mit drei Eingängen: Wahrheitstabelle | W | Wahrheitstabelle |
| 1.6 | Zweihandbedienung einer Presse | B | Schaltung bauen |
| 1.7 | Türklingel für zwei Türen | B | Schaltung bauen |
| 1.8 | Welches Gatter ist das? | G | Gleichung finden |
| 2.1 | NAND und NOR aus Grundgattern | Z | Verläufe zeichnen |
| 2.2 | Schaltfunktion Q = (A ∧ B) ∨ ¬C | Z | Verläufe zeichnen, Wahrheitstabelle |
| 2.3 | Exklusiv-ODER: Wechselschaltung im Treppenhaus | B | Schaltung bauen |
| 2.4 | De Morgan: zwei Seiten einer Regel | Z | Verläufe zeichnen |
| 2.5 | 2-aus-3-Auswahl | B | Schaltung bauen |
| 2.6 | Alarmanlage | B | Schaltung bauen |
| 2.7 | Halbaddierer | B | Schaltung bauen |
| 2.8 | Fehlersuche: die Schaltung passt nicht zur Tabelle | F | Fehler finden |
| 2.9 | Verknüpfung finden: Freigabe mit Störung | G | Gleichung finden |
| 2.10 | Verknüpfung finden: Datenwahl | G | Gleichung finden, Wahrheitstabelle |
| 3.1 | RS-Flipflop: Zeitablaufdiagramm | Z | Verläufe zeichnen |
| 3.2 | RS-Flipflop: Vorrang vergleichen | Z | Verläufe zeichnen |
| 3.3 | RS-Flipflop aus zwei NOR-Gattern | B | Schaltung bauen |
| 3.4 | Selbsthaltung aus Gattern | B | Schaltung bauen |
| 3.5 | Motor ein und aus mit Motorschutz | B | Schaltung bauen |
| 3.6 | Wendeschützschaltung mit Verriegelung | B | Schaltung bauen |
| 3.7 | Störmeldung mit Quittierung | B | Schaltung bauen |
| 4.1 | Vorwärtszähler 4 Bit als Frequenzteiler | Z | Verläufe zeichnen, Zählerstände eintragen |
| 4.2 | Rückwärtszähler 4 Bit | Z | Verläufe zeichnen, Zählerstände eintragen |
| 4.3 | Zähler mit Rücksetzen | Z | Verläufe zeichnen, Zählerstände eintragen |
| 4.4 | Steigende und fallende Flanke | Z | Verläufe zeichnen, Zählerstände eintragen |
| 4.5 | Dekadenzähler (modulo 10) | B | Schaltung bauen |
| 4.6 | Zähler modulo 6 | B | Schaltung bauen |
| 4.7 | Stückzähler mit Kartonanzeige | B | Schaltung bauen |
| 4.8 | Ampel mit 2-Bit-Zähler | B | Schaltung bauen |
| 5.1 | Förderband mit Stückzähler | B | Schaltung bauen |
| 5.2 | Füllstandsregelung mit Pumpe | B | Schaltung bauen |
| 5.3 | Tor öffnen und schließen | B | Schaltung bauen |
| 5.4 | Freie Aufgabe mit Protokoll | D | frei |

---

## 10. Tests und Lizenz

### Tests

Die Digital-Werkstatt wird automatisch geprüft. Beide Prüfungen müssen ohne Fehler durchlaufen.

MATLAB (im Ordner der Digital-Werkstatt):

```
matlab -batch "r = runtests('tests'); disp(table(r))"
```

oder in MATLAB: `r = runtests('tests'); disp(table(r))`. Die Tabelle zeigt je Test, ob er bestanden ist.

Web-Version (im Ordner `web`):

```
npm test
```

Das ruft `node --test test/*.test.mjs` auf und braucht Node.js, aber keine weiteren Pakete.

Die Tests prüfen unter anderem die Referenzfälle R1 bis R6 (MATLAB und Web müssen dieselben Werte liefern), alle Bausteine, alle Übungen (vollständig in Deutsch und Französisch, Musterlösung besteht die eigene Kontrolle), den Export (jedes Blatt hat genau eine A4-Seite), die Sprachdateien und die Skripte.

### Lizenz

- Alle Rechte vorbehalten (Datei `LICENSE`): Programm, Übungen, Beispiele, Sprachdateien und Anleitungen dürfen nur mit einem von Tom Bleyer erteilten Zugang (Lizenz) genutzt werden. Der Quelltext ist einsehbar, darf aber ohne schriftliche Erlaubnis weder genutzt noch vervielfältigt, verändert oder weitergegeben werden. Stände bis Version 0.3.1 bleiben unter ihrer damaligen Lizenz (MIT bzw. CC BY-SA 4.0).
- Auf den gehosteten Seiten (GitHub Pages) fragt ein Zugangs-Tor nach dem Zugang: Einladung per QR-Code (`?einladung=…`), Anmeldename und Passwort (`?zugang=…` füllt den Namen vor) oder Passkey der Lehrkraft. Lokal und in der Stick-Fassung ist keine Anmeldung nötig. Einzelheiten: `docs/ZUGANG.md`.
- Die Digital-Werkstatt ist kein Produkt von Siemens und steht in keiner Verbindung zu Siemens.
