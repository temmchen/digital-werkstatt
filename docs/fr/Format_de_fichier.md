# Digital-Werkstatt – Format de fichier

Toutes les données de la Digital-Werkstatt existent sous forme de fichiers JSON (JSON signifie *JavaScript Object Notation*, un format texte simple que tout éditeur de texte ouvre). Les fichiers sont codés en UTF-8 (UTF-8 est un codage de caractères qui contient aussi les caractères accentués et des signes comme ∧, ∨ et ¬).

Deux formats sont importants :

| Format | Identifiant | Contenu | Dossier |
|---|---|---|---|
| Circuit | `digital-werkstatt/1` | entrées, sorties, blocs, liaisons, points de mesure, tracés des entrées | `shared/examples/` ; aussi tout fichier créé avec `Enregistrer …` ou `Circuit (JSON)` |
| Exercice | `digital-werkstatt-exercise/1` | textes, indices, circuit de référence, tâche | `shared/exercises/` |

L’application MATLAB et la version web lisent les mêmes fichiers. Les règles de lecture se trouvent dans `+dw/+io/normalizeCircuit.m` (MATLAB) et dans `web/js/core/circuit.js` (JavaScript).

## Contenu

1. [Le format de circuit `digital-werkstatt/1`](#1-le-format-de-circuit-digital-werkstatt1)
2. [Les champs un par un](#2-les-champs-un-par-un)
3. [Connexions (broches) et liaisons](#3-connexions-broches-et-liaisons)
4. [Exemples](#4-exemples)
5. [Le format d’exercice](#5-le-format-dexercice)
6. [Autres fichiers](#6-autres-fichiers)

---

## 1. Le format de circuit `digital-werkstatt/1`

Un fichier de circuit a les champs suivants. À l’écriture, l’ordre est toujours le même, pour que MATLAB et la version web produisent des fichiers comparables :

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

À la lecture :

- `format` manque : le programme suppose `digital-werkstatt/1`. Toute autre valeur donne l’erreur `dw:io:badFormat`.
- Les listes manquantes (`inputs`, `outputs`, `blocks`, `wires`, `probes`) sont vides.
- Une liste à un seul élément peut aussi être écrite comme un objet isolé. Le programme en fait une liste.
- `title` peut être une simple chaîne. Elle vaut alors pour les deux langues.
- Si `stimulus` manque, il est vide. `steps` est facultatif.

## 2. Les champs un par un

### `title`

Titre bilingue : `{ "de": "Halbaddierer", "fr": "Demi-additionneur" }`.

### `inputs` : entrées

| Champ | Signification |
|---|---|
| `id` | Identifiant, par exemple `"I1"`. Doit être unique dans le fichier et ne doit pas contenir de point. L’application attribue `I1` à `I8`. |
| `name` | Nom affiché, par exemple `"S1"`. S’il manque, l’identifiant est utilisé. L’application accepte 16 caractères au plus. |
| `type` | `"switch"` (interrupteur, réglage de départ), `"pushbutton_no"` (bouton-poussoir à fermeture), `"pushbutton_nc"` (bouton-poussoir à ouverture), `"clock"` (horloge), `"const"` (constante) |
| `period` | horloge seulement : longueur d’une période en pas (au moins 2, 2 par défaut ; l’application propose 2 à 64) |
| `high` | horloge seulement : nombre de pas au niveau 1 par période (1 à `period − 1`, 1 par défaut) |
| `value` | constante seulement : `0` ou `1` |
| `x`, `y` | place dans le logigramme (points de la grille). S’ils manquent, le programme place l’entrée lui-même. |

Le type fixe la commande et le niveau de repos (bouton-poussoir à ouverture : 1, sinon 0). Le comportement d’une entrée après la fin de son tracé est décrit dans [Modele_de_simulation.md](Modele_de_simulation.md).

### `outputs` : sorties (lampes)

| Champ | Signification |
|---|---|
| `id` | Identifiant, par exemple `"Q1"` (l’application attribue `Q1` à `Q8`) |
| `name` | Nom affiché, par exemple `"K1"` ; s’il manque, l’identifiant est utilisé |
| `x`, `y` | place dans le logigramme (facultatif) |

### `blocks` : blocs

Champs communs : `id` (par exemple `"B1"` ; l’application attribue `B1` à `B99`, 60 blocs au plus), `type`, `x`, `y`. Le type détermine les autres paramètres. Si un paramètre manque, la valeur par défaut s’applique. Les nombres hors du domaine sont ramenés dans le domaine.

| `type` | Signification | Paramètres (valeur par défaut) |
|---|---|---|
| `and` | ET | `inputs` 2 à 4 (2), `negated` liste des entrées inversées, par exemple `[2]` |
| `or` | OU | comme `and` |
| `not` | NON | aucun |
| `rs` | bascule RS | `priority` : `"reset"` (par défaut), `"set"` ou `"none"` |
| `counter_up` | compteur | `bits` 1 à 8 (4), `edge` `"rising"` ou `"falling"` (`"rising"`), `start` 0 à 255 (0), `modulo` 2 à 256 (2^`bits`), `threshold` 0 à 255 (aucun) |
| `counter_down` | décompteur | comme `counter_up` |

Un `type` inconnu donne l’erreur `dw:sim:unknownBlock`, une valeur non valable pour `priority` ou `edge` l’erreur `dw:sim:badParameter`.

### `wires` : liaisons

Chaque liaison a `from` (source) et `to` (destination), voir la section 3. Une entrée de bloc accepte une seule liaison. Si plusieurs liaisons mènent à la même destination, c’est la dernière qui compte. Une destination qui n’existe pas donne l’erreur `dw:sim:badWire`.

### `probes` : points de mesure

| Champ | Signification |
|---|---|
| `id` | Identifiant, par exemple `"M1"` |
| `name` | Nom de la ligne dans le chronogramme ; s’il manque, l’identifiant est utilisé |
| `source` | Source du signal, écrite comme `from` d’une liaison, par exemple `"B1.Q0"` |

### `stimulus` : tracés des entrées

Associe à chaque identifiant d’entrée une chaîne de `0` et de `1`. Le caractère à la position k + 1 est le **niveau du signal** au pas k. Pour un bouton-poussoir à ouverture, au repos, on trouve donc un `1`, et un appui est un `0`.

```json
"stimulus": { "I1": "0100011000", "I2": "0001001010" }
```

Si une entrée manque, elle n’a pas de tracé.

### `steps`

Facultatif. Fixe le nombre de pas. Sans cette indication, c’est la longueur du plus long tracé qui s’applique, et 16 s’il n’y a aucun tracé.

## 3. Connexions (broches) et liaisons

Une connexion s’écrit `bloc.connexion`, par exemple `B1.2`.

| Bloc | Entrées | Sorties |
|---|---|---|
| `and`, `or` | `1`, `2`, … (autant que `inputs`) | `Q` |
| `not` | `1` | `Q` |
| `rs` | `S`, `R` | `Q`, `NQ` |
| `counter_up`, `counter_down` | `C` (horloge), `R` (remise à zéro) | `Q0` (bit de poids faible) à `Q(bits−1)`, en plus `GE` si `threshold` est fixé |

**Sources** (`from` et `source`) :

- un identifiant d’entrée : `"I1"`,
- une sortie de bloc : `"B1.Q"`, `"B1.NQ"`, `"B3.Q2"`,
- forme courte : `"B1"` désigne la **première** sortie de `B1` (`B1.Q` pour les portes et les bascules, `B1.Q0` pour le compteur).

**Destinations** (`to`) :

- une entrée de bloc : `"B1.2"`, `"B2.S"`, `"B4.C"`,
- un identifiant de sortie du circuit : `"Q1"`.

Une entrée où aucune liaison n’aboutit vaut 0. Une sortie sans liaison affiche toujours 0.

**Entrées inversées :** `"negated": [2]` sur un ET ou un OU inverse l’entrée 2. En interne, c’est une porte NON à part, appelée `B2.~2` (pour le bloc `B2`). Ce nom apparaît dans la liste des signaux d’une simulation, mais il ne doit **pas** être utilisé dans `wires` ni dans `probes`. Vous écrivez la liaison vers une entrée inversée tout à fait normalement, par exemple `{ "from": "I2", "to": "B2.2" }`.

## 4. Exemples

### Auto-maintien (de `shared/examples/3_selbsthaltung.json`)

L’exemple contient le bloc `B2` (ET) avec l’entrée 2 inversée et un rebouclage de `B2` vers `B1`.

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

Le résultat pour `Q1` est `0110010000`.

### Compteur avec seuil, constante, point de mesure et `steps`

Cet exemple court montre les champs qui n’apparaissent pas dans les fichiers fournis : `const`, `modulo`, `threshold`, `probes` et `steps`. Un compteur 3 bits compte de 0 à 5 (`modulo` 6). La sortie `GE` vaut 1 tant que la valeur du compteur est au moins 4. Le point de mesure montre le bit de poids faible.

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

La simulation sur 14 pas donne `Q1 = 00000001111000` (la valeur du compteur est 4 au pas 7) et `M1 = 01100110011001`. Les deux versions donnent les mêmes valeurs. L’ordre des lignes dans le chronogramme est toujours : entrées, points de mesure, compteurs, sorties.

## 5. Le format d’exercice

Un fichier d’exercice porte l’identifiant `digital-werkstatt-exercise/1` et contient un circuit (le circuit de référence) et la tâche.

| Champ | Signification |
|---|---|
| `format` | `"digital-werkstatt-exercise/1"` ; toute autre valeur donne l’erreur `dw:exercise:badFormat` |
| `id` | numéro `"niveau.numéro"`, par exemple `"3.2"` |
| `level` | niveau 1 à 5 |
| `type` | `"Z"`, `"W"`, `"B"`, `"F"`, `"G"` ou `"D"` ; lettre affichée dans la liste. Le comportement résulte de `task`. |
| `title`, `text`, `practice` | titre, énoncé et lien avec la pratique, chacun `{ "de": "…", "fr": "…" }` |
| `hints` | indices, une liste de chaînes par langue. Au moins deux, en nombre égal dans les deux langues. |
| `circuit` | circuit de référence au format `digital-werkstatt/1` |
| `stimulus` | tracés des entrées du circuit de référence, comme pour un circuit. Ils fixent aussi la longueur du chronogramme. |
| `task` | tâche, voir plus bas |

Le fichier s’appelle `<id>_<nom_court>.json`, par exemple `3.2_rs_priority.json`.

### Le champ `task`

| Champ | Type | Signification |
|---|---|---|
| `draw` | liste | identifiants de sorties (ou d’entrées, de points de mesure) dont le tracé est à dessiner, par exemple `["Q1", "Q2"]` |
| `counters` | liste | identifiants de blocs compteurs dont on note les valeurs, par exemple `["B1"]` |
| `find` | liste | identifiants des sorties dont l’équation est à trouver à partir du chronogramme entièrement affiché, par exemple `["Q1"]` (genre G). Le circuit n’est pas montré. Le contrôle recalcule l’équation saisie à chaque pas ; le corrigé est l’équation la plus courte qui convient au chronogramme. |
| `table` | `true` | compléter la table de vérité |
| `build` | `true` | construire le circuit ; le circuit de référence sert au contrôle |
| `blocks` | liste | blocs permis pour les exercices de construction, par exemple `["and", "or", "not"]` |
| `locked` | liste | paramètres de bloc qui doivent garder leur valeur par défaut dans les exercices de construction, par exemple `["modulo"]` (4.5, 4.6 : la remise à zéro doit être réalisée avec une porte ET). Si la solution en modifie un, le contrôle échoue. |
| `test` | tracés | tracé de test caché pour les exercices de construction avec mémoire ou compteur, construit comme `stimulus` |
| `faulty` | circuit | circuit défectueux pour une recherche de défaut, au format `digital-werkstatt/1` |
| `free` | `true` | exercice libre sans contrôle |

Sans `task` (ou avec `{}`), l’exercice est une démonstration. Le **corrigé** ne figure pas dans le fichier. Le programme le calcule en simulant le circuit de référence. Les listes `draw`, `counters`, `find` et `blocks` peuvent aussi s’écrire comme une simple chaîne.

### Exemple : exercice 3.2 (de `shared/exercises/3.2_rs_priority.json`)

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

### Autres exemples de `task` tirés des exercices fournis

| Exercice | `task` |
|---|---|
| 1.1 (démonstration) | `{}` |
| 1.5 (table de vérité) | `{ "table": true }` |
| 1.6 (construire, sans mémoire) | `{ "build": true, "blocks": ["and", "or", "not"] }` |
| 3.4 (construire, avec mémoire) | `{ "build": true, "blocks": ["and", "or", "not"], "test": { "I1": "0100011100100", "I2": "0001001001110" } }` |
| 4.3 (compteur) | `{ "draw": ["Q1", "Q2", "Q3", "Q4"], "counters": ["B1"] }` |
| 2.8 (recherche de défaut) | `{ "faulty": { … circuit avec une porte fausse … }, "build": true, "blocks": ["and", "or", "not"] }` |
| 5.4 (exercice libre) | `{ "free": true }` |

Comment créer un exercice personnel et ce que les tests exigent : voir le [Manuel de l’enseignant](Manuel_enseignant.md), section 7.

## 6. Autres fichiers

| Fichier | Contenu |
|---|---|
| `shared/reference/R1_….json` à `R6_….json` | cas de référence : `id`, `title`, `circuit`, `stimulus` et `expect` (`signals` : tracés attendus par signal ; `counters` : valeurs attendues par compteur ; `unstable` : pour chaque pas `0` ou `1`). Voir [Modele_de_simulation.md](Modele_de_simulation.md). |
| `shared/catalog.json` | liste des exercices, des exemples et des langues pour la version web. Créée avec `node web/tools/catalog.mjs` à partir des dossiers, non modifiée à la main. |
| `shared/i18n/de.json`, `shared/i18n/fr.json` | tous les textes de l’interface et des fichiers PDF, avec les mêmes clés dans les deux langues |
| `shared/version.json` | nom, numéro de version et identifiant de format |
| `config/dw-config.json` | école, logo, couleur d’accent et langue par défaut (voir le [Manuel de l’enseignant](Manuel_enseignant.md), section 5) |
