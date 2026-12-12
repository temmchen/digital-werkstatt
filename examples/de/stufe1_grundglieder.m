%% Stufe 1 – Grundglieder UND, ODER, NICHT
% Drei Zeilen genügen: Schaltung laden, mit Eingangsverläufen simulieren, anzeigen.
% Jedes Zeichen eines Verlaufs ist ein Schritt k = 0, 1, 2, ...
% Start: im Ordner der Digital-Werkstatt ausführen (oder ihn mit addpath hinzufügen).

c = dw.load('1_und_oder_nicht');
r = dw.run(c, 'A', '00110110', 'B', '01011100');
dw.show(r)

% Wahrheitstabelle im Befehlsfenster:
dw.table(c)

% Ein einzelner Ausgang als Folge von 0 und 1:
disp(dw.sim.signalString(r, 'Q1'))
