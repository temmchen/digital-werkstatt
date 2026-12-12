# Digital-Werkstatt – Checkliste für den Test in MATLAB Online

Diese Liste prüft die MATLAB-App in MATLAB Online (MATLAB im Browser). Haken Sie jede Zeile ab (`☑`), wenn das Ergebnis dem Eintrag in der Spalte „erwartet“ entspricht. Weicht es ab, schreiben Sie unter der Tabelle in „Abweichungen“ die Nummer und was Sie gesehen haben.

Planen Sie genug Zeit ein, vor allem für die PDF-Dateien in Abschnitt 7 und für die Tests in Abschnitt 10.

Abkürzungen: DNF = disjunktive Normalform, PDF = *Portable Document Format*, PNG = *Portable Network Graphics*, CSV = *comma-separated values* (hier mit Semikolon getrennte Werte), JSON = *JavaScript Object Notation*, TikZ = Zeichenpaket für LaTeX.

## Vorbereitung

| Nr. | Schritt | erwartet | ok? |
|---|---|---|---|
| 0.1 | Melden Sie sich mit Ihrem MathWorks-Konto bei MATLAB Online an. | MATLAB Online startet mit Befehlsfenster und Dateibereich. | ☐ |
| 0.2 | Öffnen Sie das Repository mit dem Link **Open in MATLAB Online** aus dem README. | Der Ordner der Digital-Werkstatt erscheint im Dateibereich. | ☐ |
| 0.3 | Prüfen Sie den Inhalt des Ordners. | Sie sehen `DigitalWerkstatt.m`, die Ordner `+dw`, `shared`, `examples`, `tests`, `config`, `docs`, `web`. | ☐ |
| 0.4 | Wechseln Sie in diesen Ordner (aktueller Ordner). Geben Sie `version('-release')` ein. | Der Ordner ist der aktuelle Ordner. Notieren Sie das Release (zum Beispiel `2026b`) unten im Abschnitt „Ergebnis“. | ☐ |

## 1. Start

| Nr. | Schritt | erwartet | ok? |
|---|---|---|---|
| 1.1 | Geben Sie im Befehlsfenster `DigitalWerkstatt` ein. | Es öffnet sich ein Fenster „Digital-Werkstatt – Digitaltechnik-Werkbank“ ohne Fehlermeldung im Befehlsfenster. | ☐ |
| 1.2 | Sehen Sie die Kopfzeile an. | Sie sehen den Titel, die Auswahl für die Sprache und für `0 / 1` bzw. `L / H`, die Taste `Präsentation`, die Taste `Hilfe` und rechts die Versionsnummer (gleich der Nummer in `shared/version.json`). | ☐ |
| 1.3 | Sehen Sie die Reiter an. | Vier Reiter: `Werkbank`, `Schaltungs-Werkstatt`, `Übungen`, `Export`. | ☐ |
| 1.4 | Klicken Sie nacheinander auf jeden Reiter. | Jeder Bereich baut sich auf, nichts bleibt leer oder rot. | ☐ |
| 1.5 | Ändern Sie die Größe des Browserfensters. | Die Bedienelemente und das Diagramm passen sich an. | ☐ |

## 2. Kopfzeile

| Nr. | Schritt | erwartet | ok? |
|---|---|---|---|
| 2.1 | Klicken Sie auf `Hilfe`. | Ein Dialog mit dem Hilfetext zum aktuellen Bereich. Mit OK schließen. | ☐ |
| 2.2 | Wählen Sie bei der Sprache `Français`. | Alle Beschriftungen sind französisch (Reiter `Établi`, `Atelier de circuits`, `Exercices`, `Export`). | ☐ |
| 2.3 | Wählen Sie wieder `Deutsch`. | Alles ist wieder deutsch. Der gewählte Reiter bleibt. | ☐ |
| 2.4 | Wählen Sie bei den Pegeln `L / H`. | In den Anzeigen erscheinen `L` und `H` statt `0` und `1`. Wählen Sie danach wieder `0 / 1`. | ☐ |
| 2.5 | Schalten Sie `Präsentation` ein. | Schrift und Bedienelemente sind deutlich größer. | ☐ |
| 2.6 | Schalten Sie `Präsentation` wieder aus. | Normale Größe. | ☐ |

## 3. Werkbank

