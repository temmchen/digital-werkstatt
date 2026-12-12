%% Stufe 3 – Speicher: Selbsthaltung mit Gattern
% S setzt, R setzt zurück. Der Ausgang hält sich über die Rückführung selbst.
% Ein negierter Eingang (Kreis am UND) verhält sich wie ein eigenes NICHT-Glied.

c = dw.load('3_selbsthaltung');
r = dw.run(c, 'S', '0100011000', 'R', '0001001010');
dw.show(r)

% Was passiert, wenn S und R gleichzeitig 1 sind? (Schritt k = 6)
disp(dw.sim.signalString(r, 'Q1'))
