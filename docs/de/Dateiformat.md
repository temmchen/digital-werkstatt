# Digital-Werkstatt – Dateiformat

Alle Daten der Digital-Werkstatt liegen als JSON-Dateien vor (JSON steht für *JavaScript Object Notation*, ein einfaches Textformat, das jeder Texteditor öffnet). Die Dateien sind UTF-8-codiert (UTF-8 ist eine Zeichencodierung, die auch Umlaute und Sonderzeichen wie ∧, ∨ und ¬ enthält).

Zwei Formate sind wichtig:

| Format | Kennung | Inhalt | Ordner |
|---|---|---|---|
| Schaltung | `digital-werkstatt/1` | Eingänge, Ausgänge, Bausteine, Leitungen, Messpunkte, Eingangsverläufe | `shared/examples/`; auch jede mit `Speichern …` oder `Schaltung (JSON)` erzeugte Datei |
| Übung | `digital-werkstatt-exercise/1` | Texte, Tipps, Musterschaltung, Aufgabe | `shared/exercises/` |

Dieselben Dateien lesen die MATLAB-App und die Web-Version. Die Regeln zum Einlesen stehen in `+dw/+io/normalizeCircuit.m` (MATLAB) und in `web/js/core/circuit.js` (JavaScript).

## Inhalt