| Nr. | Schritt | erwartet | ok? |
|---|---|---|---|
| 3.1 | Reiter `Werkbank`. Wählen Sie den Baustein `UND`. | Links Parameter (`Eingänge`, `negiert`), in der Mitte das Symbol `&` und die Gleichung `Q = A ∧ B`, rechts die Wahrheitstabelle. | ☐ |
| 3.2 | Klicken Sie unter `Eingänge:` auf `A: 0`. | Der Schalter zeigt `A: 1`, im Diagramm erscheint ein Schritt, `k = 1` oder höher steht in der Leiste. In der Tabelle zeigt `◀` die Zeile `1 0`. | ☐ |
| 3.3 | Klicken Sie auf `B: 0`. | `B: 1`, die Lampe `Q` leuchtet gelb, die Tabellenzeile `1 1` ist markiert, die Spur `Q` geht auf 1. | ☐ |
| 3.4 | Stellen Sie `Eingänge` auf 3 und setzen Sie bei `negiert` ein Häkchen bei 2. | Das Symbol hat drei Eingänge, die Gleichung enthält `¬B`, die Tabelle hat 8 Zeilen. | ☐ |
| 3.5 | Wählen Sie `RS-Flipflop`, `Vorrang` `ohne Vorrang`. Setzen Sie S und R beide auf 1. | Im Diagramm ist der Schritt schraffiert. In der Leiste steht *verbotener Zustand: S und R sind gleichzeitig 1.* | ☐ |
| 3.6 | Wählen Sie `Vorwärtszähler`. Stellen Sie bei Eingang `C` die Art `Taktgeber` ein. Wählen Sie die Betriebsart `Lauf` und klicken Sie auf `Start`. | Die Schritte laufen von selbst. Eine Spur `Z` zeigt steigende Zählerstände, am Takt `C` stehen Flankenpfeile. | ☐ |
| 3.7 | Klicken Sie auf `Pause`. | Der Lauf hält an. | ☐ |
| 3.8 | Klicken Sie in das Diagramm auf einen früheren Schritt. | Ein Cursor markiert den Schritt. Lampen und Tabelle zeigen den Zustand dieses Schritts. `Cursor aus` entfernt ihn. | ☐ |
| 3.9 | Wählen Sie die Betriebsart `Plan`. Klicken Sie in die Spur eines Eingangs. | Der Pegel im angeklickten Schritt wechselt, die Ausgänge werden neu berechnet. `+ Schritte` verlängert den Verlauf um 8 Schritte. | ☐ |
| 3.10 | Klicken Sie auf `Neu beginnen`. | Der Verlauf ist gelöscht, es beginnt wieder bei k = 0. | ☐ |
| 3.11 | Wählen Sie in der Leiste über dem Diagramm bei der Auswahl `dez / bin / hex` nacheinander `bin` und `hex`. | Die Zahlen der Zählerspur erscheinen binär bzw. hexadezimal. | ☐ |
| 3.12 | Wählen Sie `UND`. Stellen Sie bei Eingang `A` nacheinander `Taster (Schließer)`, `Schalter`, `Taktgeber` und wieder `Schalter` ein; klicken Sie dazwischen auf die Eingänge und scrollen Sie im Diagramm. | Keine Fehlermeldung im Befehlsfenster (früher: *Unrecognized property 'Value' for class 'matlab.ui.control.Button'*). Die Eingangsknöpfe passen jeweils zur Art. | ☐ |
| 3.13 | Klicken Sie unter der Tabelle auf `Tabelle durchlaufen`. | Der Reiter `Schaltfunktion` öffnet sich mit der Tabelle des UND. | ☐ |

## 3a. Schaltfunktion

