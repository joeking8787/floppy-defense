import { existsSync } from 'node:fs';
import { expect, test } from 'vitest';
import { SPRITES } from '../src/art/sprites.js';
import { CORRUPTED, FAMILIARS } from '../src/config.js';

const hasPicture = (name) => ['png', 'jpg'].some((type) => existsSync(new URL(`../src/art/files/${name}.${type}`, import.meta.url)));

test('every picture the game places has a file', () => {
  expect(Object.keys(SPRITES).filter((name) => !hasPicture(name))).toEqual([]);
});

test('every Familiar has a picture, and corrupted ones have both looks', () => {
  const needed = [...Object.keys(FAMILIARS), ...Object.keys(CORRUPTED).flatMap((kind) => [kind, `${kind}-corrupted`])];
  expect(needed.filter((name) => !SPRITES[name])).toEqual([]);
});
