# Digital-Werkstatt – Manuel de l’enseignant

Ce manuel s’adresse aux enseignants qui utilisent la Digital-Werkstatt (l’atelier numérique) dans le cours de technique numérique (lycée technique). Les élèves disposent du [Cahier de l’élève](Cahier_eleve.md). Le modèle de simulation est décrit dans [Modele_de_simulation.md](Modele_de_simulation.md), les formats de fichier dans [Format_de_fichier.md](Format_de_fichier.md).

> **Remarque sur la marque :** La Digital-Werkstatt n’est pas un produit de Siemens et n’a aucun lien avec Siemens. Des termes tels que LOGO! ne sont pas utilisés. Les blocs s’appellent ET, OU, NON, bascule RS, compteur et décompteur ; leurs symboles suivent la normalisation de la CEI (*Commission électrotechnique internationale*).

## Contenu

1. [Vue d’ensemble](#1-vue-densemble)
2. [Utilisation en classe](#2-utilisation-en-classe)
3. [MATLAB et MATLAB Online](#3-matlab-et-matlab-online)
4. [La version web](#4-la-version-web)
5. [Réglages](#5-réglages)
6. [Protection des données](#6-protection-des-données)
7. [Créer ses propres exercices](#7-créer-ses-propres-exercices)
8. [L’interface de script](#8-linterface-de-script)
9. [Aperçu des 37 exercices](#9-aperçu-des-37-exercices)
10. [Tests et licence](#10-tests-et-licence)

---

## 1. Vue d’ensemble

La Digital-Werkstatt est un programme d’apprentissage pour les circuits avec ET, OU, NON, bascule RS (élément de mémoire avec les entrées S = mise à un et R = remise à zéro) et compteurs. Il existe en deux versions au contenu identique :

| Version | Démarrage | Particularité |
|---|---|---|
| **Application MATLAB** | commande `DigitalWerkstatt` | Les fichiers PDF sont écrits directement. Fonctionne aussi dans MATLAB Online. |
| **Version web** | fichier `web/index.html` via un serveur web | Sans installation, sans inscription, utilisable hors ligne. PDF via la boîte de dialogue d’impression du navigateur. |

Les deux versions lisent les mêmes fichiers du dossier `shared/` (exercices, exemples, textes des langues, cas de référence). La simulation calcule de façon identique au bit près dans les deux versions (voir [Modele_de_simulation.md](Modele_de_simulation.md)).

Le programme comporte cinq zones (onglets) :

| Zone | Utilité |
|---|---|
| **Établi** | Étudier un seul bloc : paramètres, symbole, table, chronogramme. |
| **Fonction logique** | Créer à partir d’une équation ou d’une table de vérité le circuit, la forme normale (FND, forme normale disjonctive), l’équation simplifiée et le chronogramme ; parcourir la table ligne par ligne en animation. |
| **Atelier de circuits** | Dessiner, vérifier et simuler ses propres circuits sous forme de logigramme. |
| **Exercices** | 37 exercices en 5 niveaux avec contrôle automatique, indices et fiches de travail. |
| **Export** | Compte rendu, fiche de travail, corrigé, chronogramme (PDF, PNG ou SVG), données brutes (CSV), TikZ et circuit (JSON). |

Langues : allemand et français. Le changement agit tout de suite sur l’interface, les textes des exercices et les fichiers PDF.

---

## 2. Utilisation en classe

### Projecteur et mode présentation

- Avec le bouton **Présentation** de la barre du haut, l’écriture et les éléments de commande deviennent plus grands, et le chronogramme passe à un style aux traits plus épais, adapté au projecteur. Un second clic revient à la taille normale.
- L’**établi** convient pour introduire un bloc devant la classe : choisir le bloc, régler les paramètres, cliquer sur les entrées. Chaque clic est un pas, le chronogramme s’allonge, et dans la table une flèche indique la ligne qui s’applique.
- Choisissez le mode **Plan** quand vous voulez fixer à l’avance l’évolution des entrées : vous cliquez dans les lignes des entrées du chronogramme, et les sorties sont recalculées pour tout le tracé. Vous pouvez ainsi d’abord faire estimer la sortie par la classe.
- Avec le mode **Marche**, les pas avancent d’eux-mêmes (de 0,2 s à 2 s par pas). La marche s’arrête après 2 minutes sans commande.
- Le **curseur** (clic sur un pas du chronogramme) fait afficher l’état de ce pas par le logigramme, les lampes et la table. C’est utile pour discuter ensemble d’un instant précis.
- Les niveaux peuvent s’afficher avec le choix **Niveaux logiques** sous la forme `0 / 1` ou `L / H`. Le choix vaut aussi pour tous les fichiers PDF.

### Imprimer fiches de travail et corrigés

**Pour un exercice** (zone Exercices, boutons en haut à droite, à côté des commandes de contrôle) :

- `Fiche de travail (PDF)` : énoncé, logigramme, table de vérité ou lignes vides à tracer, lien avec la pratique. Pour un exercice de construction, la fiche ne montre que les entrées et sorties données. Pour une recherche de défaut, elle montre le circuit défectueux.
- `Corrigé (PDF)` : logigramme, table complétée, chronogramme complété, explication (les indices de l’exercice) et lien avec la pratique. Le corrigé ne contient ni l’énoncé ni les champs pour le nom, la classe et la date.
- `Mon résultat (PDF)` : montre les réponses d’un élève avec les points ; les pas faux sont hachurés.

**Pour un circuit personnel** (zone Export, source `Circuit de l’atelier`) : `Fiche de travail (PDF)` et `Corrigé (PDF)` créent une feuille à partir de n’importe quel circuit. Toutes les sorties sont à tracer, un compteur à compléter avec ses valeurs, et pour les circuits sans mémoire il y a en plus une table de vérité vide. Les tracés viennent de la dernière simulation faite dans l’atelier. Vous pouvez ainsi créer vos propres exercices en quelques minutes : dessiner le circuit dans l’atelier, le simuler et fixer l’évolution des entrées (mode Plan), puis créer la feuille dans la zone Export.

**Chaque feuille tient sur exactement une page A4** (format portrait). Si le contenu est trop long, toute la feuille est réduite de façon régulière (texte, logigramme et chronogramme ensemble). Pour de très longs tracés d’entrée, les feuilles deviennent donc petites, au plus jusqu’à la moitié de leur taille ; seuls de très grands circuits personnels (par exemple 6 entrées et une table de 64 lignes) continuent alors sur une deuxième page. Les 37 exercices tiennent tous sur une page. Gardez de préférence les tracés entre 16 et 32 pas environ.

Le compte rendu (`Compte rendu (PDF)`) contient le logigramme, la liste des blocs, pour les circuits sans mémoire l’équation logique et la table de vérité, le chronogramme et cinq lignes libres pour les observations.

### Distribuer des liens directs à la classe (version web)

La version web peut ouvrir directement un exercice précis. Ajoutez à l’adresse :

| Ajout | Effet |
|---|---|
| `#workbench`, `#workshop`, `#exercises`, `#export` | ouvre la zone |
| `#exercise=3.2` | ouvre l’exercice 3.2 |
| `#worksheet=3.2` | ouvre la boîte de dialogue d’impression avec la fiche de travail de l’exercice 3.2 |
| `#solution=3.2` | ouvre la boîte de dialogue d’impression avec le corrigé de l’exercice 3.2 |
| `?lang=fr` (avant le `#`) | français au lieu de l’allemand |

Exemple : `https://temmchen.github.io/digital-werkstatt/web/?lang=fr#exercise=3.2` ouvre l’exercice 3.2 en français. C’est l’adresse après la publication sur GitHub Pages ; si la page est hébergée ailleurs, la partie qui précède `/web/` change (section 4).

Si vous distribuez le lien `#worksheet=…` ou `#solution=…`, la boîte de dialogue d’impression du navigateur s’ouvre aussitôt chez les destinataires. Ils y choisissent **Enregistrer au format PDF**.

### Proposition de déroulement

| Niveau | Contenu | Méthodes |
|---|---|---|
| 1 Portes de base | ET, OU, NON, table de vérité, automatismes simples | Démonstration de l’établi au projecteur (1.1), tracer les chronogrammes (1.2 à 1.4), compléter la table (1.5), deux exercices de construction (1.6, 1.7) |
| 2 Combinaisons | NON-ET, NON-OU, équations logiques, De Morgan, demi-additionneur, recherche de défaut | Tracer les chronogrammes (2.1, 2.2, 2.4 ; pour 2.2 avec la table), construire (2.3, 2.5 à 2.7), recherche de défaut (2.8) |
| 3 Mémoires | Bascule RS, priorité, auto-maintien | Tracer les chronogrammes (3.1, 3.2), construire une bascule et un auto-maintien à partir de portes (3.3, 3.4), applications (3.5 à 3.7) |
| 4 Compteurs | Compteurs et décompteurs, fronts, modulo | Chronogrammes et valeurs du compteur (4.1 à 4.4), construire des compteurs (4.5 à 4.8) |
| 5 Applications | Convoyeur, niveau de remplissage, portail, exercice libre | Exercices de construction (5.1 à 5.3), projet avec compte rendu (5.4) |

L’ordre n’est qu’une proposition. Chaque exercice peut être appelé séparément.

### Fonctions logiques : équation, table et animation

La zone **Fonction logique** relie les trois représentations d’un circuit combinatoire : équation, table de vérité et logigramme, avec en plus le chronogramme.

- **Équation → table, circuit, chronogramme :** p. ex. Q = A ∧ B̅ ∨ C. Sont aussi permis `& | ! * + '` et les mots ET/OU/NON/XOR (en allemand UND/ODER/NICHT). Plusieurs sorties : une équation par ligne. Au plus 6 entrées.
- **Table → équation, circuit, chronogramme :** 1 à 5 entrées, 1 à 3 sorties ; valeurs de sortie 0, 1 ou × (indifférent). Le circuit est construit au choix à partir de l’équation simplifiée (méthode de Quine et McCluskey : le moins de termes, puis le moins de variables) ou de la forme normale (FND).
- **Animation :** `▶ Lecture` parcourt la table ligne par ligne. Table, logigramme (niveaux en couleur) et chronogramme montrent la même ligne ; une phrase nomme les entrées et sorties qui ont changé, `⚡` marque un changement de sortie. Avec l’ordre **code Gray**, une seule entrée change à chaque pas – idéal pour discuter de la cause et de l’effet.
- Depuis l’atelier (`Comme fonction logique`) et l’établi (`Parcourir la table`), le circuit actuel arrive directement dans cette zone ; `Ouvrir dans l’atelier` fait le chemin inverse.
- Lien direct dans la version web : `#logic=` suivi de l’équation, p. ex. `…/web/?lang=fr#logic=S%20%3D%20A%20%E2%8A%95%20B%3B%20C%20%3D%20A%20%E2%88%A7%20B` (demi-additionneur).

- **Notation :** NON apparaît partout comme une barre au-dessus de la lettre ou de toute la parenthèse (B̄, une seule barre au-dessus de A ∧ B) – dans les équations, les en-têtes de table, le logigramme, le chronogramme, les fiches et la sortie TikZ (`\overline`). La barre apparaît aussi dans le champ de saisie : le bouton avec la barre la place au-dessus de la lettre avant le curseur ou de la partie marquée ; `!B`, `¬B`, `B'` ou `!(A ∨ B)` tapés sont convertis aussitôt. En interne (fichiers, JSON, tests), `¬` reste.
- **Exercices du genre G (trouver l’équation) :** le chronogramme est entièrement donné, le circuit reste caché (aussi sur la fiche). Les élèves relèvent la table de vérité sur le chronogramme et écrivent l’équation. Le contrôle recalcule l’équation à chaque pas ; toute équation qui convient compte, pas seulement le corrigé. La trace Q\* montre le chronogramme de sa propre équation, les pas faux sont hachurés. Si certaines combinaisons d’entrée n’apparaissent pas, elles sont libres (×) ; le corrigé les utilise pour simplifier. Exercices personnels de ce genre : dans le fichier d’exercice `"task": { "find": ["Q1"] }` (voir le format de fichier).

Idées pour la classe : donner une équation et faire prévoir la table, puis contrôler avec l’animation ; noter une table avec des × et comparer la longueur de l’équation simplifiée et de la forme normale ; vérifier De Morgan en saisissant deux équations Q1 et Q2 dont les sorties sont égales à chaque ligne.

### Autocontrôle et évaluation

- Les élèves se contrôlent eux-mêmes : `Contrôle` marque les pas faux et indique les points ; `Indice` affiche les indices l’un après l’autre ; `Afficher le corrigé` inscrit la solution.
- Les points ne valent que tant que le programme est ouvert. Le programme n’enregistre aucun résultat. Un élève qui doit rendre un résultat crée `Mon résultat (PDF)` et saisit auparavant, dans la zone Export, l’école, la classe et son nom.
- Le programme ne calcule aucune note ni aucune appréciation.

---

## 3. MATLAB et MATLAB Online

### Conditions

- MATLAB ; **aucun produit supplémentaire (toolbox)** n’est nécessaire. Un test le vérifie.
- L’application a été développée et vérifiée avec MATLAB R2026b. Pour les versions plus anciennes à partir de R2023b, des solutions de remplacement sont prévues, mais elles n’ont pas été vérifiées.

### Démarrage local

1. Ouvrez MATLAB et allez dans le dossier de la Digital-Werkstatt (le dossier qui contient le fichier `DigitalWerkstatt.m`).
2. Tapez dans la fenêtre de commande : `DigitalWerkstatt`
3. La fonction règle elle-même le chemin de recherche. Une fenêtre s’ouvre avec les cinq zones.

Autres appels :

```matlab
app = DigitalWerkstatt;                          % renvoie l’objet de l’application
DigitalWerkstatt('Language', 'fr')               % démarrage en français
DigitalWerkstatt('Visible', false)               % fenêtre d’abord invisible (pour des tests)
DigitalWerkstatt('DataFolder', pwd)              % dossier pour les réglages et la sauvegarde
```

### Comme fichier : toolbox ou ZIP

Sans Git ni dépôt, on utilise l’un des deux fichiers de la [version](https://github.com/temmchen/digital-werkstatt/releases) la plus récente (seulement l’application MATLAB, sans version web ni tests) :

| Fichier | Marche à suivre |
|---|---|
| [`DigitalWerkstatt.mltbx`](https://github.com/temmchen/digital-werkstatt/releases/latest/download/DigitalWerkstatt.mltbx) (toolbox) | Double-clic ou ouverture dans MATLAB → MATLAB l’installe comme module complémentaire (gestion sous **Add-Ons**). Ensuite, `DigitalWerkstatt` dans n’importe quel dossier. Pratique pour les ordinateurs de la salle. |
| [`DigitalWerkstatt.zip`](https://github.com/temmchen/digital-werkstatt/releases/latest/download/DigitalWerkstatt.zip) (dossier) | Décompresser, se placer dans le dossier, `DigitalWerkstatt`. Rien n’est installé. |

Dans MATLAB et dans MATLAB Online, cette seule ligne télécharge la version la plus récente et la démarre :

```matlab
unzip('https://github.com/temmchen/digital-werkstatt/releases/latest/download/DigitalWerkstatt.zip'); cd DigitalWerkstatt; DigitalWerkstatt
```

Dans MATLAB Online, on peut aussi téléverser `DigitalWerkstatt.mltbx` dans le volet des fichiers et l’installer par double-clic.

### MATLAB Online

MATLAB Online est MATLAB dans le navigateur. Il vous faut un compte MathWorks avec accès à MATLAB Online.

1. Ouvrez le dépôt de la Digital-Werkstatt dans MATLAB Online. Le fichier README du dépôt contient pour cela le lien **Open in MATLAB Online**.
2. Attendez que le dossier apparaisse dans le volet des fichiers, à gauche. Placez-vous dans ce dossier (il devient le dossier actuel).
3. Tapez `DigitalWerkstatt` dans la fenêtre de commande. L’application s’ouvre dans une zone de fenêtre du navigateur.
4. Lors de l’export (PDF, CSV, PNG, TikZ, JSON), les fichiers sont écrits dans le dossier `DigitalWerkstatt-Export` du dossier actuel. Vous les voyez à gauche dans le volet des fichiers. Un clic droit puis **Télécharger** les copie sur votre appareil. Le programme affiche cette indication après chaque export.
5. Notez que MATLAB Online peut mettre fin à la session après un temps d’inactivité. Téléchargez donc les fichiers importants.

Une liste de contrôle pour le test dans MATLAB Online se trouve dans [`docs/TEST_MATLAB_ONLINE.md`](../TEST_MATLAB_ONLINE.md) (en allemand).

### Remarques d’utilisation pour MATLAB

- L’atelier de circuits sauvegarde en continu le circuit actuel dans un fichier du dossier de préférences de MATLAB et le rouvre au prochain démarrage.
- Avec `Ouvrir …` et `Enregistrer …` dans l’atelier, la boîte de dialogue de fichiers de MATLAB s’ouvre. Les fichiers portent l’extension `.json`.

---

## 4. La version web

### Caractéristiques

- Fonctionne dans tout navigateur récent, sans installation et sans inscription.
- Une fois chargée, elle n’a plus besoin du réseau. La page ne charge que des fichiers de son propre dossier, pas de polices ni de scripts venant d’autres serveurs.
- Pas de cookies, pas de suivi, pas de pixels de comptage.
- Elle n’a pas d’étape de compilation (build) et pas de dépendances.

### Démarrage local (un serveur web est nécessaire)

La page charge des fichiers des dossiers `shared/` et `config/`. Pour des raisons de sécurité, le navigateur ne le permet pas si vous ouvrez simplement `web/index.html` par un double-clic. Un serveur web doit tourner. Le serveur fourni nécessite Python 3 :

1. Ouvrez un terminal dans le dossier de la Digital-Werkstatt.
2. Tapez : `python3 web/tools/serve.py`
3. Ouvrez dans le navigateur : `http://127.0.0.1:8742/web/`

Pour un autre port, tapez `python3 web/tools/serve.py 8080`. Le serveur n’écoute que sur l’ordinateur lui-même (`127.0.0.1`) et ne garde aucune page en mémoire (vous voyez ainsi chaque modification aussitôt).

### Publier avec GitHub Pages

Le dépôt contient le workflow `Pages` (`.github/workflows/pages.yml`). Il met la version web en ligne :

1. Le dépôt doit être public, et dans les réglages du dépôt, sous *Pages*, la source **GitHub Actions** doit être choisie.
2. Lancez le workflow à la main : *Actions › Pages › Run workflow*.
3. Le workflow copie les dossiers `web`, `shared` et `config` dans un site (sans les tests ni les outils) et le publie. La page d’accueil de la publication renvoie automatiquement vers `web/`.
4. GitHub affiche l’adresse pendant l’exécution du workflow. Vous ajoutez les liens directs de la section 2 à la suite de `https://temmchen.github.io/digital-werkstatt/web/`.

Si vous voulez mettre la page sur un autre serveur web : les trois dossiers `web`, `shared` et `config` doivent se trouver côte à côte, comme dans le dépôt.

### Différences avec l’application MATLAB

| Sujet | MATLAB | Web |
|---|---|---|
| PDF | Le fichier est écrit directement | Boîte de dialogue d’impression du navigateur, choix **Enregistrer au format PDF**, format de papier A4 |
| Chronogramme en fichier | PDF et PNG | SVG et PNG |
| Ouvrir/enregistrer un circuit | Boîte de dialogue de fichiers | Choix de fichier / téléchargement |
| Réglages | Fichier dans le dossier de préférences de MATLAB | Mémoire du navigateur (`localStorage`) |
| `config/dw-config.json` | École, logo, couleur d’accent, langue par défaut | seulement le champ `school` |

---

## 5. Réglages

### Dans la barre du haut

| Réglage | Choix | Remarque |
|---|---|---|
| Langue | Deutsch, Français | est retenue |
| Niveaux logiques | `0 / 1`, `L / H` | est retenu ; vaut aussi pour les fichiers PDF |
| Présentation | oui / non | n’est pas retenue (chaque démarrage commence à la taille normale) |
| Aide | – | court texte d’aide sur la zone actuelle |

Au démarrage, la langue est celle du choix retenu, sinon `defaultLanguage` dans `config/dw-config.json` (MATLAB), sinon l’allemand. Dans la version web, `?lang=fr` fixe la langue à l’ouverture.

### Le fichier de configuration `config/dw-config.json`

```json
{
  "school": "",
  "logo": "",
  "accentColor": "#8E1B6B",
  "defaultLanguage": "de"
}
```

| Champ | Signification |
|---|---|
| `school` | Nom de l’école. Figure en haut à droite de chaque PDF. Une saisie dans le champ `École` de la zone Export est prioritaire (MATLAB seulement). |
| `logo` | Chemin d’un fichier image, relatif au dossier de la Digital-Werkstatt. Placé à gauche du nom de l’école dans les PDF de l’application MATLAB si le fichier existe. |
| `accentColor` | Couleur des titres et des mises en valeur dans l’application MATLAB, sous la forme `#RRGGBB`. |
| `defaultLanguage` | `de` ou `fr` (MATLAB). |

### Sauvegarde automatique

- L’**atelier de circuits** sauvegarde le circuit actuel après chaque modification et le rétablit au prochain démarrage. Ce n’est pas le cas pendant que vous travaillez sur un exercice.
- MATLAB : fichiers `DigitalWerkstatt-autosave.json` et `DigitalWerkstatt-settings.json` dans le dossier de préférences de MATLAB (`prefdir`), ou dans le dossier que vous indiquez avec `'DataFolder'`.
- Web : clés `digital-werkstatt.autosave` et `digital-werkstatt.settings` dans le `localStorage` du navigateur.

### Dossier d’export

Dans la zone Export, le champ **Dossier** détermine où l’application MATLAB écrit. Réglage de départ : `DigitalWerkstatt-Export` dans le dossier MATLAB actuel. Le dossier est créé au besoin. Les noms de fichier ont la forme `<genre>_<titre>_<date>.<extension>`, et pour les fiches de travail de la zone Exercices `<genre>_<exercice>_<date>.pdf`, par exemple `worksheet_3-2_2026-12-12.pdf`.

---

## 6. Protection des données

La Digital-Werkstatt n’enregistre **aucune donnée sur les élèves**.

| Indication | Enregistrée ? |
|---|---|
| Nom (champ de la zone Export) | **Non.** Il figure seulement sur l’impression. Il reste en mémoire vive tant que le programme est ouvert et n’est jamais écrit dans un fichier ni dans la mémoire du navigateur. |
| Réponses dans les exercices, points, indices | **Non.** Ils ne valent que tant que le programme est ouvert. |
| École et classe (champs de la zone Export) | Oui, avec la langue et les niveaux logiques, pour que vous n’ayez pas à les ressaisir à chaque fois. |
| Le dernier circuit travaillé dans l’atelier | Oui (sauvegarde automatique, voir plus haut). Il ne contient que le circuit. |

Remarques :

- La version web fonctionne sans cookies et sans suivi. Elle n’envoie aucune donnée à d’autres serveurs ; elle ne charge que des fichiers du serveur d’où vient la page elle-même.
- Sur des **ordinateurs partagés**, l’école, la classe et le dernier circuit restent visibles pour la personne suivante. Dans la version web, vous les supprimez avec la fonction du navigateur « Supprimer les données de sites ». Dans MATLAB, vous supprimez les deux fichiers du dossier de préférences.
- Les impressions et les fichiers PDF contiennent le nom saisi par l’élève. Ces fichiers se trouvent dans le dossier d’export ou dans le dossier de téléchargement du navigateur et relèvent de la responsabilité de la personne concernée.

---

## 7. Créer ses propres exercices

Un exercice est un fichier JSON (JSON signifie *JavaScript Object Notation*, un format texte simple) dans le dossier `shared/exercises/`. Les deux versions le lisent. La description du format se trouve dans [Format_de_fichier.md](Format_de_fichier.md). Voici les étapes principales.

### Les champs

| Champ | Signification |
|---|---|
| `format` | toujours `"digital-werkstatt-exercise/1"` |
| `id` | numéro de l’exercice sous la forme `"niveau.numéro"`, par exemple `"1.8"` |
| `level` | niveau de 1 à 5 |
| `type` | `"Z"` tracer les chronogrammes, `"W"` table de vérité, `"B"` construire un circuit, `"F"` trouver un défaut, `"D"` démonstration ou exercice libre |
| `title`, `text`, `practice` | textes par langue : `{ "de": "…", "fr": "…" }` |
| `hints` | indices par langue, sous forme de liste : `{ "de": ["…", "…"], "fr": ["…", "…"] }` |
| `circuit` | le **circuit de référence** au format `digital-werkstatt/1` |
| `stimulus` | évolutions des entrées du circuit de référence (une chaîne de `0` et de `1` par entrée, un caractère par pas) |
| `task` | ce que font les élèves (voir plus bas) |

Champs de `task` :

| Champ | Signification |
|---|---|
| `draw` | liste d’identifiants de sorties (`"Q1"`) dont on trace l’évolution |
| `counters` | liste d’identifiants de compteurs (`"B1"`) dont on note les valeurs |
| `table` | `true` : compléter la table de vérité (seulement pour les circuits sans mémoire, jusqu’à 6 entrées) |
| `build` | `true` : construire le circuit d’après le circuit de référence |
| `blocks` | liste des blocs permis pour les exercices de construction : `"and"`, `"or"`, `"not"`, `"rs"`, `"counter_up"`, `"counter_down"` |
| `test` | tracé de test caché pour les exercices de construction avec mémoire ou compteur (comme `stimulus`) |
| `faulty` | circuit avec un défaut (recherche de défaut) ; le circuit de référence figure dans `circuit` |
| `free` | `true` : exercice libre, sans contrôle |

La **solution** ne figure jamais dans le fichier. Le programme la calcule toujours par simulation du circuit de référence. Les exercices de construction sans mémoire sont contrôlés avec **toutes** les combinaisons des entrées ; avec des mémoires et des compteurs, c’est le tracé de test `task.test` qui s’applique (à défaut, le `stimulus`).

### Un exemple court et complet

L’exercice 1.8 ci-dessous demande de tracer l’évolution de Q = A ∨ ¬B. Enregistrez-le sous `shared/exercises/1.8_or_not.json`.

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

La solution est `Q = 1011` (pas k = 0 à 3). Cet exemple a été vérifié avec les deux versions.

### Règles et marche à suivre

Les tests du programme vérifient chaque fichier d’exercice. Respectez ceci :

1. Le **nom du fichier** commence par le numéro : `1.8_or_not.json`.
2. Le titre, l’énoncé et le lien avec la pratique sont renseignés en **allemand et en français**.
3. Il y a **au moins deux indices**, en nombre égal dans les deux langues.
4. Le circuit de référence n’a **aucune connexion ouverte** (une entrée de remise à zéro inutilisée d’un compteur peut rester ouverte), il est **stable** avec le `stimulus` (pas de hachures) et ses liaisons peuvent être tracées. Les blocs ne doivent pas se recouvrir. Les exercices existants donnent des repères pour les emplacements : entrées à `x = 0`, blocs à partir de `x = 7`, sorties plus à droite, lignes espacées de 2 à 3.
5. Niveau `level` seulement de 1 à 5. Pour un niveau de plus, il faudrait ajouter le texte `exercise.levelN` dans les deux fichiers de langue sous `shared/i18n/`.
6. Pour la version web, régénérez ensuite le catalogue : `node web/tools/catalog.mjs` dans le dossier de la Digital-Werkstatt. Il écrit `shared/catalog.json`. Sans cette étape, la version web ne connaît pas le nouvel exercice, et le test web `catalog` signale une erreur.
7. Lancez ensuite les tests (section 10).

### Exercices de construction avec recherche de défaut

Pour une recherche de défaut (`type` `"F"`), copiez le circuit de référence dans `task.faulty` et modifiez exactement une porte. Mettez en plus `"build": true` et `blocks`, pour que la palette propose les bons blocs. L’exercice 2.8 sert de modèle.

---

## 8. L’interface de script

Pour des démonstrations et des évaluations personnelles, une courte interface est disponible. Elle n’a pas besoin d’interface graphique. Exécutez les scripts dans le dossier de la Digital-Werkstatt (ou ajoutez-le avec `addpath`).

| Fonction | Utilité |
|---|---|
| `c = dw.load(nom)` | Lit un circuit : un fichier JSON, le nom d’un exemple (`'3_selbsthaltung'`) ou le numéro d’un exercice (`'3.2'`, ce qui donne le circuit de référence avec ses évolutions d’entrées). |
| `r = dw.run(c, 'A', '0110', ...)` | Simule le circuit. Vous désignez les entrées par leur nom (`'A'`) ou leur identifiant (`'I1'`). Chaque caractère de la chaîne est un pas k = 0, 1, 2, … `'Steps', n` fixe la durée. Sans évolution donnée, ce sont celles enregistrées dans le circuit qui s’appliquent. |
| `dw.show(r)` | Ouvre une fenêtre avec le logigramme et le chronogramme. Options : `'LevelNames', 'LH'`, `'Language', 'fr'`. |
| `dw.table(c)` | Table de vérité d’un circuit sans mémoire (jusqu’à 6 entrées) sous forme de tableau MATLAB ; sans argument de sortie, elle est affichée. |

Le résultat `r` contient entre autres `r.steps` (nombre de pas), `r.matrix` (tous les signaux pas par pas), `r.unstable` (par pas : instable), `r.counters` (valeurs des compteurs par pas et par bloc) et `r.traces` (les lignes du chronogramme). `dw.sim.signalString(r, 'Q1')` renvoie une sortie sous forme de chaîne de caractères.

Les erreurs portent un identifiant que vous pouvez tester avec `try … catch` : `dw:load:notFound`, `dw:run:unknownInput`, `dw:run:badPattern`, `dw:table:notCombinational`.

### Exemples de `examples/fr`

Le dossier `examples/fr` contient cinq scripts, un par niveau. Chacun ouvre une fenêtre.

**Niveau 1 – Portes de base (`niveau1_portes_de_base.m`)**

```matlab
c = dw.load('1_und_oder_nicht');
r = dw.run(c, 'A', '00110110', 'B', '01011100');
dw.show(r, 'Language', 'fr')

% Table de vérité dans la fenêtre de commande :
dw.table(c)

% Une seule sortie sous forme de suite de 0 et de 1 :
disp(dw.sim.signalString(r, 'Q1'))
```

**Niveau 2 – Demi-additionneur (`niveau2_demi_additionneur.m`)** crée en plus une fiche de travail et un corrigé en PDF dans le dossier actuel :

```matlab
c = dw.load('2_halbaddierer');
r = dw.run(c, 'A', '0011', 'B', '0101');
dw.show(r, 'Language', 'fr')
dw.table(c)

ex = dw.export.asExercise(c, 'Demi-additionneur');
dw.export.worksheet(ex, 'demi_additionneur_fiche.pdf', 'Language', 'fr');
dw.export.worksheet(ex, 'demi_additionneur_corrige.pdf', 'Language', 'fr', 'Solution', true);
```

**Niveau 3 – Auto-maintien (`niveau3_auto_maintien.m`)** : la sortie se maintient par le rebouclage. Une entrée inversée (cercle sur la porte ET) se comporte comme une porte NON séparée.

```matlab
c = dw.load('3_selbsthaltung');
r = dw.run(c, 'S', '0100011000', 'R', '0001001010');
dw.show(r, 'Language', 'fr')
disp(dw.sim.signalString(r, 'Q1'))      % 0110010000
```

Dans cette évolution, S et R valent 1 en même temps au pas k = 6. La sortie passe alors à 0 : la remise à zéro l’emporte.

**Niveau 4 – Compteur modulo 10 (`niveau4_compteur.m`)** : un compteur 4 bits est remis à zéro par une porte ET quand la valeur 10 est atteinte. L’horloge continue toute seule, `'Steps'` fixe la durée.

```matlab
c = dw.load('4_zaehler_modulo10');
r = dw.run(c, 'Steps', 30);
dw.show(r, 'LevelNames', 'LH', 'Language', 'fr')
disp(r.counters(:, 1).')               % valeurs du compteur B1
```

**Niveau 5 – Convoyeur avec compteur de pièces (`niveau5_convoyeur.m`)** crée un compte rendu :

```matlab
c = dw.load('5_foerderband');
r = dw.run(c);
dw.show(r, 'Language', 'fr')
dw.export.protocol(c, 'convoyeur_compte_rendu.pdf', 'Result', r, 'Language', 'fr');
```

Les versions allemandes se trouvent dans `examples/de`.

### Autres commandes

```matlab
% Fiche de travail ou corrigé d’un exercice, directement par son numéro :
meta = struct('school', 'Lycée technique', 'class', 'Classe A', 'date', '12.12.2026');
dw.export.worksheet('3.2', 'fiche_3-2.pdf', 'Language', 'fr', 'Meta', meta);
dw.export.worksheet('3.2', 'corrige_3-2.pdf', 'Language', 'fr', 'Solution', true);

% Données brutes et code LaTeX du chronogramme (l’extension détermine le genre : pdf, png, csv, tex) :
r = dw.run('3.2');
dw.export.diagram(r, 'tracé.csv');
dw.export.diagram(r, 'tracé.tex');

% Enregistrer un circuit dans un fichier :
dw.io.saveCircuit(dw.load('3_selbsthaltung'), 'auto_maintien.json');
```

Le fichier CSV commence par la ligne `k;…` et contient une ligne par pas. Les valeurs sont séparées par des points-virgules (CSV : *comma-separated values*, ici avec point-virgule). La ligne du compteur contient les valeurs du compteur sous forme de nombres.

---

## 9. Aperçu des 37 exercices

Genre : **Z** = tracer les chronogrammes, **W** = table de vérité, **B** = construire un circuit, **F** = trouver un défaut, **G** = trouver l’équation à partir du chronogramme, **D** = démonstration ou exercice libre.

| N° | Titre | Genre | Type de tâche |
|---|---|---|---|
| 1.1 | Explorer : ET, OU, NON | D | démonstration |
| 1.2 | Porte ET : chronogramme | Z | tracer les chronogrammes |
| 1.3 | Porte OU : chronogramme | Z | tracer les chronogrammes |
| 1.4 | Porte NON : chronogramme | Z | tracer les chronogrammes |
| 1.5 | ET à trois entrées : table de vérité | W | table de vérité |
| 1.6 | Commande bimanuelle d’une presse | B | construire le circuit |
| 1.7 | Sonnette pour deux portes | B | construire le circuit |
| 1.8 | Quelle est cette porte ? | G | trouver l’équation |
| 2.1 | NON-ET et NON-OU à partir de portes de base | Z | tracer les chronogrammes |
| 2.2 | Équation logique Q = (A ∧ B) ∨ ¬C | Z | tracer les chronogrammes, table de vérité |
| 2.3 | OU exclusif : va-et-vient dans la cage d’escalier | B | construire le circuit |
| 2.4 | De Morgan : les deux membres d’une règle | Z | tracer les chronogrammes |
| 2.5 | Vote majoritaire 2 sur 3 | B | construire le circuit |
| 2.6 | Système d’alarme | B | construire le circuit |
| 2.7 | Demi-additionneur | B | construire le circuit |
| 2.8 | Recherche de défaut : le logigramme ne correspond pas à la table | F | trouver le défaut |
| 2.9 | Trouver la fonction : validation avec défaut | G | trouver l’équation |
| 2.10 | Trouver la fonction : sélecteur de données | G | trouver l’équation, table de vérité |
| 3.1 | Bascule RS : chronogramme | Z | tracer les chronogrammes |
| 3.2 | Bascule RS : comparer les priorités | Z | tracer les chronogrammes |
| 3.3 | Bascule RS à partir de deux portes NON-OU | B | construire le circuit |
| 3.4 | Auto-maintien à partir de portes | B | construire le circuit |
| 3.5 | Marche et arrêt d’un moteur avec protection | B | construire le circuit |
| 3.6 | Inversion de sens avec verrouillage | B | construire le circuit |
| 3.7 | Signalisation de défaut avec acquittement | B | construire le circuit |
| 4.1 | Compteur 4 bits comme diviseur de fréquence | Z | tracer les chronogrammes, noter les valeurs du compteur |
| 4.2 | Décompteur 4 bits | Z | tracer les chronogrammes, noter les valeurs du compteur |
| 4.3 | Compteur avec remise à zéro | Z | tracer les chronogrammes, noter les valeurs du compteur |
| 4.4 | Front montant et front descendant | Z | tracer les chronogrammes, noter les valeurs du compteur |
| 4.5 | Compteur décimal (modulo 10) | B | construire le circuit |
| 4.6 | Compteur modulo 6 | B | construire le circuit |
| 4.7 | Compteur de pièces avec indication de carton | B | construire le circuit |
| 4.8 | Feu tricolore avec compteur 2 bits | B | construire le circuit |
| 5.1 | Convoyeur avec compteur de pièces | B | construire le circuit |
| 5.2 | Régulation de niveau avec pompe | B | construire le circuit |
| 5.3 | Ouverture et fermeture d’un portail | B | construire le circuit |
| 5.4 | Tâche libre avec compte rendu | D | tâche libre |

---

## 10. Tests et licence

### Tests

La Digital-Werkstatt est vérifiée automatiquement. Les deux vérifications doivent se dérouler sans erreur.

MATLAB (dans le dossier de la Digital-Werkstatt) :

```
matlab -batch "r = runtests('tests'); disp(table(r))"
```

ou dans MATLAB : `r = runtests('tests'); disp(table(r))`. Le tableau indique pour chaque test s’il est réussi.

Version web (dans le dossier `web`) :

```
npm test
```

Cela appelle `node --test test/*.test.mjs` et nécessite Node.js, mais aucun autre paquet.

Les tests vérifient entre autres les cas de référence R1 à R6 (MATLAB et la version web doivent donner les mêmes valeurs), tous les blocs, tous les exercices (complets en allemand et en français, la solution de référence réussit son propre contrôle), l’export (chaque feuille tient sur exactement une page A4), les fichiers de langue et les scripts.

### Licence

- Tous droits réservés (fichier `LICENSE`) : le programme, les exercices, les exemples, les fichiers de langue et les guides ne peuvent être utilisés qu’avec un accès (licence) accordé par Tom Bleyer. Le code source est consultable, mais sans autorisation écrite il ne peut être ni utilisé, ni reproduit, ni modifié, ni transmis. Les versions jusqu’à 0.3.1 restent sous leur licence d’alors (MIT ou CC BY-SA 4.0).
- Sur les pages hébergées (GitHub Pages), une page d’accès demande l’accès : invitation par code QR (`?einladung=…`), identifiant et mot de passe (`?zugang=…` préremplit l’identifiant) ou clé d’accès de l’enseignant. En local et dans la version sur clé USB, aucune connexion n’est nécessaire. Détails : `docs/ZUGANG.md` (en allemand).
- La Digital-Werkstatt n’est pas un produit de Siemens et n’a aucun lien avec Siemens.
