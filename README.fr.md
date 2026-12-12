# Atelier numérique (Digital-Werkstatt)

[![Open in MATLAB Online](https://www.mathworks.com/images/responsive/global/open-in-matlab-online.svg)](https://matlab.mathworks.com/open/github/v1?repo=temmchen/digital-werkstatt&file=DigitalWerkstatt.m)

L’atelier numérique est un logiciel d’apprentissage de la technique numérique pour l’enseignement dans un lycée technique. Tout se fait par clic : basculer les entrées, monter des circuits, lire et tracer des chronogrammes. Il existe en deux versions au contenu identique :

- une **application MATLAB** (à partir de R2023b et dans MATLAB Online, MATLAB de base uniquement, sans toolbox) ;
- une **version web** (HTML, CSS et JavaScript, sans installation ; utilisable hors ligne, sans cookies ni suivi).

Les deux versions utilisent les mêmes fichiers dans `shared/` (exercices, exemples, langues) et calculent exactement la même chose ; les cas de référence R1 à R6 le vérifient.

## Les cinq espaces

| Espace | Contenu |
|---|---|
| **Établi** | Un bloc (ET, OU, NON, bascule RS, compteur/décompteur) avec symbole, table de vérité ou d’états, équation et chronogramme |
| **Fonction logique** | Saisir une équation ou une table de vérité → circuit, forme normale (FND, forme normale disjonctive), équation simplifiée et chronogramme ; la table est parcourue ligne par ligne en animation (⚡ montre où une sortie bascule) |
| **Atelier de circuits** | Monter, vérifier et simuler des logigrammes par clic ; table de vérité ; ouvrir et enregistrer |
| **Exercices** | 37 exercices en 5 niveaux : tracer des chronogrammes, trouver l’équation à partir du chronogramme, noter des valeurs du compteur, tables de vérité, monter des circuits, trouver des erreurs – avec indices, correction et solution |
| **Export** | Compte rendu, fiche de travail et corrigé en PDF (Portable Document Format) – une page A4, les feuilles trop longues sont réduites –, chronogramme en SVG (graphique vectoriel), PNG (image), CSV (valeurs séparées par des virgules) ou TikZ (pour LaTeX) |

Réglages : langue allemand/français, niveaux 0/1 ou L/H, aide par espace, mode présentation (grands caractères pour le vidéoprojecteur), sauvegarde automatique.

![Atelier de circuits](docs/img/atelier.png)

## Démarrer

**MATLAB :** ouvrir le dossier et taper

    DigitalWerkstatt

**MATLAB Online :** cliquer sur le badge ci-dessus, puis exécuter `DigitalWerkstatt`.

**Comme fichier (MATLAB ou MATLAB Online) :**

- Toolbox [`DigitalWerkstatt.mltbx`](https://github.com/temmchen/digital-werkstatt/releases/latest/download/DigitalWerkstatt.mltbx) : télécharger et double-cliquer (dans MATLAB Online : l’ouvrir dans le volet des fichiers) ; MATLAB l’installe comme module complémentaire (add-on). Ensuite, `DigitalWerkstatt` partout.
- Dossier en [`DigitalWerkstatt.zip`](https://github.com/temmchen/digital-werkstatt/releases/latest/download/DigitalWerkstatt.zip) : décompresser, se placer dans le dossier, `DigitalWerkstatt`. Ou en une ligne :

      unzip('https://github.com/temmchen/digital-werkstatt/releases/latest/download/DigitalWerkstatt.zip'); cd DigitalWerkstatt; DigitalWerkstatt

Les fichiers correspondent à la [version](https://github.com/temmchen/digital-werkstatt/releases) la plus récente et ne contiennent que l’application MATLAB (sans version web ni tests). Construire : `addpath tools; packageApp` (écrit dans `dist/`).

**Version web :** ouvrir `web/index.html` via un serveur web (la page charge des fichiers de `shared/`). En local, dans le dossier du dépôt :

    python3 web/tools/serve.py

puis ouvrir <http://127.0.0.1:8742/web/?lang=fr>. « Hors ligne » signifie : la page n’a pas besoin d’internet et ne charge rien depuis des serveurs tiers ; il lui faut toutefois un serveur web (en local, la commande ci-dessus avec Python suffit), car ouverte directement comme fichier (`file://`), le navigateur bloque le chargement. Sans installation, via GitHub Pages : <https://temmchen.github.io/digital-werkstatt/web/?lang=fr>. Liens directs : `#exercise=3.2`, `#worksheet=3.2`, `#solution=3.2`.

## Scripts

Trois lignes suffisent :

    c = dw.load('3_selbsthaltung');
    r = dw.run(c, 'S', '0100011000', 'R', '0001001010');
    dw.show(r, 'Language', 'fr')

Exemples par niveau dans `examples/fr` ; `dw.table(c)` affiche la table de vérité.

## Documentation

- [Cahier de l’élève](docs/fr/Cahier_eleve.md) · [Manuel de l’enseignant](docs/fr/Manuel_enseignant.md)
- [Modèle de simulation](docs/fr/Modele_de_simulation.md) · [Format de fichier](docs/fr/Format_de_fichier.md)
- [Modifications](CHANGELOG.md)

## Tests

    matlab -batch "r = runtests('tests'); disp(table(r))"
    cd web && npm test

## Remarques

L’atelier numérique n’est pas un produit Siemens et n’a aucun lien avec Siemens. Aucune donnée d’élève n’est enregistrée ; un nom sur la feuille de résultat n’apparaît qu’à l’impression.

Licence : programme sous MIT ([LICENSE](LICENSE)), exercices et textes sous CC BY-SA 4.0 (Creative Commons Attribution – Partage dans les mêmes conditions) ([LICENSE-CONTENT.md](LICENSE-CONTENT.md)).
