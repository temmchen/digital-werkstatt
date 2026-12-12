# Digital-Werkstatt – Simulationsmodell

Dieses Dokument beschreibt, wie die Digital-Werkstatt rechnet. Es richtet sich an Lehrkräfte und an Schülerinnen und Schüler, die genau wissen möchten, warum ein Diagramm so aussieht, wie es aussieht. Alle Aussagen gelten für die MATLAB-App und für die Web-Version gleichermaßen.

Die Rechnung steckt im Ordner `+dw/+sim` (MATLAB) und in `web/js/core/` (JavaScript). Die Bausteine stehen in `+dw/+blocks` bzw. `web/js/core/blocks.js`.

## Inhalt

1. [Schritte](#1-schritte)
2. [Delta-Zyklen innerhalb eines Schritts](#2-delta-zyklen-innerhalb-eines-schritts)
3. [Unabhängigkeit von der Reihenfolge](#3-unabhängigkeit-von-der-reihenfolge)
4. [Instabil: die Grenze von 200 Zyklen](#4-instabil-die-grenze-von-200-zyklen)
5. [Flanken](#5-flanken)
6. [Eingänge nach dem Ende eines Verlaufs](#6-eingänge-nach-dem-ende-eines-verlaufs)
7. [Die Bausteine](#7-die-bausteine)
8. [Negierte Eingänge](#8-negierte-eingänge)
9. [Gleichheit von MATLAB und JavaScript](#9-gleichheit-von-matlab-und-javascript)
10. [Die Referenzfälle R1 bis R6](#10-die-referenzfälle-r1-bis-r6)

---

## 1. Schritte

Die Zeit ist in **Schritte** geteilt, nummeriert mit **k = 0, 1, 2, …**. Das ist keine physikalische Zeit. Ein Schritt ist ein Zeitpunkt, an dem die Eingänge einen festen Pegel haben und die Schaltung zur Ruhe kommt.

Ein Eingangsverlauf ist eine Zeichenkette aus `0` und `1`. Das Zeichen an Stelle k + 1 ist der Pegel im Schritt k. Der Verlauf `0110` bedeutet: k = 0: 0, k = 1: 1, k = 2: 1, k = 3: 0.

Die Simulation läuft so:

1. Der Anfangszustand wird gesetzt: Alle Signale sind 0, jedes RS-Flipflop hat Q = 0, jeder Zähler steht auf seinem Startwert.
2. Für jeden Schritt k werden die Eingangspegel gesetzt.
3. Dann rechnet die Schaltung in **Delta-Zyklen**, bis sich nichts mehr ändert (Abschnitt 2).
4. Die dann gültigen Werte sind das Ergebnis des Schritts k. Der Schritt k + 1 beginnt mit diesem Zustand.

Der Schritt k = 0 ist der Einschwingschritt: Die Schaltung stellt sich auf die Anfangspegel ein. In diesem Schritt gibt es keine Flanken (Abschnitt 5).

Die Zahl der Schritte eines Laufs bestimmt, in dieser Reihenfolge: die Angabe `'Steps'` in einem Skript, sonst das Feld `steps` der Schaltung, sonst die Länge des längsten Eingangsverlaufs, sonst 16 Schritte.

## 2. Delta-Zyklen innerhalb eines Schritts

Ein echtes Gatter braucht eine kurze Zeit, bis sein Ausgang auf eine Änderung am Eingang reagiert. Die Digital-Werkstatt bildet das mit **Delta-Zyklen** nach. Ein Delta-Zyklus ist eine winzige Zeiteinheit, die in der Anzeige nicht auftaucht.

**Regel:** In jedem Delta-Zyklus werden **alle Bausteine gleichzeitig** berechnet, und zwar aus den Werten des **vorherigen** Delta-Zyklus. Jeder Baustein verzögert also um genau einen Delta-Zyklus.

Beispiel: Zwei NICHT-Glieder hintereinander (B1 hängt an A, B2 an B1). Der Eingang A steht auf 0, es ist stabil: B1 = 1, B2 = 0. Im nächsten Schritt wird A zu 1:

| Delta-Zyklus | A | B1 | B2 | Bemerkung |
|---|---|---|---|---|
| vorher | 0 | 1 | 0 | stabil |
| 1 | 1 | 0 | 0 | B1 reagiert auf A. B2 sieht noch das alte B1 = 1. |
| 2 | 1 | 0 | 1 | B2 reagiert auf das neue B1. |
| 3 | 1 | 0 | 1 | nichts ändert sich mehr: **stabil** |

Das Ergebnis des Schritts ist B2 = 1. Die Zwischenwerte sieht man im Diagramm nicht. Wichtig sind sie, wenn sich Signale überholen (Wettläufe) oder wenn eine Rückführung nicht zur Ruhe kommt.

Der Schritt endet, wenn sich im letzten Delta-Zyklus weder ein Signal noch ein Speicherinhalt (RS-Flipflop, Zählerstand) geändert hat.

Ein nicht angeschlossener Eingang eines Bausteins gilt als 0. Ein nicht angeschlossener Ausgang der Schaltung zeigt dauernd 0.

## 3. Unabhängigkeit von der Reihenfolge

Weil jeder Delta-Zyklus nur die Werte des vorherigen Zyklus liest, spielt es keine Rolle, in welcher Reihenfolge die Bausteine in der Schaltungsdatei stehen oder berechnet werden. Das Ergebnis ist **eindeutig** (deterministisch). Ein Test dreht für jeden Referenzfall die Liste der Bausteine um und prüft, dass dieselben Werte herauskommen (Test `orderIndependent`).

## 4. Instabil: die Grenze von 200 Zyklen

Manche Schaltungen kommen nie zur Ruhe. Beispiel: Der Ausgang eines NICHT-Glieds ist mit seinem eigenen Eingang verbunden. Der Ausgang wechselt in jedem Delta-Zyklus zwischen 0 und 1.

- Nach **200 Delta-Zyklen** ohne Ruhe bricht die Rechnung ab. Der Schritt gilt als **instabil**.
- Im Diagramm werden nur die Signale **schraffiert**, die sich in den **letzten 8 Delta-Zyklen** noch geändert haben. Unbeteiligte Signale bleiben unmarkiert.
- Der angezeigte Pegel ist der Wert nach dem 200. Delta-Zyklus. Er sagt nichts über die Schaltung aus.
- Der nächste Schritt beginnt mit diesem Zustand.
- Das Programm meldet *instabil: Die Schaltung findet in diesem Schritt keinen stabilen Zustand.*

Bei der Kontrolle einer Bauaufgabe zählt ein instabiler Schritt der Schülerschaltung immer als falsch.

## 5. Flanken

Eine **Flanke** ist ein Wechsel des Pegels am Takteingang `C` eines Zählers:

- **steigend:** von 0 auf 1,
- **fallend:** von 1 auf 0.

Die Flanke wird **zwischen zwei Delta-Zyklen** erkannt: Der Zähler vergleicht den Pegel an `C` mit dem Pegel, den er im vorherigen Delta-Zyklus gesehen hat. Das gilt auch über die Grenze zwischen zwei Schritten hinweg: Der letzte Delta-Zyklus des Schritts k − 1 ist der „vorherige“ Zyklus für den ersten Delta-Zyklus des Schritts k.

**Im Schritt k = 0 gibt es keine Flanke.** Die Schaltung stellt sich dort nur ein. Steht ein Taktgeber im Schritt 0 schon auf 1, wird nicht gezählt. Der Zähler beginnt bei seinem Startwert, und die erste Flanke kann frühestens im Schritt k = 1 auftreten.

Weil Flanken zwischen Delta-Zyklen erkannt werden, kann auch ein kurzer Zwischenwert innerhalb eines Schritts (zum Beispiel am Ausgang eines Gatters, das den Takt erzeugt) als Flanke zählen. Man sieht ihn im Diagramm nicht, wohl aber den Zählerstand.

Das Zeitablaufdiagramm markiert die Flanken am Signal, das den Takteingang eines Zählers speist, mit einem kleinen Pfeil (nach oben bei steigender, nach unten bei fallender Flanke).

## 6. Eingänge nach dem Ende eines Verlaufs

Ein Eingangsverlauf kann kürzer sein als die Simulation. Dann gilt ab seinem Ende, je nach Art des Eingangs:

| Art des Eingangs | Pegel nach dem Ende des Verlaufs |
|---|---|
| **Schalter** | bleibt auf dem letzten Pegel des Verlaufs (bei leerem Verlauf: 0) |
| **Taster (Schließer)** | geht in Ruhe: 0 |
| **Taster (Öffner)** | geht in Ruhe: 1 |
| **Taktgeber** | läuft weiter nach seiner Periode |
| **Konstante** | behält ihren Wert (0 oder 1) |

Der Taktgeber hat die Parameter `period` (Länge einer Periode in Schritten, mindestens 2) und `high` (Zahl der Schritte mit Pegel 1 am Ende der Periode, mindestens 1 und höchstens `period − 1`). Sein Pegel im Schritt k ist 1, wenn `mod(k, period) >= period − high` gilt. Ein Taktgeber beginnt also mit 0. Mit `period` = 2 und `high` = 1 entsteht 0, 1, 0, 1, …

Solange ein Verlauf vorhanden ist, hat der Verlauf Vorrang, auch bei Taktgebern und Konstanten. Deshalb steht in den Übungsdateien für einen Taktgeber der ausgeschriebene Verlauf, zum Beispiel `"0101010101…"`.

In der Bedienung (Werkbank, Werkstatt) legt jeder Schritt die Pegel fest. Ein Klick auf einen Taster erzeugt einen Impuls von einem Schritt: der Pegel wechselt für einen Schritt, danach kehrt der Taster in die Ruhe zurück. Die Pegel werden als Verlauf aufgezeichnet. Mit diesem Verlauf lässt sich die Simulation später genau wiederholen (zum Beispiel für den Export).

In Skripten gilt: Nennen Sie bei `dw.run` mindestens einen Eingang mit Verlauf, ersetzen diese Angaben **alle** in der Schaltung gespeicherten Verläufe. Eingänge ohne eigene Angabe haben dann keinen Verlauf und verhalten sich nach der Tabelle oben (Schalter 0, Öffner-Taster 1, Taktgeber läuft).

## 7. Die Bausteine

### UND und ODER

- Zwei bis vier Eingänge (`inputs`), ein Ausgang `Q`.
- UND: `Q = 1`, wenn **alle** Eingänge 1 sind. ODER: `Q = 1`, wenn **mindestens ein** Eingang 1 ist.
- Jeder Eingang lässt sich negieren (Abschnitt 8).

### NICHT

- Ein Eingang `1`, ein Ausgang `Q`. `Q` ist das Gegenteil des Eingangs.

### RS-Flipflop

Pegelgesteuerter Speicher mit den Eingängen `S` (Setzen) und `R` (Rücksetzen) und den Ausgängen `Q` und `NQ` (das Gegenteil von `Q`). Der Zustand von `Q` beginnt mit 0.

| S | R | Wirkung |
|---|---|---|
| 0 | 0 | `Q` bleibt, wie es war |
| 1 | 0 | `Q` wird 1 |
| 0 | 1 | `Q` wird 0 |
| 1 | 1 | hängt vom **Vorrang** ab |

Der Vorrang (`priority`) entscheidet bei S = R = 1:

- `reset` (rücksetzdominant): R gewinnt, `Q` wird 0. Das ist die Voreinstellung.
- `set` (setzdominant): S gewinnt, `Q` wird 1.
- `none` (ohne Vorrang): verbotener Zustand. `Q` und `NQ` sind beide 0. Der Schritt wird als **verboten** gekennzeichnet (Schraffur, Meldung *verbotener Zustand: S und R sind gleichzeitig 1.*). Der Speicher behält in diesem Fall seinen Zustand nicht: Er steht danach auf 0.

Das Flipflop reagiert auf **Pegel**, nicht auf Flanken. Bei `reset` und `set` gibt es keinen verbotenen Zustand.

### Zähler (Vorwärts- und Rückwärtszähler)

Ein Zähler hat die Eingänge `C` (Takt) und `R` (Rücksetzen) und die Ausgänge `Q0` (niedrigstes Bit) bis `Q(n−1)`. Parameter:

| Parameter | Bedeutung | Bereich |
|---|---|---|
| `bits` | Bitbreite *n* | 1 bis 8 |
| `edge` | zählt bei `rising` (steigend) oder `falling` (fallend) | – |
| `start` | Startwert (Zählerstand nach dem Rücksetzen und am Anfang) | 0 bis 255 |
| `modulo` | Zahl der Zählerstände: Er zählt 0, 1, …, `modulo − 1`, dann wieder 0 | 2 bis 256, höchstens 2^`bits` (ohne Angabe: 2^`bits`) |
| `threshold` | optional: Schwelle. Es gibt einen zusätzlichen Ausgang `GE`, der 1 ist, solange der Zählerstand ≥ Schwelle ist | 0 bis 255 |

Regeln:

- **Bei einer Flanke an `C`** wird der Zählerstand um 1 erhöht (Vorwärtszähler) bzw. um 1 verringert (Rückwärtszähler), jeweils *modulo*. Der Rückwärtszähler geht von 0 auf `modulo − 1`.
- **Rücksetzen:** Solange `R` = 1 ist, steht der Zähler auf dem Startwert. Das Rücksetzen ist pegelgesteuert und hat **Vorrang** vor dem Takt: Eine Flanke an `C` bei `R` = 1 zählt nicht.
- Der `start` wird auf `modulo` bezogen (`start` modulo `modulo`).
- Die Ausgänge `Q0` bis `Q(n−1)` sind die Bits des Zählerstands.
- Im Diagramm erscheint der Zählerstand als eigene Spur `Z`.

Ein Zähler, der durch ein UND-Glied zurückgesetzt wird (zum Beispiel Dezimalzähler mit Rücksetzen bei Zählerstand 10), erreicht den Wert 10 nur **innerhalb** eines Schritts. Das UND-Glied erkennt ihn in einem späteren Delta-Zyklus und setzt zurück. Im Diagramm erscheint der Wert 10 nicht. Man sieht 9 und dann 0. Alternativ stellen Sie am Zähler `modulo` = 10 ein. Dann zählt der Zähler 0 bis 9 ohne Umweg.

## 8. Negierte Eingänge

Bei UND und ODER lässt sich jeder Eingang **negieren** (Parameter `negated`; in der Zeichnung ein Kreis am Eingang). Ein negierter Eingang ist ein **eigenes NICHT-Glied** vor dem Eingang, mit **eigener Verzögerung** von einem Delta-Zyklus. Intern heißt es zum Beispiel `B2.~2` (negierter Eingang 2 des Bausteins `B2`).

Der Grund: Eine Schaltung mit einem negierten Eingang verhält sich dadurch genau wie dieselbe Schaltung mit einem separat gezeichneten NICHT-Glied. Beide Zeichnungen führen zum selben Ergebnis. Ohne diese Regel konnte zum Beispiel die Selbsthaltung (Referenzfall R3) im Schritt, in dem S und R gleichzeitig von 1 auf 0 fallen, unnötig „instabil“ werden, obwohl die Zeichnung mit eigenem NICHT-Glied stabil ist.

Der Name `B2.~2` taucht nur in der Liste der Signale (`sigNames`) auf. In Leitungen (`wires`) darf er nicht verwendet werden.

## 9. Gleichheit von MATLAB und JavaScript

Die Web-Version rechnet **bitgleich** wie die MATLAB-App: Für dieselbe Schaltung und denselben Verlauf liefern beide dieselben Werte in jedem Signal und in jedem Zählerstand und markieren dieselben Schritte als instabil.

Das wird dadurch abgesichert:

- Beide Fassungen lesen **dieselben** Dateien: Schaltungen, Übungen und Referenzfälle im Ordner `shared/`.
- Beide Fassungen verwenden dieselben Zahlen und Regeln (200 Delta-Zyklen, 8 Zyklen für die Schraffur, Flanken ab k = 1, negierte Eingänge als eigene NICHT-Glieder).
- Die **Referenzfälle** R1 bis R6 (Abschnitt 10) sind Dateien mit der erwarteten Antwort. Die MATLAB-Tests (`tests/TestReference.m`) und die JavaScript-Tests (`web/test/core.test.mjs`) lesen diese Dateien und prüfen jedes Signal, jeden Zählerstand und jede Instabilität. Weicht eine Fassung ab, schlägt ihr Test fehl.
- Für alle Übungen vergleichen die Tests die Musterlösung mit der Kontrolle.

Wer neue Bausteine hinzufügt, muss sie in beiden Fassungen einbauen und mit einem Referenzfall absichern.

## 10. Die Referenzfälle R1 bis R6

Die Dateien liegen in `shared/reference/`. Jede enthält `circuit`, `stimulus` und `expect` (erwartete Signale als Zeichenketten aus 0 und 1, erwartete Zählerstände als Zahlenliste und `unstable` mit einer 0 oder 1 je Schritt).

| Fall | Datei | Was er prüft |
|---|---|---|
| **R1** Grundgatter | `R1_gates.json` | UND, ODER und NICHT, mit jeder der vier Kombinationen zweier Eingänge: die reine Logik. |
| **R2** RS-Flipflop, Vorrang | `R2_rs_flipflop.json` | Zwei RS-Flipflops (rücksetz- und setzdominant) mit denselben Eingängen: Setzen, Halten, Rücksetzen, das Verhalten bei S = R = 1 und den Ausgang `NQ`. |
| **R3** Selbsthaltung mit Gattern | `R3_latch.json` | Eine Selbsthaltung aus ODER und UND mit negiertem Eingang und Rückführung, auch für den Schritt, in dem S und R gleichzeitig loslassen: das Zusammenspiel von Delta-Zyklen und negiertem Eingang. |
| **R4** Zähler 4 Bit | `R4_counters.json` | Vorwärts- und Rückwärtszähler am selben Takt: Zählen nur bei steigender Flanke, keine Flanke im Schritt 0, Rückwärtszähler springt von 0 auf 15, Bits `Q0` bis `Q3`. |
| **R5** Dezimalzähler mit Rücksetzlogik | `R5_modulo10.json` | Ein Zähler, der über ein UND-Glied bei Zählerstand 10 zurückgesetzt wird: Rücksetzen mit Vorrang, Zusammenwirken mehrerer Bausteine in Delta-Zyklen; der Wert 10 erscheint nie im Verlauf. |
| **R6** Rückgekoppeltes NICHT-Glied | `R6_unstable.json` | Eine Schaltung, die nie zur Ruhe kommt: Jeder Schritt muss als instabil gelten (Grenze von 200 Delta-Zyklen). |

Eine Kurzbeschreibung steht auch in `shared/reference/README.md`.
