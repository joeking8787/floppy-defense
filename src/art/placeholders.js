// Simple soft-pencil stand-ins, drawn in code until the real artwork arrives.
// Each painter draws around (0, 0) in design units.
import { PALETTE } from './palette.js';

const INK = PALETTE.pencil;

function fillAndSketch(ctx, path, fill, width = 2.2) {
  ctx.fillStyle = fill;
  ctx.fill(path);
  ctx.strokeStyle = INK;
  ctx.lineJoin = ctx.lineCap = 'round';
  // Two slightly offset strokes read as a pencil line gone over twice.
  for (const [dx, dy, alpha, w] of [[0, 0, 0.9, width], [0.9, -0.7, 0.35, width * 0.6]]) {
    ctx.save();
    ctx.translate(dx, dy);
    ctx.globalAlpha *= alpha;
    ctx.lineWidth = w;
    ctx.stroke(path);
    ctx.restore();
  }
}

function shape(build) {
  const path = new Path2D();
  build(path);
  return path;
}

const ellipse = (x, y, rx, ry, turn = 0) => shape((p) => p.ellipse(x, y, rx, ry, turn, 0, Math.PI * 2));

function soft(ctx, x, y, r, inner, outer) {
  const g = ctx.createRadialGradient(x - r * 0.3, y - r * 0.4, r * 0.1, x, y, r);
  g.addColorStop(0, inner);
  g.addColorStop(1, outer);
  return g;
}

function face(ctx, x, y, s = 1) {
  ctx.save();
  ctx.translate(x, y);
  ctx.scale(s, s);
  for (const side of [-1, 1]) {
    ctx.fillStyle = INK;
    ctx.fill(ellipse(side * 10, 0, 3.6, 4.8));
    ctx.fillStyle = '#fff';
    ctx.fill(ellipse(side * 10 - 1.2, -1.8, 1.4, 1.6));
    ctx.globalAlpha = 0.6;
    ctx.fillStyle = PALETTE.blush;
    ctx.fill(ellipse(side * 18, 7, 5, 3.4));
    ctx.globalAlpha = 1;
  }
  ctx.strokeStyle = INK;
  ctx.lineWidth = 2;
  ctx.lineCap = 'round';
  ctx.stroke(shape((p) => p.arc(0, 4, 4.6, 0.25, Math.PI - 0.25)));
  ctx.restore();
}

function twinkle(ctx) {
  const star = shape((p) => {
    const points = [];
    for (let i = 0; i < 10; i++) {
      const r = i % 2 ? 27 : 50;
      const a = -Math.PI / 2 + (i * Math.PI) / 5;
      points.push([Math.cos(a) * r, Math.sin(a) * r + 3]);
    }
    const mid = (a, b) => [(a[0] + b[0]) / 2, (a[1] + b[1]) / 2];
    p.moveTo(...mid(points[9], points[0]));
    points.forEach((pt, i) => p.quadraticCurveTo(...pt, ...mid(pt, points[(i + 1) % 10])));
    p.closePath();
  });
  fillAndSketch(ctx, star, soft(ctx, 0, 0, 50, '#fff3b0', '#ffc845'));
  face(ctx, 0, 1, 1.05);
}

function mariposa(ctx) {
  const rainbow = (side) => {
    const g = ctx.createLinearGradient(side * 6, 0, side * 50, 0);
    ['#ffb3c8', '#ffd59a', '#fbf0a0', '#a9e3b8', '#9fcdf5', '#cbb0f2'].forEach((c, i) => g.addColorStop(i / 5, c));
    return g;
  };
  for (const side of [-1, 1]) {
    fillAndSketch(ctx, ellipse(side * 23, 22, 17, 22, side * -0.5), rainbow(side));
    fillAndSketch(ctx, ellipse(side * 28, -14, 23, 30, side * 0.6), rainbow(side));
    ctx.fillStyle = 'rgba(255,255,255,.6)';
    ctx.fill(ellipse(side * 34, -20, 7, 10, side * 0.6));
  }
  ctx.strokeStyle = INK;
  ctx.lineWidth = 2;
  for (const side of [-1, 1]) {
    ctx.stroke(shape((p) => { p.moveTo(side * 5, -26); p.quadraticCurveTo(side * 6, -42, side * 15, -44); }));
  }
  fillAndSketch(ctx, ellipse(0, 18, 9, 24), '#c9a2e8');
  fillAndSketch(ctx, ellipse(0, -12, 18, 17), '#fbe6d8');
  face(ctx, 0, -12, 0.72);
}

