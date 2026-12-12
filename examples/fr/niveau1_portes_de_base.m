%% Niveau 1 – Portes de base ET, OU, NON
% Trois lignes suffisent : charger le circuit, simuler avec l'évolution des entrées, afficher.
% Chaque caractère d'une évolution est un pas k = 0, 1, 2, ...
% Lancement : exécuter dans le dossier de l'atelier numérique (ou l'ajouter avec addpath).

c = dw.load('1_und_oder_nicht');
r = dw.run(c, 'A', '00110110', 'B', '01011100');
dw.show(r, 'Language', 'fr')

% Table de vérité dans la fenêtre de commande :
dw.table(c)

% Une seule sortie sous forme de suite de 0 et de 1 :
disp(dw.sim.signalString(r, 'Q1'))
