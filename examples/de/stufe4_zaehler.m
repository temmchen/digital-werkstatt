%% Stufe 4 – Zähler: Zähler modulo 10
% Ein 4-Bit-Zähler wird bei Zählerstand 10 über das UND-Glied zurückgesetzt.
% Der Taktgeber läuft von selbst weiter; 'Steps' legt die Länge fest.

c = dw.load('4_zaehler_modulo10');
r = dw.run(c, 'Steps', 30);
dw.show(r, 'LevelNames', 'LH')

% Zählerstände als Zahlenfolge:
disp(r.counters(:, 1).')
