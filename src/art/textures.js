import { SPRITES } from './sprites.js';
import { PALETTE } from './palette.js';

const files = import.meta.glob('./files/*.{png,jpg}', { eager: true, query: '?url', import: 'default' });

const keyOf = (path) => path.split('/').pop().replace(/\.\w+$/, '');

export function loadArtwork(scene) {
  for (const [path, url] of Object.entries(files)) scene.load.image(keyOf(path), url);
}

/** Scale that fits a picture into its space from sprites.js. */
export function artScale(scene, key) {
  const box = SPRITES[key];
  if (box.like) return artScale(scene, box.like);
  const { width, height } = scene.textures.get(key).getSourceImage();
  const pick = box.fill ? Math.max : Math.min;
  return pick(box.width / width, box.height / height);
}

export function addArt(scene, key, x = 0, y = 0) {
  const scale = artScale(scene, key);
  return scene.add.image(x, y + (SPRITES[key].shiftY ?? 0) * scale, key).setScale(scale);
}

function canvas(scene, key, width, height, detail, paint) {
  const texture = scene.textures.createCanvas(key, Math.ceil(width * detail), Math.ceil(height * detail));
  const ctx = texture.getContext();
  ctx.scale(detail, detail);
  ctx.translate(width / 2, height / 2);
  paint(ctx, width, height);
  texture.refresh();
}

/** Soft dots and stars for glows, smoke and bursts. */
export function createEffects(scene) {
  const radial = (stops) => (ctx, w) => {
    const g = ctx.createRadialGradient(0, 0, 0, 0, 0, w / 2);
    stops.forEach(([at, c]) => g.addColorStop(at, c));
    ctx.fillStyle = g;
    ctx.fillRect(-w / 2, -w / 2, w, w);
  };
  canvas(scene, 'glow', 128, 128, 1, radial([[0, 'rgba(255,255,255,1)'], [0.35, 'rgba(255,255,255,.45)'], [1, 'rgba(255,255,255,0)']]));
  canvas(scene, 'smoke', 64, 64, 1, radial([[0, 'rgba(255,255,255,.7)'], [1, 'rgba(255,255,255,0)']]));
  canvas(scene, 'spark', 32, 32, 2, (ctx) => {
    ctx.fillStyle = '#fff';
    ctx.beginPath();
    ctx.moveTo(0, -15);
    for (const [x, y] of [[15, 0], [0, 15], [-15, 0], [0, -15]]) ctx.quadraticCurveTo(0, 0, x, y);
    ctx.fill();
  });
}

/** Seeded, so the paper looks the same on every visit. */
function seeded(seed) {
  let s = seed;
  return () => ((s = (s * 16807) % 2147483647) - 1) / 2147483646;
}

/** Cream paper with a pencil border. */
export function createPaperTexture(scene, key, width, height) {
  canvas(scene, key, width + 16, height + 16, 2, (ctx) => {
    const rand = seeded(Math.round(width));
    const wobble = () => (rand() - 0.5) * 3;
    const sheet = new Path2D();
    sheet.roundRect(-width / 2, -height / 2, width, height, [24, 19, 26, 21]);
    ctx.save();
    ctx.shadowColor = 'rgba(63,47,42,.4)';
    ctx.shadowBlur = 8;
    ctx.shadowOffsetY = 4;
    ctx.fillStyle = PALETTE.paper;
    ctx.fill(sheet);
    ctx.restore();
    ctx.save();
    ctx.clip(sheet);
    ctx.strokeStyle = PALETTE.paperEdge;
    for (let i = 0; i < (width * height) / 700; i++) {
      const x = (rand() - 0.5) * width;
      const y = (rand() - 0.5) * height;
      ctx.beginPath();
      ctx.moveTo(x, y);
      ctx.lineTo(x + 7 + wobble(), y + wobble());
      ctx.stroke();
    }
    ctx.restore();
    // Two slightly offset strokes read as a pencil line gone over twice.
    ctx.strokeStyle = PALETTE.pencil;
    ctx.lineWidth = 2;
    ctx.stroke(sheet);
    ctx.translate(0.9, -0.7);
    ctx.globalAlpha = 0.35;
    ctx.lineWidth = 1.2;
    ctx.stroke(sheet);
  });
}
