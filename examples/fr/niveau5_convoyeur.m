%% Niveau 5 – Application : convoyeur avec compteur de pièces
% S1 démarre le convoyeur, S0 l'arrête, B1 signale une pièce, S2 remet le compteur à zéro.

c = dw.load('5_foerderband');
r = dw.run(c);
dw.show(r, 'Language', 'fr')

% Compte rendu en PDF avec schéma, liste des blocs et chronogramme :
dw.export.protocol(c, 'convoyeur_compte_rendu.pdf', 'Result', r, 'Language', 'fr');
