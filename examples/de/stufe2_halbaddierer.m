%% Stufe 2 – Verknüpfungen: Halbaddierer
% S ist die Summe (A XOR B), C der Übertrag (A UND B).

c = dw.load('2_halbaddierer');
r = dw.run(c, 'A', '0011', 'B', '0101');
dw.show(r)

dw.table(c)

% Arbeitsblatt und Lösung als PDF (Dateien im aktuellen Ordner):
ex = dw.export.asExercise(c, 'Halbaddierer');
dw.export.worksheet(ex, 'halbaddierer_arbeitsblatt.pdf');
dw.export.worksheet(ex, 'halbaddierer_loesung.pdf', 'Solution', true);
