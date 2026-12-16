# Zugang (Zugangs-Tor der Web-Version)

Die gehosteten Seiten der Digital-Werkstatt sind nicht mehr offen für jedermann. Vor dem Start fragt ein Zugangs-Tor
nach einem von Tom Bleyer erteilten Zugang (Lizenz, siehe `LICENSE`). Es ist dasselbe Tor wie in der Werkbank
Elektrotechnik und der Smarthome-Werkstatt, mit demselben Dienst `https://werkbank-zugang.temmchen.workers.dev`
(Vertrag: `werkbank-elektrotechnik/docs/ZUGANG.md` und `docs/LIZENZEN.md` › „Software je Zugang“).

## Schalter

`config/zugang.json`:

```json
{ "server": "https://werkbank-zugang.temmchen.workers.dev", "aktiv": false, "hosts": ["temmchen.github.io"] }
```

- `"aktiv": true` schaltet das Tor ein, `false` aus (dann ist die Seite offen wie bisher). Ausgeliefert mit `false`,
  bis der Dienst die Software `digital` kennt (Dienst 1.4.0); danach auf `true` setzen, committen, Pages neu bauen.
  Die Schülerfassung übernimmt `config/` beim Erzeugen (`node web/tools/schuelerfassung.mjs`).
- `"hosts"`: Nur auf diesen Hosts gilt das Tor. Lokal (`serve.py`, `localhost`), mit `file://`, in einer App und in
  der Stick-Fassung ist alles frei, ohne einen einzigen Aufruf des Dienstes.

## Ablauf

- Software dieses Tors: `digital` (geht bei jeder Prüfung, Anmeldung, Anfrage und jedem Antrag mit). Ein Zugang
  gilt nur, wenn er beim Dienst für `digital` freigegeben ist; sonst meldet die Maske „Dieser Zugang gilt nicht für
  die Digital-Werkstatt“.
- Eigene Ablage im Browser: Schlüssel `digital-werkstatt.zugang.*` (Zeichen, Anfrage, Antrag, Gerätekennung, Sprache
  der Maske). Zugänge der Werkbank und der Smarthome-Werkstatt (gleicher Ursprung `temmchen.github.io`) öffnen die
  Digital-Werkstatt nicht.
- Einladung: `…/web/?einladung=<code>` → Vorname eingeben, warten, bis die Lehrkraft freigibt.
- Anmeldename und Passwort: `…/web/?zugang=<name>` füllt den Namen vor; das Passwort steht nie in der Adresse und wird
  nirgends gespeichert.
- Lehrkraft: Anmeldung mit Passkey. Zugang beantragen erscheint nur, wenn der Dienst Anträge annimmt.
- Ein gespeichertes Zeichen wird bei jedem Start geprüft (Widerruf wirkt sofort); ohne Netz gilt ein früher
  bestätigtes Zeichen bis zu seinem Ablauf.
- Lässt sich das Tor selbst nicht laden, startet die App (wie in den anderen Werkstätten).
- Sprache der Maske: eigene Wahl (Knopf FR/DE), sonst `?lang=`, sonst die Sprache der App.

## Dateien

- `web/js/zugang/tor.js` (Entscheidung und Maske), `api.js` (Dienst, `config/zugang.json`), `ablage.js`, `passkey.js`,
  `texte.js` (DE/FR).
- Einbindung: `web/js/app.js` › `checkAccess()` vor `app.start()`.
- Tests: `web/test/zugang.test.mjs` (in `npm test`); im Browser `web/test/stick.check.mjs` (Teil 2: Seite unter
  `temmchen.github.io` nachgebildet, Dienst simuliert).

## Stick-Fassung

`node web/tools/stick.mjs` setzt `globalThis.__DIGITAL_WERKSTATT_STICK = true`; das Tor gibt dann sofort frei. Die
Stick-Datei ist für den Unterricht mit erteiltem Zugang bestimmt und wird nur so ausgegeben.
