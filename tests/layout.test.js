import { describe, expect, test } from 'vitest';
import { cellAt, cellCenter, fitView, pathX } from '../src/sim/layout.js';
import { LAYOUT } from '../src/config.js';

test('the middle of every space maps back to that space', () => {
  for (let row = 0; row < 3; row++) {
    for (let col = 0; col < 5; col++) {
      const { x, y } = cellCenter(row, col);
      expect(cellAt(x, y)).toEqual({ row, col });
    }
  }
});

test('letting go just outside the paths still counts, far away does not', () => {
  const { x, y, cellHeight } = LAYOUT.board;
  expect(cellAt(x - 10, y + 5)).toEqual({ row: 0, col: 0 });
  expect(cellAt(x - 100, y + 5)).toBeNull();
  expect(cellAt(x + 5, y + cellHeight * 3 + 90)).toBeNull();
});

test('a corrupted Familiar halfway through a space is drawn at its middle', () => {
  expect(pathX(2.5)).toBe(cellCenter(0, 2).x);
});

describe('on every iPad size in landscape', () => {
  test.each([
    [1024, 768], [1133, 744], [1080, 810], [1180, 820], [1194, 834], [1366, 1024],
    [1180, 746], // Safari with its bars showing
  ])('%i x %i shows the whole game with 64 point touch targets', (w, h) => {
    const scale = fitView(w, h);
    expect(LAYOUT.width * scale).toBeLessThanOrEqual(w + 0.01);
    expect(LAYOUT.height * scale).toBeLessThanOrEqual(h + 0.01);
    expect(LAYOUT.tray.slot * scale).toBeGreaterThanOrEqual(64);
    expect(LAYOUT.board.cellWidth * scale).toBeGreaterThanOrEqual(64);
  });
});
