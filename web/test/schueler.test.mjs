// The student edition (web only, no MATLAB) builds from this repository.
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { existsSync, mkdtempSync, readFileSync, rmSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';
import { build } from '../tools/schuelerfassung.mjs';

test('student edition: web only, guides without MATLAB', () => {
  const dir = build(mkdtempSync(join(tmpdir(), 'dw-schueler-')));
  try {
    for (const f of ['README.md', 'web/index.html', 'shared/catalog.json', 'config/dw-config.json', 'docs/de/Schuelerheft.md',
      'docs/fr/Cahier_eleve.md', 'docs/img/werkstatt.png', '.github/workflows/pages.yml', 'LICENSE',
      'config/zugang.json', 'web/js/zugang/tor.js', 'web/js/load.js']) {
      assert.ok(existsSync(join(dir, f)), f);
    }
    for (const f of ['+dw', 'DigitalWerkstatt.m', 'tests', 'docs/de/Lehrerhandbuch.md', 'web/test/route.test.mjs',
      'LICENSE-CONTENT.md', 'web/tools/stick.mjs', 'web/test/stick.check.mjs']) {
      assert.ok(!existsSync(join(dir, f)), f);
    }
    for (const f of ['docs/de/Schuelerheft.md', 'docs/fr/Cahier_eleve.md']) {
      assert.doesNotMatch(readFileSync(join(dir, f), 'utf8'), /matlab/i, f);
    }
    // licence: all rights reserved, access needed; the access gate ships with the same switch as the full version
    assert.match(readFileSync(join(dir, 'LICENSE'), 'utf8'), /Alle Rechte vorbehalten/);
    const readme = readFileSync(join(dir, 'README.md'), 'utf8');
    assert.match(readme, /Zugang/);
    assert.doesNotMatch(readme, /MIT-Lizenz|CC BY-SA 4\.0 \(/);
    assert.match(readme, /kein Produkt von Siemens/);
    assert.equal(readFileSync(join(dir, 'config/zugang.json'), 'utf8'), readFileSync(join(dirname(fileURLToPath(import.meta.url)), '..', '..', 'config', 'zugang.json'), 'utf8'));
  } finally {
    rmSync(dir, { recursive: true, force: true });
  }
});
