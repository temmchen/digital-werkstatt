# Digital-Werkstatt – Modèle de simulation

Ce document décrit comment la Digital-Werkstatt calcule. Il s’adresse aux enseignants et aux élèves qui veulent savoir exactement pourquoi un chronogramme a l’aspect qu’il a. Toutes les indications valent de la même façon pour l’application MATLAB et pour la version web.

Le calcul se trouve dans le dossier `+dw/+sim` (MATLAB) et dans `web/js/core/` (JavaScript). Les blocs se trouvent dans `+dw/+blocks` et dans `web/js/core/blocks.js`.

## Contenu

1. [Pas](#1-pas)
2. [Cycles delta à l’intérieur d’un pas](#2-cycles-delta-à-lintérieur-dun-pas)
3. [Indépendance de l’ordre](#3-indépendance-de-lordre)
4. [Instable : la limite de 200 cycles](#4-instable--la-limite-de-200-cycles)
5. [Fronts](#5-fronts)
6. [Entrées après la fin d’un tracé](#6-entrées-après-la-fin-dun-tracé)
7. [Les blocs](#7-les-blocs)
8. [Entrées inversées](#8-entrées-inversées)
9. [Égalité de MATLAB et de JavaScript](#9-égalité-de-matlab-et-de-javascript)
10. [Les cas de référence R1 à R6](#10-les-cas-de-référence-r1-à-r6)

---

## 1. Pas

Le temps est divisé en **pas**, numérotés **k = 0, 1, 2, …** Ce n’est pas du temps physique. Un pas est un instant où les entrées ont un niveau fixe et où le circuit se stabilise.

Le tracé d’une entrée est une chaîne de `0` et de `1`. Le caractère à la position k + 1 est le niveau au pas k. Le tracé `0110` signifie : k = 0 : 0, k = 1 : 1, k = 2 : 1, k = 3 : 0.

La simulation se déroule ainsi :

1. L’état initial est fixé : tous les signaux valent 0, chaque bascule RS a Q = 0, chaque compteur est à sa valeur initiale.
2. Pour chaque pas k, les niveaux des entrées sont fixés.
3. Le circuit calcule ensuite en **cycles delta**, jusqu’à ce que plus rien ne change (section 2).
4. Les valeurs alors valables sont le résultat du pas k. Le pas k + 1 commence avec cet état.

Le pas k = 0 est le pas de mise en régime : le circuit se règle sur les niveaux initiaux. Il n’y a pas de front dans ce pas (section 5).

Le nombre de pas d’une exécution est déterminé dans cet ordre : l’indication `'Steps'` dans un script, sinon le champ `steps` du circuit, sinon la longueur du plus long tracé d’entrée, sinon 16 pas.

## 2. Cycles delta à l’intérieur d’un pas

Une vraie porte a besoin d’un court instant avant que sa sortie réagisse à un changement à l’entrée. La Digital-Werkstatt imite cela avec des **cycles delta**. Un cycle delta est une unité de temps minuscule qui n’apparaît pas à l’affichage.

**Règle :** À chaque cycle delta, **tous les blocs sont calculés en même temps**, à partir des valeurs du cycle delta **précédent**. Chaque bloc retarde donc d’exactement un cycle delta.

Exemple : deux portes NON l’une derrière l’autre (B1 est reliée à A, B2 à B1). L’entrée A vaut 0, le circuit est stable : B1 = 1, B2 = 0. Au pas suivant, A passe à 1 :

| Cycle delta | A | B1 | B2 | Remarque |
|---|---|---|---|---|
| avant | 0 | 1 | 0 | stable |
| 1 | 1 | 0 | 0 | B1 réagit à A. B2 voit encore l’ancien B1 = 1. |
| 2 | 1 | 0 | 1 | B2 réagit au nouveau B1. |
| 3 | 1 | 0 | 1 | plus rien ne change : **stable** |

Le résultat du pas est B2 = 1. Les valeurs intermédiaires ne se voient pas dans le chronogramme. Elles comptent quand des signaux se dépassent (courses critiques) ou quand un rebouclage ne se stabilise pas.

Le pas se termine quand, au dernier cycle delta, ni un signal ni un contenu de mémoire (bascule RS, valeur du compteur) n’a changé.

Une entrée de bloc non reliée vaut 0. Une sortie du circuit non reliée affiche toujours 0.

## 3. Indépendance de l’ordre

Comme chaque cycle delta ne lit que les valeurs du cycle précédent, l’ordre dans lequel les blocs figurent dans le fichier du circuit ou sont calculés n’a aucune importance. Le résultat est **univoque** (déterministe). Un test inverse la liste des blocs pour chaque cas de référence et vérifie que les mêmes valeurs en sortent (test `orderIndependent`).

## 4. Instable : la limite de 200 cycles

Certains circuits ne se stabilisent jamais. Exemple : la sortie d’une porte NON est reliée à sa propre entrée. La sortie change à chaque cycle delta entre 0 et 1.

- Après **200 cycles delta** sans stabilisation, le calcul s’arrête. Le pas est considéré comme **instable**.
- Dans le chronogramme, seuls sont **hachurés** les signaux qui ont encore changé pendant les **8 derniers cycles delta**. Les signaux non concernés ne sont pas marqués.
- Le niveau affiché est la valeur après le 200ᵉ cycle delta. Il ne dit rien sur le circuit.
- Le pas suivant commence avec cet état.
- Le programme indique : *instable : le circuit ne trouve pas d’état stable à ce pas.*

Lors du contrôle d’un exercice de construction, un pas instable du circuit de l’élève compte toujours comme faux.

## 5. Fronts

Un **front** est un changement de niveau à l’entrée d’horloge `C` d’un compteur :

- **montant** : de 0 à 1,
- **descendant** : de 1 à 0.

Le front est détecté **entre deux cycles delta** : le compteur compare le niveau en `C` avec celui qu’il a vu au cycle delta précédent. Cela vaut aussi d’un pas à l’autre : le dernier cycle delta du pas k − 1 est le cycle « précédent » pour le premier cycle delta du pas k.

**Au pas k = 0, il n’y a pas de front.** Le circuit ne fait que s’y régler. Si une horloge vaut déjà 1 au pas 0, on ne compte pas. Le compteur commence à sa valeur initiale, et le premier front ne peut avoir lieu qu’au pas k = 1 au plus tôt.

Comme les fronts sont détectés entre cycles delta, une courte valeur intermédiaire à l’intérieur d’un pas (par exemple à la sortie d’une porte qui produit l’horloge) peut aussi compter comme front. On ne la voit pas dans le chronogramme, mais on voit la valeur du compteur.

Le chronogramme marque les fronts, sur le signal qui alimente l’entrée d’horloge d’un compteur, par une petite flèche (vers le haut pour un front montant, vers le bas pour un front descendant).

## 6. Entrées après la fin d’un tracé

Le tracé d’une entrée peut être plus court que la simulation. À partir de sa fin, selon le type d’entrée, on a :

| Type d’entrée | Niveau après la fin du tracé |
|---|---|
| **Interrupteur** | reste au dernier niveau du tracé (0 pour un tracé vide) |
| **Bouton-poussoir à fermeture** | revient au repos : 0 |
| **Bouton-poussoir à ouverture** | revient au repos : 1 |
| **Horloge** | continue selon sa période |
| **Constante** | garde sa valeur (0 ou 1) |

L’horloge a les paramètres `period` (longueur d’une période en pas, au moins 2) et `high` (nombre de pas au niveau 1 à la fin de la période, au moins 1 et au plus `period − 1`). Son niveau au pas k est 1 si `mod(k, period) >= period − high`. Une horloge commence donc par 0. Avec `period` = 2 et `high` = 1, on obtient 0, 1, 0, 1, …

Tant qu’un tracé existe, c’est lui qui l’emporte, même pour les horloges et les constantes. C’est pourquoi les fichiers d’exercice contiennent pour une horloge le tracé écrit en toutes lettres, par exemple `"0101010101…"`.

Lors de l’utilisation (établi, atelier), chaque pas fixe les niveaux. Un clic sur un bouton-poussoir produit une impulsion d’un pas : le niveau change pendant un pas, puis le bouton revient au repos. Les niveaux sont enregistrés comme tracé. Avec ce tracé, la simulation peut être répétée exactement plus tard (par exemple pour l’export).

Dans les scripts : si vous nommez au moins une entrée avec un tracé dans `dw.run`, ces indications remplacent **tous** les tracés enregistrés dans le circuit. Les entrées sans indication propre n’ont alors aucun tracé et se comportent selon le tableau ci-dessus (interrupteur 0, bouton-poussoir à ouverture 1, l’horloge tourne).

## 7. Les blocs

### ET et OU

- Deux à quatre entrées (`inputs`), une sortie `Q`.
- ET : `Q = 1` si **toutes** les entrées valent 1. OU : `Q = 1` si **au moins une** entrée vaut 1.
- Chaque entrée peut être inversée (section 8).

### NON

- Une entrée `1`, une sortie `Q`. `Q` est le contraire de l’entrée.

### Bascule RS

Mémoire commandée par niveau, avec les entrées `S` (mise à un) et `R` (remise à zéro) et les sorties `Q` et `NQ` (le contraire de `Q`). L’état de `Q` commence à 0.

| S | R | Effet |
|---|---|---|
| 0 | 0 | `Q` reste comme avant |
| 1 | 0 | `Q` passe à 1 |
| 0 | 1 | `Q` passe à 0 |
| 1 | 1 | dépend de la **priorité** |

La priorité (`priority`) décide si S = R = 1 :

- `reset` (à priorité de remise à zéro) : R l’emporte, `Q` passe à 0. C’est le réglage de départ.
- `set` (à priorité de mise à un) : S l’emporte, `Q` passe à 1.
- `none` (sans priorité) : état interdit. `Q` et `NQ` valent tous deux 0. Le pas est marqué comme **interdit** (hachures, message *état interdit : S et R valent 1 en même temps.*). La mémoire ne conserve pas son état dans ce cas : elle est ensuite à 0.

La bascule réagit aux **niveaux**, pas aux fronts. Avec `reset` et `set`, il n’y a pas d’état interdit.

### Compteur et décompteur

Un compteur a les entrées `C` (horloge) et `R` (remise à zéro) et les sorties `Q0` (bit de poids faible) à `Q(n−1)`. Paramètres :

| Paramètre | Signification | Domaine |
|---|---|---|
| `bits` | nombre de bits *n* | 1 à 8 |
| `edge` | compte sur `rising` (montant) ou `falling` (descendant) | – |
| `start` | valeur initiale (valeur du compteur après la remise à zéro et au début) | 0 à 255 |
| `modulo` | nombre de valeurs du compteur : il compte 0, 1, …, `modulo − 1`, puis revient à 0 | 2 à 256, au plus 2^`bits` (sans indication : 2^`bits`) |
| `threshold` | facultatif : seuil. Il y a une sortie supplémentaire `GE`, qui vaut 1 tant que la valeur du compteur est ≥ seuil | 0 à 255 |

Règles :

- **À un front sur `C`**, la valeur du compteur augmente de 1 (compteur) ou diminue de 1 (décompteur), chaque fois *modulo*. Le décompteur passe de 0 à `modulo − 1`.
- **Remise à zéro :** tant que `R` = 1, le compteur reste à sa valeur initiale. La remise à zéro est commandée par niveau et a la **priorité** sur l’horloge : un front en `C` avec `R` = 1 ne compte pas.
- `start` est pris modulo `modulo` (`start` modulo `modulo`).
- Les sorties `Q0` à `Q(n−1)` sont les bits de la valeur du compteur.
- Dans le chronogramme, la valeur du compteur apparaît comme ligne à part `Z`.

Un compteur remis à zéro par une porte ET (par exemple un compteur décimal remis à zéro à la valeur 10) n’atteint la valeur 10 qu’**à l’intérieur** d’un pas. La porte ET la détecte à un cycle delta ultérieur et remet à zéro. La valeur 10 n’apparaît pas dans le chronogramme : on voit 9, puis 0. Autre possibilité : réglez `modulo` = 10 sur le compteur. Il compte alors de 0 à 9 sans détour.

## 8. Entrées inversées

Pour ET et OU, chaque entrée peut être **inversée** (paramètre `negated` ; sur le dessin, un cercle à l’entrée). Une entrée inversée est une **porte NON à part** devant l’entrée, avec **son propre retard** d’un cycle delta. En interne, elle s’appelle par exemple `B2.~2` (entrée inversée 2 du bloc `B2`).

La raison : un circuit avec une entrée inversée se comporte ainsi exactement comme le même circuit avec une porte NON dessinée à part. Les deux dessins donnent le même résultat. Sans cette règle, l’auto-maintien (cas de référence R3) pouvait par exemple devenir inutilement « instable » au pas où S et R passent en même temps de 1 à 0, alors que le dessin avec sa propre porte NON est stable.

Le nom `B2.~2` n’apparaît que dans la liste des signaux (`sigNames`). Il ne doit pas être utilisé dans les liaisons (`wires`).

## 9. Égalité de MATLAB et de JavaScript

La version web calcule **bit pour bit** comme l’application MATLAB : pour le même circuit et le même tracé, les deux donnent les mêmes valeurs dans chaque signal et dans chaque valeur du compteur et marquent les mêmes pas comme instables.

Voici comment cela est garanti :

- Les deux versions lisent **les mêmes** fichiers : circuits, exercices et cas de référence du dossier `shared/`.
- Les deux versions utilisent les mêmes nombres et les mêmes règles (200 cycles delta, 8 cycles pour les hachures, fronts à partir de k = 1, entrées inversées comme portes NON séparées).
- Les **cas de référence** R1 à R6 (section 10) sont des fichiers avec la réponse attendue. Les tests MATLAB (`tests/TestReference.m`) et les tests JavaScript (`web/test/core.test.mjs`) lisent ces fichiers et vérifient chaque signal, chaque valeur du compteur et chaque instabilité. Si une version s’écarte, son test échoue.
- Pour tous les exercices, les tests comparent le corrigé avec le contrôle.

Qui ajoute de nouveaux blocs doit les intégrer dans les deux versions et les couvrir par un cas de référence.

## 10. Les cas de référence R1 à R6

Les fichiers se trouvent dans `shared/reference/`. Chacun contient `circuit`, `stimulus` et `expect` (signaux attendus sous forme de chaînes de 0 et de 1, valeurs du compteur attendues sous forme de liste de nombres, et `unstable` avec un 0 ou un 1 par pas).

| Cas | Fichier | Ce qu’il vérifie |
|---|---|---|
| **R1** Portes de base | `R1_gates.json` | ET, OU et NON, avec chacune des quatre combinaisons de deux entrées : la logique pure. |
| **R2** Bascule RS, priorité | `R2_rs_flipflop.json` | Deux bascules RS (à priorité de remise à zéro et de mise à un) avec les mêmes entrées : mise à un, maintien, remise à zéro, comportement pour S = R = 1 et sortie `NQ`. |
| **R3** Auto-maintien avec portes | `R3_latch.json` | Un auto-maintien fait de OU et de ET avec entrée inversée et rebouclage, y compris pour le pas où S et R sont relâchés en même temps : l’interaction des cycles delta et de l’entrée inversée. |
| **R4** Compteur 4 bits | `R4_counters.json` | Compteur et décompteur sur la même horloge : comptage seulement sur front montant, pas de front au pas 0, le décompteur passe de 0 à 15, bits `Q0` à `Q3`. |
| **R5** Compteur décimal avec logique de remise à zéro | `R5_modulo10.json` | Un compteur remis à zéro par une porte ET à la valeur 10 : remise à zéro prioritaire, interaction de plusieurs blocs en cycles delta ; la valeur 10 n’apparaît jamais dans le tracé. |
| **R6** Porte NON rebouclée | `R6_unstable.json` | Un circuit qui ne se stabilise jamais : chaque pas doit compter comme instable (limite de 200 cycles delta). |

Une courte description se trouve aussi dans `shared/reference/README.md`.