function tufted(cx, cy, r, count, depth, turn = 0) {
  return shape((p) => {
    for (let i = 0; i <= count * 2; i++) {
      const a = turn + (i * Math.PI) / count;
      const radius = i % 2 ? r + depth : r;
      const x = cx + Math.cos(a) * radius;
      const y = cy + Math.sin(a) * radius;
      if (i) p.lineTo(x, y);
      else p.moveTo(x, y);
    }
    p.closePath();
  });
}

function grizzla(ctx) {
  for (const side of [-1, 1]) fillAndSketch(ctx, ellipse(side * 25, -29, 11, 11), '#c8e6f5');
  fillAndSketch(ctx, tufted(0, 4, 37, 13, 9, 0.12), soft(ctx, 0, 0, 48, '#f4fcff', '#a4d3ee'));
  for (const [x, y, h] of [[-13, -34, 16], [0, -38, 22], [13, -34, 16]]) {
    const crystal = shape((p) => { p.moveTo(x - 6, y + 6); p.lineTo(x, y - h * 0.6); p.lineTo(x + 6, y + 6); p.closePath(); });
    fillAndSketch(ctx, crystal, '#dff5ff', 1.8);
  }
  ctx.fillStyle = 'rgba(255,255,255,.75)';
  ctx.fill(ellipse(0, 20, 20, 15));
  face(ctx, 0, 0, 1.05);
}

function unicorn(ctx) {
  const body = soft(ctx, 0, 0, 55, '#ffffff', '#e9e3f5');
  ['#f7bcd4', '#c6b2f0', '#a8d8f0'].forEach((c, i) =>
    fillAndSketch(ctx, ellipse(33 + i * 4, 8 + i * 9, 9, 16, -0.7), c, 1.6));
  for (const x of [-15, 0, 14, 25]) fillAndSketch(ctx, ellipse(x, 40, 6.5, 12), body, 2);
  fillAndSketch(ctx, ellipse(6, 20, 29, 21), body);
  const horn = shape((p) => { p.moveTo(-21, -31); p.lineTo(-19, -57); p.lineTo(-8, -33); p.closePath(); });
  fillAndSketch(ctx, horn, '#ffd876', 2);
  fillAndSketch(ctx, ellipse(3, -31, 6, 12, 0.3), body, 2);
  fillAndSketch(ctx, ellipse(-12, -8, 26, 25), body);
  ['#f7bcd4', '#fbe19a', '#c6b2f0', '#a8d8f0'].forEach((c, i) =>
    fillAndSketch(ctx, ellipse(6 + i * 4, -26 + i * 11, 9, 11, 0.4), c, 1.6));
  face(ctx, -17, -5, 0.85);
}

function glimmerbug(ctx) {
  ctx.fillStyle = soft(ctx, 27, 8, 26, 'rgba(255,246,150,.95)', 'rgba(255,240,120,0)');
  ctx.fill(ellipse(27, 8, 26, 26));
  fillAndSketch(ctx, ellipse(24, 8, 15, 14), '#fff0a0');
  for (const turn of [-0.35, 0.25]) fillAndSketch(ctx, ellipse(12, -20, 11, 21, turn + 0.4), 'rgba(222,244,240,.95)', 1.8);
  ctx.strokeStyle = INK;
  ctx.lineWidth = 2;
  for (const x of [-22, -10]) ctx.stroke(shape((p) => { p.moveTo(x, -14); p.quadraticCurveTo(x - 4, -32, x - 10, -33); }));
  fillAndSketch(ctx, ellipse(-9, 6, 27, 24), soft(ctx, -9, 6, 28, '#c9f0c4', '#79c39a'));
  face(ctx, -14, 5, 0.9);
}

