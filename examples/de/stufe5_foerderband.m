%% Stufe 5 – Anwendung: Förderband mit Stückzähler
% S1 startet das Band, S0 stoppt es, B1 meldet ein Werkstück, S2 setzt den Zähler zurück.

c = dw.load('5_foerderband');
r = dw.run(c);
dw.show(r)

% Protokoll als PDF mit Schaltplan, Bausteinliste und Zeitablaufdiagramm:
dw.export.protocol(c, 'foerderband_protokoll.pdf', 'Result', r);