| Nr. | Schritt | erwartet | ok? |
|---|---|---|---|
| 3a.1 | Reiter `Schaltfunktion`. | Im Feld steht `Q = A ∧ ¬B ∨ C`; Wahrheitstabelle (8 Zeilen), Schaltplan und Gleichungen (eingegeben, Normalform, vereinfacht) sind zu sehen. | ☐ |
| 3a.2 | Geben Sie zwei Zeilen ein: `S = A ⊕ B` und `C = A ∧ B` (Knöpfe ⊕ und ∧ benutzen). Klicken Sie auf `Schaltung erzeugen`. | Tabelle mit 4 Zeilen, S = 0 1 1 0, C = 0 0 0 1. Schaltplan ohne rot gestrichelte Leitung. | ☐ |
| 3a.3 | Klicken Sie auf `▶ Abspielen`. | Die Zeilen werden nacheinander hervorgehoben, der Schaltplan zeigt die Pegel, das Diagramm wächst um je einen Schritt. Bei Zeilen, in denen sich ein Ausgang ändert, steht `◀ ⚡`. Der Text über dem Diagramm nennt die geänderten Eingänge und Ausgänge. | ☐ |
| 3a.4 | Wählen Sie `Reihenfolge` `Gray-Code` und spielen Sie erneut ab. Probieren Sie `◀`, `▶`, `⏮`, `⏭` und `Tempo`. | Von Schritt zu Schritt ändert sich nur ein Eingang. Die Knöpfe springen wie beschriftet. | ☐ |
| 3a.5 | Geben Sie `Q = A ∧` ein und klicken Sie auf `Schaltung erzeugen`. | Rote Meldung *Die Gleichung ist unvollständig.*; keine Fehlermeldung im Befehlsfenster. | ☐ |
| 3a.6 | Wählen Sie `Wahrheitstabelle`, 3 Eingänge, 1 Ausgang. Setzen Sie Q in den Zeilen 2, 4, 6, 7, 8 auf 1 und in Zeile 1 auf ×. Klicken Sie auf `Schaltung erzeugen`. | Vereinfacht: `A ∧ B ∨ C`. Mit `Schaltung aus` `Normalform (DNF)` entsteht eine größere Schaltung. | ☐ |
| 3a.7 | Klicken Sie auf `In der Werkstatt öffnen`. Klicken Sie dort auf `Als Schaltfunktion`. | Die Schaltung erscheint in der Werkstatt; danach wieder im Reiter `Schaltfunktion`, Spalte `aus der Schaltung`. | ☐ |
| 3a.8 | Laden Sie in der Werkstatt `3_selbsthaltung.json` und klicken Sie auf `Als Schaltfunktion`. | Meldung: Eine Wahrheitstabelle gibt es nur für Schaltungen ohne Speicher … | ☐ |

## 4. Schaltungs-Werkstatt

| Nr. | Schritt | erwartet | ok? |
|---|---|---|---|
| 4.1 | Reiter `Schaltungs-Werkstatt`. Wählen Sie im Feld `Beispiele …` die Datei `3_selbsthaltung.json`. | Ein Schaltplan mit ODER, UND, den Eingängen `S`, `R` und dem Ausgang `Q`. | ☐ |
| 4.2 | Klicken Sie auf `Prüfen`. | Meldung *Keine Auffälligkeiten …*. | ☐ |
| 4.3 | Klicken Sie auf `▶ Simulieren`. | Unter dem Plan erscheint das Diagramm mit den Bedienelementen. | ☐ |
| 4.4 | Klicken Sie im Plan auf den Eingang `S`. | Der Eingang wechselt, im Plan ändern sich die Pegel, das Diagramm wächst. | ☐ |
| 4.5 | Klicken Sie auf `✎ Bearbeiten`. Klicken Sie auf `Neu`. | Der Plan ist leer. Ein Hinweis fordert auf, einen Baustein zu wählen. | ☐ |
| 4.6 | Wählen Sie `Eingang I` und klicken Sie auf einen freien Platz. Setzen Sie ebenso ein UND (`&`) und einen `Ausgang Q`. | Die Elemente erscheinen. Jedes ist nach dem Setzen ausgewählt, rechts stehen seine Eigenschaften. | ☐ |
| 4.7 | Wählen Sie `Auswählen`. Klicken Sie auf den Ausgang des Eingangs und dann auf einen Eingang des UND. Verbinden Sie das UND mit dem Ausgang `Q`. | Leitungen werden verlegt. | ☐ |
| 4.8 | Klicken Sie auf `Prüfen`. | Hinweis auf den zweiten, offenen Eingang des UND (*… ist nicht angeschlossen (er gilt als 0).*). | ☐ |
| 4.9 | Klicken Sie auf `Rückgängig`. | Die letzte Leitung verschwindet. `Wiederholen` bringt sie zurück. | ☐ |
| 4.10 | Klicken Sie auf `Wahrheitstabelle`. | Die Tabelle mit den Spalten der Eingänge und des Ausgangs erscheint rechts. | ☐ |
| 4.11 | Wählen Sie `Messpunkt M` und klicken Sie auf den Ausgang des UND. Simulieren Sie. | Das Diagramm hat eine zusätzliche Spur `M1`. | ☐ |
| 4.12 | Bauen Sie ein NICHT-Glied und verbinden Sie seinen Ausgang mit seinem eigenen Eingang und mit einem `Ausgang Q`. Simulieren Sie. | Das Diagramm ist schraffiert. In der Leiste steht *instabil: …*. | ☐ |
| 4.13 | Bearbeiten Sie die Schaltung. Klicken Sie auf `Speichern …`, geben Sie einen Namen ein. | Ein Dateidialog erscheint. Die Datei `….json` liegt danach im gewählten Ordner. Das Meldungsfeld rechts nennt den Pfad. | ☐ |
| 4.14 | Klicken Sie auf `Neu` und dann auf `Laden …`. Wählen Sie die gespeicherte Datei. | Die Schaltung ist wieder da. | ☐ |
| 4.15 | Schließen Sie die App und starten Sie sie mit `DigitalWerkstatt` neu. | Die zuletzt bearbeitete Schaltung ist in der Werkstatt wieder da (automatische Sicherung). Wenn nicht, notieren Sie das unter „Abweichungen“. | ☐ |