1. [Das Schaltungsformat `digital-werkstatt/1`](#1-das-schaltungsformat-digital-werkstatt1)
2. [Die Felder im Einzelnen](#2-die-felder-im-einzelnen)
3. [Anschlüsse (Pins) und Leitungen](#3-anschlüsse-pins-und-leitungen)
4. [Beispiele](#4-beispiele)
5. [Das Übungsformat](#5-das-übungsformat)
6. [Weitere Dateien](#6-weitere-dateien)

---

## 1. Das Schaltungsformat `digital-werkstatt/1`

Eine Schaltungsdatei hat diese Felder. Die Reihenfolge ist beim Schreiben immer gleich, damit MATLAB und die Web-Version vergleichbare Dateien erzeugen:

```json
{
  "format": "digital-werkstatt/1",
  "title":   { "de": "…", "fr": "…" },
  "inputs":  [ … ],
  "outputs": [ … ],
  "blocks":  [ … ],
  "wires":   [ … ],
  "probes":  [ … ],
  "stimulus": { … },
  "steps": 10
}
```

Beim Einlesen gilt:

- `format` fehlt: Das Programm nimmt `digital-werkstatt/1` an. Jeder andere Wert ergibt den Fehler `dw:io:badFormat`.
- Fehlende Listen (`inputs`, `outputs`, `blocks`, `wires`, `probes`) sind leer.
- Eine Liste mit nur einem Eintrag darf auch als einzelnes Objekt geschrieben sein. Das Programm macht eine Liste daraus.
- `title` darf eine einfache Zeichenkette sein. Sie gilt dann für beide Sprachen.
- Fehlt `stimulus`, ist es leer. `steps` ist freiwillig.

## 2. Die Felder im Einzelnen

### `title`

Zweisprachiger Titel: `{ "de": "Halbaddierer", "fr": "Demi-additionneur" }`.

### `inputs`: Eingänge

| Feld | Bedeutung |
|---|---|
| `id` | Kennung, zum Beispiel `"I1"`. Muss in der Datei eindeutig sein und darf keinen Punkt enthalten. Die App vergibt `I1` bis `I8`. |
| `name` | Anzeigename, zum Beispiel `"S1"`. Fehlt er, gilt die Kennung. Die App erlaubt höchstens 16 Zeichen. |
| `type` | `"switch"` (Schalter, Voreinstellung), `"pushbutton_no"` (Taster, Schließer), `"pushbutton_nc"` (Taster, Öffner), `"clock"` (Taktgeber), `"const"` (Konstante) |
| `period` | nur Taktgeber: Länge einer Periode in Schritten (mindestens 2, Voreinstellung 2; die App bietet 2 bis 64) |
| `high` | nur Taktgeber: Zahl der Schritte mit Pegel 1 je Periode (1 bis `period − 1`, Voreinstellung 1) |
| `value` | nur Konstante: `0` oder `1` |
| `x`, `y` | Platz im Schaltplan (Rasterpunkte). Fehlen sie, ordnet das Programm den Eingang selbst an. |

Der Typ legt die Bedienung und den Ruhepegel fest (Öffner: 1, sonst 0). Wie sich ein Eingang nach dem Ende seines Verlaufs verhält, steht in [Simulationsmodell.md](Simulationsmodell.md).

### `outputs`: Ausgänge (Lampen)

| Feld | Bedeutung |
|---|---|
| `id` | Kennung, zum Beispiel `"Q1"` (die App vergibt `Q1` bis `Q8`) |
| `name` | Anzeigename, zum Beispiel `"K1"`; fehlt er, gilt die Kennung |
| `x`, `y` | Platz im Schaltplan (freiwillig) |

### `blocks`: Bausteine

Gemeinsame Felder: `id` (zum Beispiel `"B1"`; die App vergibt `B1` bis `B99`, höchstens 60 Bausteine), `type`, `x`, `y`. Der Typ bestimmt die weiteren Parameter. Fehlt ein Parameter, gilt die Voreinstellung. Zahlen außerhalb des Bereichs werden auf den Bereich begrenzt.

| `type` | Bedeutung | Parameter (Voreinstellung) |
|---|---|---|
| `and` | UND | `inputs` 2 bis 4 (2), `negated` Liste der negierten Eingänge, zum Beispiel `[2]` |
| `or` | ODER | wie `and` |
| `not` | NICHT | keine |
| `rs` | RS-Flipflop | `priority`: `"reset"` (Voreinstellung), `"set"` oder `"none"` |
| `counter_up` | Vorwärtszähler | `bits` 1 bis 8 (4), `edge` `"rising"` oder `"falling"` (`"rising"`), `start` 0 bis 255 (0), `modulo` 2 bis 256 (2^`bits`), `threshold` 0 bis 255 (keine) |
| `counter_down` | Rückwärtszähler | wie `counter_up` |

Ein unbekannter `type` ergibt den Fehler `dw:sim:unknownBlock`, ein ungültiger Wert bei `priority` oder `edge` den Fehler `dw:sim:badParameter`.

### `wires`: Leitungen

Jede Leitung hat `from` (Quelle) und `to` (Ziel), siehe Abschnitt 3. Ein Eingang eines Bausteins nimmt eine Leitung auf. Stehen mehrere Leitungen zum selben Ziel, gilt die letzte. Ein Ziel, das nicht existiert, ergibt den Fehler `dw:sim:badWire`.

### `probes`: Messpunkte

| Feld | Bedeutung |
|---|---|
| `id` | Kennung, zum Beispiel `"M1"` |
| `name` | Name der Spur im Diagramm; fehlt er, gilt die Kennung |
| `source` | Quelle des Signals, geschrieben wie `from` bei einer Leitung, zum Beispiel `"B1.Q0"` |

### `stimulus`: Eingangsverläufe

Ordnet jeder Eingangs-Kennung eine Zeichenkette aus `0` und `1` zu. Das Zeichen an Stelle k + 1 ist der **Signalpegel** im Schritt k. Bei einem Öffner steht in Ruhe also eine `1`, ein Tastendruck ist eine `0`.

```json
"stimulus": { "I1": "0100011000", "I2": "0001001010" }
```

Fehlt ein Eingang, hat er keinen Verlauf.

### `steps`

Freiwillig. Legt die Zahl der Schritte fest. Ohne diese Angabe gilt die Länge des längsten Verlaufs, ohne Verlauf 16.

## 3. Anschlüsse (Pins) und Leitungen

Ein Anschluss wird als `Baustein.Anschluss` geschrieben, zum Beispiel `B1.2`.

| Baustein | Eingänge | Ausgänge |
|---|---|---|
| `and`, `or` | `1`, `2`, … (so viele wie `inputs`) | `Q` |
| `not` | `1` | `Q` |
| `rs` | `S`, `R` | `Q`, `NQ` |
| `counter_up`, `counter_down` | `C` (Takt), `R` (Rücksetzen) | `Q0` (niedrigstes Bit) bis `Q(bits−1)`, zusätzlich `GE`, wenn `threshold` gesetzt ist |

**Quellen** (`from` und `source`):

- eine Eingangs-Kennung: `"I1"`,
- ein Ausgang eines Bausteins: `"B1.Q"`, `"B1.NQ"`, `"B3.Q2"`,
- Kurzform: `"B1"` bedeutet den **ersten** Ausgang von `B1` (bei Gattern und Flipflops `B1.Q`, beim Zähler `B1.Q0`).

**Ziele** (`to`):

- ein Eingang eines Bausteins: `"B1.2"`, `"B2.S"`, `"B4.C"`,
- eine Ausgangs-Kennung der Schaltung: `"Q1"`.

Ein Eingang, an dem keine Leitung endet, gilt als 0. Ein Ausgang ohne Leitung zeigt immer 0.

**Negierte Eingänge:** `"negated": [2]` an einem UND oder ODER negiert den Eingang 2. Intern ist das ein eigenes NICHT-Glied mit dem Namen `B2.~2` (für den Baustein `B2`). Dieser Name erscheint in der Liste der Signale einer Simulation, aber er darf **nicht** in `wires` oder `probes` verwendet werden. Die Leitung zu einem negierten Eingang schreiben Sie ganz normal, zum Beispiel `{ "from": "I2", "to": "B2.2" }`.

## 4. Beispiele

### Selbsthaltung (aus `shared/examples/3_selbsthaltung.json`)

Das Beispiel enthält den Baustein `B2` (UND) mit negiertem Eingang 2 und eine Rückführung von `B2` auf `B1`.

```json
{
  "format": "digital-werkstatt/1",
  "title": { "de": "Stufe 3: Selbsthaltung mit Gattern", "fr": "Niveau 3 : auto-maintien avec portes" },
  "inputs": [
    { "id": "I1", "name": "S", "type": "switch" },
    { "id": "I2", "name": "R", "type": "switch" }
  ],
  "outputs": [ { "id": "Q1", "name": "Q" } ],
  "blocks": [
    { "id": "B1", "type": "or",  "inputs": 2, "x": 4, "y": 1 },
    { "id": "B2", "type": "and", "inputs": 2, "negated": [2], "x": 9, "y": 1 }
  ],
  "wires": [
    { "from": "I1", "to": "B1.1" },
    { "from": "B2", "to": "B1.2" },
    { "from": "B1", "to": "B2.1" },
    { "from": "I2", "to": "B2.2" },
    { "from": "B2", "to": "Q1" }
  ],
  "probes": [],
  "stimulus": { "I1": "0100011000", "I2": "0001001010" }
}
```

Das Ergebnis für `Q1` ist `0110010000`.

### Zähler mit Schwelle, Konstante, Messpunkt und `steps`

Dieses kurze Beispiel zeigt die Felder, die in den mitgelieferten Dateien nicht vorkommen: `const`, `modulo`, `threshold`, `probes` und `steps`. Ein 3-Bit-Zähler zählt von 0 bis 5 (`modulo` 6). Der Ausgang `GE` ist 1, solange der Zählerstand mindestens 4 ist. Der Messpunkt zeigt das niedrigste Bit.

```json
{
  "format": "digital-werkstatt/1",
  "title": { "de": "Zähler mit Schwelle", "fr": "Compteur avec seuil" },
  "inputs": [
    { "id": "I1", "name": "C", "type": "clock", "period": 2, "high": 1, "x": 0, "y": 2 },
    { "id": "I2", "name": "R", "type": "const", "value": 0, "x": 0, "y": 5 }
  ],
  "outputs": [ { "id": "Q1", "name": "Z≥4", "x": 14, "y": 2 } ],
  "blocks": [
    { "id": "B1", "type": "counter_up", "bits": 3, "edge": "rising", "start": 0,
      "modulo": 6, "threshold": 4, "x": 7, "y": 1 }
  ],
  "wires": [
    { "from": "I1", "to": "B1.C" },
    { "from": "I2", "to": "B1.R" },
    { "from": "B1.GE", "to": "Q1" }
  ],
  "probes": [ { "id": "M1", "name": "Q0", "source": "B1.Q0" } ],
  "stimulus": {},
  "steps": 14
}
```

Die Simulation über 14 Schritte liefert `Q1 = 00000001111000` (der Zählerstand ist im Schritt 7 gleich 4) und `M1 = 01100110011001`. Beide Fassungen liefern dieselben Werte. Die Reihenfolge der Spuren im Diagramm ist immer: Eingänge, Messpunkte, Zähler, Ausgänge.

## 5. Das Übungsformat

Eine Übungsdatei trägt die Kennung `digital-werkstatt-exercise/1` und enthält eine Schaltung (die Musterschaltung) und die Aufgabe.

| Feld | Bedeutung |
|---|---|
| `format` | `"digital-werkstatt-exercise/1"`; jeder andere Wert ergibt den Fehler `dw:exercise:badFormat` |
| `id` | Nummer `"Stufe.Nummer"`, zum Beispiel `"3.2"` |
| `level` | Stufe 1 bis 5 |
| `type` | `"Z"`, `"W"`, `"B"`, `"F"`, `"G"` oder `"D"`; Anzeigebuchstabe in der Liste. Das Verhalten ergibt sich aus `task`. |
| `title`, `text`, `practice` | Titel, Aufgabentext und Praxisbezug, je `{ "de": "…", "fr": "…" }` |
| `hints` | Tipps, je Sprache eine Liste von Zeichenketten. Mindestens zwei, in beiden Sprachen gleich viele. |
| `circuit` | Musterschaltung im Format `digital-werkstatt/1` |
| `stimulus` | Eingangsverläufe der Musterschaltung, wie bei einer Schaltung. Bestimmen auch die Länge des Diagramms. |
| `task` | Aufgabe, siehe unten |

Die Datei heißt `<id>_<kurzer_name>.json`, zum Beispiel `3.2_rs_priority.json`.

### Das Feld `task`

| Feld | Typ | Bedeutung |
|---|---|---|
| `draw` | Liste | Kennungen von Ausgängen (oder Eingängen, Messpunkten), deren Verlauf gezeichnet wird, zum Beispiel `["Q1", "Q2"]` |
| `counters` | Liste | Kennungen von Zählerbausteinen, deren Zählerstände eingetragen werden, zum Beispiel `["B1"]` |
| `find` | Liste | Kennungen von Ausgängen, deren Gleichung aus dem vollständig gezeigten Zeitablaufdiagramm gefunden wird, zum Beispiel `["Q1"]` (Typ G). Die Schaltung wird dabei nicht gezeigt. Die Kontrolle rechnet die eingegebene Gleichung in jedem Schritt nach; die Musterlösung ist die kürzeste Gleichung, die zum Diagramm passt. |
| `table` | `true` | Wahrheitstabelle ausfüllen |
| `build` | `true` | Schaltung bauen; die Musterschaltung dient zur Kontrolle |
| `blocks` | Liste | erlaubte Bausteine bei Bauaufgaben, zum Beispiel `["and", "or", "not"]` |
| `locked` | Liste | Bausteinparameter, die bei Bauaufgaben auf dem Grundwert bleiben müssen, zum Beispiel `["modulo"]` (4.5, 4.6: das Rücksetzen soll mit einem UND-Glied gebaut werden). Setzt die Lösung einen davon, ist die Kontrolle nicht bestanden. |
| `test` | Verläufe | verdeckter Testverlauf für Bauaufgaben mit Speicher oder Zähler, aufgebaut wie `stimulus` |
| `faulty` | Schaltung | fehlerhafte Schaltung bei einer Fehlersuche, im Format `digital-werkstatt/1` |
| `free` | `true` | freie Aufgabe ohne Kontrolle |

Ohne `task` (oder mit `{}`) ist die Übung eine Vorführung. Die **Lösung** steht nicht in der Datei. Das Programm berechnet sie durch Simulation der Musterschaltung. Die Listen `draw`, `counters`, `find` und `blocks` dürfen auch als einzelne Zeichenkette geschrieben sein.

### Beispiel: Übung 3.2 (aus `shared/exercises/3.2_rs_priority.json`)

```json
{
  "format": "digital-werkstatt-exercise/1",
  "id": "3.2",
  "level": 3,
  "type": "Z",
  "title": { "de": "RS-Flipflop: Vorrang vergleichen", "fr": "Bascule RS : comparer les priorités" },
  "text": {
    "de": "Zwei RS-Flipflops erhalten dieselben Signale S und R. Das obere ist rücksetzdominant, das untere setzdominant. Zeichne die Verläufe von Q1 und Q2. Achte besonders auf die Schritte, in denen S und R gleichzeitig 1 sind.",
    "fr": "Deux bascules RS reçoivent les mêmes signaux S et R. Celle du haut est à priorité de remise à zéro, celle du bas à priorité de mise à un. Trace les chronogrammes de Q1 et Q2. Observe surtout les pas où S et R valent 1 en même temps."
  },
  "hints": {
    "de": [ "Ein Flipflop speichert: Ohne Signal an S und R bleibt Q, wie es war.",
            "S = 1 setzt Q auf 1, R = 1 setzt Q auf 0.",
            "Bei S = R = 1 gewinnt beim rücksetzdominanten Flipflop R (Q = 0), beim setzdominanten S (Q = 1)." ],
    "fr": [ "Une bascule mémorise : sans signal sur S et R, Q garde son état.",
            "S = 1 met Q à 1, R = 1 remet Q à 0.",
            "Si S = R = 1, c’est R qui l’emporte pour la bascule à priorité de remise à zéro (Q = 0) et S pour la bascule à priorité de mise à un (Q = 1)." ]
  },
  "practice": {
    "de": "Bei Maschinen muss „Aus“ immer gewinnen: Motorsteuerungen sind deshalb rücksetzdominant. Eine Störmeldung, die nicht verloren gehen darf, wird setzdominant gespeichert.",
    "fr": "Sur une machine, l’arrêt doit toujours l’emporter : les commandes de moteur sont donc à priorité de remise à zéro. Un défaut qui ne doit pas se perdre est mémorisé à priorité de mise à un."
  },
  "circuit": {
    "format": "digital-werkstatt/1",
    "title": { "de": "RS-Flipflop: Vorrang vergleichen", "fr": "Bascule RS : comparer les priorités" },
    "inputs":  [ { "id": "I1", "name": "S", "type": "switch", "x": 0, "y": 2 },
                 { "id": "I2", "name": "R", "type": "switch", "x": 0, "y": 8 } ],
    "outputs": [ { "id": "Q1", "name": "Q1", "x": 14, "y": 2 },
                 { "id": "Q2", "name": "Q2", "x": 14, "y": 7 } ],
    "blocks":  [ { "id": "B1", "type": "rs", "priority": "reset", "x": 7, "y": 1 },
                 { "id": "B2", "type": "rs", "priority": "set",   "x": 7, "y": 6 } ],
    "wires":   [ { "from": "I1", "to": "B1.S" }, { "from": "I2", "to": "B1.R" },
                 { "from": "I1", "to": "B2.S" }, { "from": "I2", "to": "B2.R" },
                 { "from": "B1.Q", "to": "Q1" }, { "from": "B2.Q", "to": "Q2" } ]
  },
  "stimulus": { "I1": "0100011000", "I2": "0001001010" },
  "task": { "draw": [ "Q1", "Q2" ] }
}
```

### Weitere `task`-Beispiele aus den mitgelieferten Übungen

| Übung | `task` |
|---|---|
| 1.1 (Vorführung) | `{}` |
| 1.5 (Wahrheitstabelle) | `{ "table": true }` |
| 1.6 (bauen, ohne Speicher) | `{ "build": true, "blocks": ["and", "or", "not"] }` |
| 3.4 (bauen, mit Speicher) | `{ "build": true, "blocks": ["and", "or", "not"], "test": { "I1": "0100011100100", "I2": "0001001001110" } }` |
| 4.3 (Zähler) | `{ "draw": ["Q1", "Q2", "Q3", "Q4"], "counters": ["B1"] }` |
| 2.8 (Fehlersuche) | `{ "faulty": { … Schaltung mit einem falschen Gatter … }, "build": true, "blocks": ["and", "or", "not"] }` |
| 5.4 (freie Aufgabe) | `{ "free": true }` |

Wie Sie eine eigene Übung anlegen und was die Tests dabei verlangen, steht im [Lehrerhandbuch](Lehrerhandbuch.md), Abschnitt 7.

## 6. Weitere Dateien

| Datei | Inhalt |
|---|---|
| `shared/reference/R1_….json` bis `R6_….json` | Referenzfälle: `id`, `title`, `circuit`, `stimulus` und `expect` (`signals`: erwartete Verläufe je Signal; `counters`: erwartete Zählerstände je Zähler; `unstable`: je Schritt `0` oder `1`). Siehe [Simulationsmodell.md](Simulationsmodell.md). |
| `shared/catalog.json` | Liste der Übungen, Beispiele und Sprachen für die Web-Version. Wird mit `node web/tools/catalog.mjs` aus den Ordnern erzeugt und nicht von Hand bearbeitet. |
| `shared/i18n/de.json`, `shared/i18n/fr.json` | alle Texte der Oberfläche und der PDF-Dateien, mit gleichen Schlüsseln in beiden Sprachen |
| `shared/version.json` | Name, Versionsnummer und Formatkennung |
| `config/dw-config.json` | Schule, Logo, Akzentfarbe und Standardsprache (siehe [Lehrerhandbuch](Lehrerhandbuch.md), Abschnitt 5) |
