# Änderungen / Modifications

## 0.1.0 – 12.12.2026

Erste Fassung / Première version.

- Simulationskern mit Delta-Zyklen (MATLAB und JavaScript bitgleich, Referenzfälle R1–R6).
- MATLAB-App mit Werkbank, Schaltungs-Werkstatt, Übungen und Export; Einstellungen DE/FR, 0/1 oder L/H, Präsentationsmodus, automatische Sicherung.
- Web-Version ohne Installation (offline, keine Cookies, kein Tracking), Direktlinks auf Übungen und Druckblätter.
- 34 Übungen in 5 Stufen (DE/FR) mit automatischer Kontrolle.
- Druck und PDF: Protokoll, Arbeitsblatt, Lösung und Ergebnisblatt auf einer DIN-A4-Seite (zu lange Blätter werden bis zur halben Größe verkleinert).
- Nach der Zweitprüfung: Kopfzeile kürzt lange Titel, Web startet auch bei gesperrtem Browserspeicher, „Prüfen“ in MATLAB und Web gleich, Aufgabenfeld `locked` (4.5, 4.6), Schaltplan bei Zeichenaufgaben, bessere Musterverläufe 2.6, 5.1, 5.3, PDF-Ausgabe vor R2025a mit `print` (A4 exakt).
- Skript-Schnittstelle `dw.load`, `dw.run`, `dw.show`, `dw.table` mit Beispielen je Stufe (DE/FR).
- Tests (MATLAB und Node.js) und automatische Prüfung auf GitHub.