## 5. Übungen

| Nr. | Schritt | erwartet | ok? |
|---|---|---|---|
| 5.1 | Reiter `Übungen`. Wählen Sie `Stufe 3 – Speicher` und `3.2 (Z) RS-Flipflop: Vorrang vergleichen`. | Aufgabentext, Praxisbezug und ein Diagramm mit leeren Spuren `Q1`, `Q2` (Eingänge `S` und `R` sind gezeichnet). | ☐ |
| 5.2 | Klicken Sie auf `Tipp`. | `Tipp (1/3)` und der erste Tipp erscheint. | ☐ |
| 5.3 | Klicken Sie in die obere Hälfte eines Kästchens von `Q1`, dann in die untere eines anderen. | Das Kästchen wird mit 1 bzw. 0 gezeichnet. Ein zweiter Klick auf dasselbe löscht es. | ☐ |
| 5.4 | Klicken Sie auf `Kontrolle`. | Falsche und leere Schritte sind schraffiert, oben rechts steht eine Punktzahl unter 20, zum Beispiel *6 von 20 Punkten*. In der Liste steht hinter der Übung der Punktestand. | ☐ |
| 5.5 | Klicken Sie auf `Lösung zeigen`, danach auf `Kontrolle`. | *Richtig: 20 von 20 Punkten*, in der Liste ein Haken. | ☐ |
| 5.6 | Klicken Sie auf `Neu beginnen`. | Alle Eintragungen sind gelöscht. | ☐ |
| 5.7 | Wählen Sie `Stufe 4`, Übung `4.1`. Klicken Sie auf ein Kästchen der Zählerspur. | Es erscheint `Zählerstand bei k = …:` mit einem Zahlenfeld und `Eintragen`. | ☐ |
| 5.8 | Geben Sie 0 ein und klicken Sie auf `Eintragen`. | Der Wert steht in der Zählerspur, die Auswahl springt zum nächsten Schritt. | ☐ |
| 5.9 | Klicken Sie auf `Lösung zeigen` und `Kontrolle`. | *Richtig: 170 von 170 Punkten*. | ☐ |
| 5.10 | Wählen Sie `Stufe 1`, Übung `1.5`. Wählen Sie in einem Feld der Spalte `Q` einen Wert. Klicken Sie auf `Lösung zeigen`, dann `Kontrolle`. | Die Tabelle wird ausgefüllt. *Richtig: 8 von 8 Punkten*. | ☐ |
| 5.11 | Wählen Sie `1.6` (Typ B). Klicken Sie auf `In der Werkstatt öffnen`. | Die Werkstatt öffnet sich mit einem Balken `Übung 1.6 – …` und den vorgegebenen Ein- und Ausgängen. Die Leiste bietet nur UND, ODER und NICHT an. | ☐ |
| 5.12 | Klicken Sie im Balken auf `Kontrolle`. | Meldung mit Punktzahl und Hinweisen auf Abweichungen (der Plan ist noch leer). | ☐ |
| 5.13 | Klicken Sie auf `Zurück zur Übung`. | Sie sind wieder im Bereich Übungen. | ☐ |
| 5.14 | Wählen Sie `2.8` (Typ F) und `In der Werkstatt öffnen`. | Eine fertige Schaltung mit einem falschen Gatter ist geladen. | ☐ |

## 6. Export-Bereich

