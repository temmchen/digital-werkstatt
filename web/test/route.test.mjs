// MATLAB and the web must draw identical wires. build/geometry.json is written by
// tests/dumpGeometry.m; without it (no MATLAB at hand) the comparison is skipped.
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync, existsSync } from 'node:fs';
import { join, dirname } from 'node:path';
import { fileURLToPath } from 'node:url';
import { layout } from '../js/core/layout.js';

const root = join(dirname(fileURLToPath(import.meta.url)), '..', '..');
const dumpFile = join(root, 'build', 'geometry.json');

const toRows = (m) => {
  if (!m || m.length === 0) return [];
  return Array.isArray(m[0]) ? m : [m];
};

test('wire geometry equals MATLAB', { skip: !existsSync(dumpFile) && 'build/geometry.json missing' }, () => {
  const dump = JSON.parse(readFileSync(dumpFile, 'utf8'));
  for (const entry of dump) {
    const [file, part] = entry.name.split(':');
    const folder = file.startsWith('R') ? 'reference' : 'exercises';
    const data = JSON.parse(readFileSync(join(root, 'shared', folder, file), 'utf8'));
    const circuit = part === 'faulty' ? data.task.faulty : data.circuit;
    const geo = layout(circuit);
    const expected = [].concat(entry.wires ?? []).map(toRows);
    assert.deepEqual(geo.wires, expected, `${entry.name}: wires`);
    assert.deepEqual(geo.dots, toRows(entry.dots), `${entry.name}: dots`);
  }
});