function puffpaw(ctx) {
  for (const side of [-1, 1]) {
    fillAndSketch(ctx, ellipse(side * 23, -33, 11, 17, side * 0.4), '#f6cfae');
    fillAndSketch(ctx, ellipse(side * 18, 41, 13, 9), '#fff1df');
  }
  fillAndSketch(ctx, tufted(0, 3, 38, 17, 6), soft(ctx, 0, 0, 46, '#fff3e2', '#f3bd95'));
  ctx.fillStyle = 'rgba(255,255,255,.6)';
  ctx.fill(ellipse(0, 20, 20, 14));
  face(ctx, 0, 0, 1.1);
}

function shellsnail(ctx) {
  const foot = shape((p) => {
    p.moveTo(-46, 8);
    p.quadraticCurveTo(-44, 42, -10, 42);
    p.lineTo(40, 42);
    p.quadraticCurveTo(54, 42, 50, 34);
    p.quadraticCurveTo(10, 30, -8, 8);
    p.closePath();
  });
  ctx.strokeStyle = INK;
  ctx.lineWidth = 2.4;
  for (const x of [-38, -24]) {
    ctx.stroke(shape((p) => { p.moveTo(x, -8); p.lineTo(x - 3, -28); }));
    fillAndSketch(ctx, ellipse(x - 3, -30, 4, 4), '#fbe3c0', 1.8);
  }
  fillAndSketch(ctx, foot, '#fbe3c0');
  fillAndSketch(ctx, ellipse(-30, 6, 20, 19), '#fbe3c0');
  fillAndSketch(ctx, ellipse(15, 2, 33, 33), soft(ctx, 15, 2, 34, '#f8cfe0', '#9f9be0'));
  ctx.lineWidth = 2.6;
  ctx.stroke(shape((p) => {
    for (let a = 0; a < Math.PI * 4.6; a += 0.2) p.lineTo(15 + Math.cos(a) * a * 1.75, 2 + Math.sin(a) * a * 1.75);
  }));
  face(ctx, -33, 6, 0.75);
}

function floppy(ctx) {
  const fur = '#fbc4d2';
  for (const side of [-1, 1]) {
    fillAndSketch(ctx, ellipse(side * 13, -58, 9, 27, side * 0.22), fur);
    ctx.fillStyle = '#fde4e8';
    ctx.fill(ellipse(side * 13, -56, 4, 18, side * 0.22));
    fillAndSketch(ctx, ellipse(side * 11, 76, 10, 7), fur);
    fillAndSketch(ctx, ellipse(side * 26, 32, 7, 16, side * -0.5), fur);
  }
  const pinafore = shape((p) => {
    p.moveTo(-15, 12);
    p.lineTo(15, 12);
    p.quadraticCurveTo(24, 45, 33, 68);
    p.quadraticCurveTo(0, 78, -33, 68);
    p.quadraticCurveTo(-24, 45, -15, 12);
  });
  fillAndSketch(ctx, pinafore, '#7189b8');
  fillAndSketch(ctx, ellipse(0, 16, 15, 7), '#fff8ea', 1.8);
  fillAndSketch(ctx, ellipse(0, -14, 31, 27), soft(ctx, 0, -14, 34, '#ffe2e8', fur));
  face(ctx, 0, -11, 1.1);
}

function nook(ctx) {
  const trunk = shape((p) => {
    p.moveTo(-88, 118);
    p.quadraticCurveTo(-70, 60, -76, -30);
    p.lineTo(76, -30);
    p.quadraticCurveTo(70, 60, 96, 118);
    p.quadraticCurveTo(0, 134, -88, 118);
  });
  fillAndSketch(ctx, trunk, '#b98a63', 3);
  ctx.strokeStyle = 'rgba(77,59,71,.3)';
  ctx.lineWidth = 2;
  for (const x of [-60, -52, 54, 62]) ctx.stroke(shape((p) => { p.moveTo(x, -10); p.quadraticCurveTo(x + 6, 40, x - 4, 100); }));
  const roof = shape((p) => {
    p.moveTo(-112, -18);
    p.bezierCurveTo(-106, -98, -50, -128, 0, -128);
    p.bezierCurveTo(50, -128, 106, -98, 112, -18);
    p.quadraticCurveTo(0, 14, -112, -18);
  });
  fillAndSketch(ctx, roof, '#91ad62', 3);
  ctx.fillStyle = 'rgba(214,226,165,.75)';
  for (const [x, y, r] of [[-60, -62, 17], [-10, -92, 21], [48, -72, 15], [14, -42, 12], [-84, -34, 9], [84, -36, 10]]) ctx.fill(ellipse(x, y, r, r * 0.65));
  const door = shape((p) => { p.moveTo(-36, 119); p.lineTo(-36, 58); p.arc(0, 58, 36, Math.PI, 0); p.lineTo(36, 119); p.closePath(); });
  fillAndSketch(ctx, door, soft(ctx, 0, 76, 56, '#fff6c4', '#f2b35d'), 3);
  for (const side of [-1, 1]) fillAndSketch(ctx, ellipse(side * 55, 26, 11, 13), '#ffe9a0', 2);
}