| Nr. | Schritt | erwartet | ok? |
|---|---|---|---|
| 6.1 | Reiter `Export`. | Formular mit `Quelle`, `Titel`, `Schule`, `Klasse`, `Name`, `Datum`, `Ordner`, acht Tasten und dem Feld `Erzeugte Dateien`. | ☐ |
| 6.2 | Sehen Sie das Feld `Ordner` an. | Es endet auf `DigitalWerkstatt-Export` (im aktuellen Ordner). | ☐ |
| 6.3 | Wählen Sie zuerst im Bereich Übungen die Übung 3.2. Wählen Sie dann im Bereich Export als `Quelle` `Gewählte Übung`. Tragen Sie `Schule`, `Klasse` und `Name` mit erfundenen Beispielwerten ein. | Die Felder nehmen die Eingaben an. | ☐ |

## 7. Export: Dateien erzeugen

Quelle: `Gewählte Übung` (Übung 3.2). Nach jedem Klick sehen Sie im Feld `Erzeugte Dateien` den Pfad der Datei. Die Datei erscheint im Ordner `DigitalWerkstatt-Export` im Dateibereich links (gegebenenfalls aktualisieren).

| Nr. | Schritt | erwartet | ok? |
|---|---|---|---|
| 7.1 | `Protokoll (PDF)` | Datei `protocol_…_<Datum>.pdf`. Im Feld `Erzeugte Dateien` stehen der Pfad und der Hinweis *MATLAB Online: Datei im Bereich „Dateien“ mit der rechten Maustaste anklicken und „Herunterladen“ wählen.* | ☐ |
| 7.2 | Laden Sie die Datei herunter (Rechtsklick › Herunterladen) und öffnen Sie sie. | **Genau eine A4-Seite** (Hochformat) mit Schaltplan, Bausteinliste, Zeitablaufdiagramm und Zeilen für Beobachtungen. Schule, Klasse, Name und Datum stehen oben. Nichts ist abgeschnitten, kein Text liegt über einer Grafik. | ☐ |
| 7.3 | `Arbeitsblatt (PDF)` | Datei `worksheet_…pdf`, eine A4-Seite. Die Spuren `Q1` und `Q2` sind leer, Aufgabentext und Praxisbezug stehen darauf. | ☐ |
| 7.4 | `Lösung (PDF)` | Datei `solution_…pdf`, eine A4-Seite. Die Spuren sind ausgefüllt, die Erläuterung steht dabei. Es gibt keine Felder für Name und Klasse. | ☐ |
| 7.5 | `Diagramm (PDF)` | Datei `diagrampdf_…pdf`, nur das Diagramm. | ☐ |
| 7.6 | `Diagramm (PNG)` | Datei `diagrampng_…png`. Das Bild lässt sich öffnen und zeigt das Diagramm. | ☐ |
| 7.7 | `Rohdaten (CSV)` | Datei `csv_…csv`. Die erste Zeile beginnt mit `k;`. Je Schritt eine Zeile, 10 Zeilen darunter. | ☐ |
| 7.8 | `Diagramm (TikZ)` | Datei `tikz_…tex` mit `\begin{tikztimingtable}`. | ☐ |
| 7.9 | `Schaltung (JSON)` | Datei `circuitjson_…json`. Sie beginnt mit `"format": "digital-werkstatt/1"`. | ☐ |
| 7.10 | Wechseln Sie die Quelle auf `Baustein von der Werkbank` und erzeugen Sie ein Protokoll. | Die Datei entsteht, eine A4-Seite. | ☐ |
| 7.11 | Wechseln Sie die Quelle auf `Schaltung aus der Werkstatt` und erzeugen Sie `Arbeitsblatt (PDF)`. | Die Datei entsteht, eine A4-Seite. | ☐ |
| 7.12 | Machen Sie im Bereich Übungen bei Übung 3.2 einige Eintragungen, klicken Sie auf `Kontrolle` und dann auf `Mein Ergebnis (PDF)`. | Datei `result_3-2_…pdf`. Es zeigt Ihre Eintragungen und die Punkte. Falsche Schritte sind schraffiert. | ☐ |
| 7.13 | Wählen Sie die Sprache `Français` und erzeugen Sie `Compte rendu (PDF)` und `Corrigé (PDF)`. | Beide PDF-Dateien sind französisch. | ☐ |
| 7.13a | Öffnen Sie ein Protokoll mit Schaltfunktion (z. B. Beispiel `1_und_oder_nicht`) und sehen Sie sich die Zeichen ∧, ∨ und ¬ an. | Die Zeichen sind lesbar und stehen auf der Grundlinie (unter Linux kann eine Ersatzschrift greifen). | ☐ |
| 7.14 | Schließen Sie die App und starten Sie sie neu. Sehen Sie sich das Feld `Name` im Bereich Export an. | Das Feld `Name` ist **leer**. (`Schule` und `Klasse` bleiben erhalten.) | ☐ |

