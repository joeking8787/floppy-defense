import { BOARD, LAYOUT } from '../config.js';

const { board } = LAYOUT;

export function pathX(x) {
  return board.x + x * board.cellWidth;
}

export function cellCenter(row, col) {
  return { x: pathX(col + 0.5), y: board.y + (row + 0.5) * board.cellHeight };
}

/** The path space under a point, or null. A near miss counts as the closest space. */
export function cellAt(x, y) {
  const margin = LAYOUT.dropMargin;
  const right = board.x + BOARD.cols * board.cellWidth;
  const bottom = board.y + BOARD.rows * board.cellHeight;
  if (x < board.x - margin || x > right + margin || y < board.y - margin || y > bottom + margin) {
    return null;
  }
  const clamp = (value, max) => Math.min(Math.max(Math.floor(value), 0), max - 1);
  return {
    row: clamp((y - board.y) / board.cellHeight, BOARD.rows),
    col: clamp((x - board.x) / board.cellWidth, BOARD.cols),
  };
}

/** Scale that fits the whole design area on a screen of this size. */
export function fitView(width, height) {
  return Math.min(width / LAYOUT.width, height / LAYOUT.height);
}
