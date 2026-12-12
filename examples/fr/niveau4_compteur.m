%% Niveau 4 – Compteurs : compteur modulo 10
% Un compteur 4 bits est remis à zéro par la porte ET lorsqu'il atteint 10.
% L'horloge continue toute seule ; 'Steps' fixe la durée.

c = dw.load('4_zaehler_modulo10');
r = dw.run(c, 'Steps', 30);
dw.show(r, 'LevelNames', 'LH', 'Language', 'fr')

% Valeurs du compteur sous forme de suite de nombres :
disp(r.counters(:, 1).')
