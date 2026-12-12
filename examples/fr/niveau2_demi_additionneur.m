%% Niveau 2 – Combinaisons : demi-additionneur
% S est la somme (A OU exclusif B), C la retenue (A ET B).

c = dw.load('2_halbaddierer');
r = dw.run(c, 'A', '0011', 'B', '0101');
dw.show(r, 'Language', 'fr')

dw.table(c)

% Fiche de travail et corrigé en PDF (fichiers dans le dossier courant) :
ex = dw.export.asExercise(c, 'Demi-additionneur');
dw.export.worksheet(ex, 'demi_additionneur_fiche.pdf', 'Language', 'fr');
dw.export.worksheet(ex, 'demi_additionneur_corrige.pdf', 'Language', 'fr', 'Solution', true);
