// The student edition (web only, no MATLAB) builds from this repository.
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { existsSync, mkdtempSync, readFileSync, rmSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { build } from '../tools/schuelerfassung.mjs';

test('student edition: web only, guides without MATLAB', () => {
  const dir = build(mkdtempSync(join(tmpdir(), 'dw-schueler-')));
  try {
    for (const f of ['README.md', 'web/index.html', 'shared/catalog.json', 'config/dw-config.json', 'docs/de/Schuelerheft.md',
      'docs/fr/Cahier_eleve.md', 'docs/img/werkstatt.png', '.github/workflows/pages.yml', 'LICENSE']) {
      assert.ok(existsSync(join(dir, f)), f);
    }
    for (const f of ['+dw', 'DigitalWerkstatt.m', 'tests', 'docs/de/Lehrerhandbuch.md', 'web/test/route.test.mjs']) {
      assert.ok(!existsSync(join(dir, f)), f);
    }
    for (const f of ['docs/de/Schuelerheft.md', 'docs/fr/Cahier_eleve.md']) {
      assert.doesNotMatch(readFileSync(join(dir, f), 'utf8'), /matlab/i, f);
    }
  } finally {
    rmSync(dir, { recursive: true, force: true });
  }
});