## 8. Skripte

Führen Sie die Skripte im Befehlsfenster aus. Der aktuelle Ordner ist der Ordner der Digital-Werkstatt.

| Nr. | Schritt | erwartet | ok? |
|---|---|---|---|
| 8.1 | `run('examples/de/stufe1_grundglieder.m')` | Ein Fenster mit Schaltplan und Diagramm. Im Befehlsfenster steht die Wahrheitstabelle (4 Zeilen) und `00010100`. | ☐ |
| 8.2 | `run('examples/de/stufe2_halbaddierer.m')` | Fenster; Tabelle; die Dateien `halbaddierer_arbeitsblatt.pdf` und `halbaddierer_loesung.pdf` entstehen im aktuellen Ordner. | ☐ |
| 8.3 | `run('examples/de/stufe3_selbsthaltung.m')` | Fenster; im Befehlsfenster `0110010000`. | ☐ |
| 8.4 | `run('examples/de/stufe4_zaehler.m')` | Fenster mit `L`/`H`; im Befehlsfenster die Zählerstände `0 1 1 2 2 3 3 …` und `9 9 0 0 1 1 …`. | ☐ |
| 8.5 | `run('examples/de/stufe5_foerderband.m')` | Fenster; Datei `foerderband_protokoll.pdf`. | ☐ |
| 8.6 | `run('examples/fr/niveau1_portes_de_base.m')` | Fenster mit französischen Beschriftungen. | ☐ |
| 8.7 | `run('examples/fr/niveau5_convoyeur.m')` | Fenster; Datei `convoyeur_compte_rendu.pdf`, französisch. | ☐ |
| 8.8 | `T = dw.table('2_halbaddierer')` | Eine Tabelle mit den Spalten `A`, `B`, `S`, `C` und 4 Zeilen. | ☐ |
| 8.9 | `dw.run(dw.load('3.2'), 'X', '01')` | Fehlermeldung *The circuit has no input "X". Inputs: S, R.* (richtig, der Eingang `X` existiert nicht). | ☐ |

Schließen Sie die Fenster der Skripte nach dem Test.

## 9. Fehlerfälle

| Nr. | Schritt | erwartet | ok? |
|---|---|---|---|
| 9.1 | Setzen Sie im Feld `Ordner` des Bereichs Export einen neuen Ordnernamen (zum Beispiel `Probe`). Erzeugen Sie ein Protokoll. | Der Ordner wird angelegt, die Datei liegt darin. | ☐ |
| 9.2 | Wählen Sie `Quelle` `Schaltung aus der Werkstatt` bei leerer Werkstatt (Taste `Neu`) und erzeugen Sie ein Protokoll. | Entweder entsteht eine Datei, oder es erscheint eine verständliche Fehlermeldung. Das Fenster bleibt bedienbar. | ☐ |

## 10. Automatische Tests

| Nr. | Schritt | erwartet | ok? |
|---|---|---|---|
| 10.1 | Geben Sie ein: `r = runtests('tests'); disp(table(r))` | Die Tests laufen durch (das kann einige Minuten dauern). | ☐ |
| 10.2 | Prüfen Sie das Ergebnis mit `nnz([r.Failed])` und `nnz([r.Incomplete])`. | Beide Werte sind `0`. | ☐ |
| 10.3 | Notieren Sie die Namen fehlgeschlagener Tests (`{r([r.Failed]).Name}`), falls es welche gibt. | Die Liste ist leer. Sonst tragen Sie die Namen unter „Abweichungen“ ein. | ☐ |

## Ergebnis

| Angabe | Eintrag |
|---|---|
| Datum des Tests | |
| MATLAB-Release | |
| Browser und Version | |
| Getestet von | |
| Gesamturteil (bestanden / mit Abweichungen) | |

## Abweichungen

| Nr. | Was wurde gesehen? | Was war erwartet? |
|---|---|---|
| | | |
