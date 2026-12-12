%% Niveau 3 – Mémoires : auto-maintien avec portes
% S met à un, R remet à zéro. La sortie se maintient par le rebouclage.
% Une entrée inversée (cercle sur la porte ET) se comporte comme une porte NON séparée.

c = dw.load('3_selbsthaltung');
r = dw.run(c, 'S', '0100011000', 'R', '0001001010');
dw.show(r, 'Language', 'fr')

% Que se passe-t-il quand S et R valent 1 en même temps ? (pas k = 6)
disp(dw.sim.signalString(r, 'Q1'))