/** Seeded, so the forest is the same on every visit. */
function seeded(seed) {
  let s = seed;
  return () => ((s = (s * 16807) % 2147483647) - 1) / 2147483646;
}

function background(ctx, w, h) {
  const rand = seeded(77);
  const sky = ctx.createLinearGradient(0, -h / 2, 0, h / 2);
  [[0, '#dfe9c2'], [0.3, '#a9c592'], [0.42, '#7f9f6b'], [1, '#5b7d56']].forEach(([at, c]) => sky.addColorStop(at, c));
  ctx.fillStyle = sky;
  ctx.fillRect(-w / 2, -h / 2, w, h);
  // Three rows of trunks, paler the further away they stand.
  [['#b7cda0', 24, 30], ['#8fae84', 36, 19], ['#64876a', 56, 12]].forEach(([color, width, count], layer) => {
    ctx.fillStyle = color;
    for (let i = 0; i < count; i++) {
      const x = -w / 2 + ((i + rand() * 0.8) * w) / count;
      const foot = -h * 0.27 + layer * 34 + rand() * 20;
      const half = width * (0.35 + rand() * 0.25);
      ctx.beginPath();
      ctx.moveTo(x - half * 0.7, -h / 2);
      ctx.quadraticCurveTo(x - half * 0.7, foot - 60, x - half * 1.7, foot);
      ctx.lineTo(x + half * 1.7, foot);
      ctx.quadraticCurveTo(x + half * 0.7, foot - 60, x + half * 0.7, -h / 2);
      ctx.fill();
    }
  });
  // Moss, dabbed on like coloured pencil.
  for (let i = 0; i < 2600; i++) {
    const y = -h * 0.24 + rand() * h * 0.76;
    ctx.fillStyle = ['#6f915c', '#86a768', '#527552', '#9dba76'][Math.floor(rand() * 4)];
    ctx.globalAlpha = 0.1 + rand() * 0.18;
    ctx.fill(ellipse(-w / 2 + rand() * w, y, 8 + rand() * 40, 3 + rand() * 10, rand() - 0.5));
  }
  ctx.globalAlpha = 1;
  for (let i = 0; i < 90; i++) {
    const x = -w / 2 + rand() * w;
    const y = -h * 0.2 + rand() * h * 0.7;
    ctx.strokeStyle = 'rgba(52,80,58,.45)';
    ctx.lineWidth = 2;
    for (const lean of [-7, 0, 7]) ctx.stroke(shape((p) => { p.moveTo(x, y); p.quadraticCurveTo(x + lean * 0.3, y - 9, x + lean, y - 15); }));
  }
}

export const PLACEHOLDERS = {
  twinkle: { width: 110, height: 110, paint: twinkle },
  mariposa: { width: 110, height: 110, paint: mariposa },
  grizzla: { width: 110, height: 110, paint: grizzla },
  unicorn: { width: 120, height: 124, paint: unicorn },
  glimmerbug: { width: 110, height: 90, paint: glimmerbug },
  puffpaw: { width: 110, height: 110, paint: puffpaw },
  shellsnail: { width: 116, height: 100, paint: shellsnail },
  floppy: { width: 90, height: 180, paint: floppy },
  nook: { width: 240, height: 270, paint: nook },
  background: { width: 1800, height: 1240, paint: background, detail: 1 },
};

export { fillAndSketch, seeded, shape };
