import { mkdirSync, mkdtempSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { expect, test } from 'vitest';
import { listOfflineFiles } from '../build/offline-plugin.js';

test('lists every built file except the service worker, and changes version with the contents', () => {
  const folder = mkdtempSync(join(tmpdir(), 'floppy-'));
  mkdirSync(join(folder, 'assets'));
  writeFileSync(join(folder, 'index.html'), 'page');
  writeFileSync(join(folder, 'sw.js'), 'worker');
  writeFileSync(join(folder, 'assets', 'game.js'), 'one');
  const before = listOfflineFiles(folder);
  expect(before.files).toEqual(['./assets/game.js', './']);
  writeFileSync(join(folder, 'sw.js'), 'changed worker');
  expect(listOfflineFiles(folder).version).toBe(before.version);
  writeFileSync(join(folder, 'assets', 'game.js'), 'two');
  expect(listOfflineFiles(folder).version).not.toBe(before.version);
});
