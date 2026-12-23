import { PLACEHOLDERS, fillAndSketch, seeded, shape } from './placeholders.js';
import { PALETTE } from './palette.js';

// Any PNG in src/art/files/ named after a placeholder takes its place.
const files = import.meta.glob('./files/*.png', { eager: true, query: '?url', import: 'default' });
const DETAIL = 2.5;

const keyOf = (path) => path.split('/').pop().replace('.png', '');

export function loadArtwork(scene) {
  for (const [path, url] of Object.entries(files)) scene.load.image(keyOf(path), url);
}

function canvas(scene, key, width, height, detail, paint) {
  const texture = scene.textures.createCanvas(key, Math.ceil(width * detail), Math.ceil(height * detail));
  const ctx = texture.getContext();
  ctx.scale(detail, detail);
  ctx.translate(width / 2, height / 2);
  paint(ctx, width, height);
  texture.refresh();
}

/** Scale that fits a picture into the space its placeholder takes up. */
export function artScale(scene, key) {
  const { width, height } = scene.textures.get(key).getSourceImage();
  const box = PLACEHOLDERS[key];
  const pick = key === 'background' ? Math.max : Math.min;
  return pick(box.width / width, box.height / height);
}

export const addArt = (scene, key, x = 0, y = 0) => scene.add.image(x, y, key).setScale(artScale(scene, key));

export function createTextures(scene) {
  for (const [key, art] of Object.entries(PLACEHOLDERS)) {
    if (!scene.textures.exists(key)) canvas(scene, key, art.width, art.height, art.detail ?? DETAIL, art.paint);
  }
  for (const key of ['glimmerbug', 'puffpaw', 'shellsnail']) createCorruptedLook(scene, key);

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
    ctx.fill(shape((p) => {
      p.moveTo(0, -15);
      for (const [x, y] of [[15, 0], [0, 15], [-15, 0], [0, -15]]) p.quadraticCurveTo(0, 0, x, y);
    }));
  });
  canvas(scene, 'swirl', 190, 190, 2, paintSwirl);
}

/** Builds the dimmed copy and the violet cracks from the healthy picture, so one drawing serves both. */
function createCorruptedLook(scene, key) {
  const source = scene.textures.get(key).getSourceImage();
  const { width: w, height: h } = source;
  const layer = (name, paint) => {
    const texture = scene.textures.createCanvas(`${key}-${name}`, w, h);
    paint(texture.getContext());
    texture.refresh();
  };
  layer('dim', (ctx) => {
    ctx.drawImage(source, 0, 0);
    ctx.globalCompositeOperation = 'saturation';
    ctx.fillStyle = 'hsl(270 14% 50%)';
    ctx.fillRect(0, 0, w, h);
    ctx.globalCompositeOperation = 'multiply';
    ctx.fillStyle = '#8f83a8';
    ctx.fillRect(0, 0, w, h);
    ctx.globalCompositeOperation = 'destination-in';
    ctx.drawImage(source, 0, 0);
  });
  layer('cracks', (ctx) => {
    const rand = seeded(key.length * 991);
    const unit = Math.min(w, h) / 100;
    const cracks = new Path2D();
    const branch = (x, y, angle, length, depth) => {
      cracks.moveTo(x, y);
      for (let i = 0; i < 3; i++) {
        angle += (rand() - 0.5) * 1.3;
        x += (Math.cos(angle) * length) / 3;
        y += (Math.sin(angle) * length) / 3;
        cracks.lineTo(x, y);
        if (depth && i < 2) branch(x, y, angle + (rand() < 0.5 ? -1 : 1), length * 0.55, depth - 1);
      }
    };
    for (let i = 0; i < 5; i++) {
      const a = (i / 5) * Math.PI * 2 + rand();
      branch(w / 2 + Math.cos(a) * w * 0.44, h / 2 + Math.sin(a) * h * 0.44, a + Math.PI, 36 * unit, 2);
    }
    ctx.lineCap = ctx.lineJoin = 'round';
    for (const [color, width] of [['rgba(141,86,221,.45)', 6], ['#7b3fd0', 2.6], ['#dcb8ff', 1]]) {
      ctx.strokeStyle = color;
      ctx.lineWidth = width * unit;
      ctx.stroke(cracks);
    }
    ctx.globalCompositeOperation = 'destination-in';
    ctx.drawImage(source, 0, 0);
  });
}

function paintSwirl(ctx) {
  const g = ctx.createRadialGradient(0, 0, 4, 0, 0, 92);
  [[0, '#fffbe0'], [0.25, '#c8f3ea'], [0.6, '#7fb7dd'], [1, '#7a68c4']].forEach(([at, c]) => g.addColorStop(at, c));
  ctx.fillStyle = g;
  ctx.beginPath();
  ctx.arc(0, 0, 92, 0, Math.PI * 2);
  ctx.fill();
  ctx.lineCap = 'round';
  for (let arm = 0; arm < 5; arm++) {
    ctx.strokeStyle = arm % 2 ? 'rgba(255,255,255,.6)' : 'rgba(255,236,170,.6)';
    ctx.lineWidth = 6;
    ctx.beginPath();
    for (let t = 0.1; t < 1; t += 0.04) {
      const a = (arm * Math.PI * 2) / 5 + t * 3.4;
      ctx.lineTo(Math.cos(a) * t * 82, Math.sin(a) * t * 82);
    }
    ctx.stroke();
  }
}

/** The three paths: lighter moss with a mossy pad for every space. */
export function createPathsTexture(scene, board, rows, cols) {
  const pad = 40;
  const width = cols * board.cellWidth + pad * 2;
  const height = rows * board.cellHeight + pad * 2;
  canvas(scene, 'paths', width, height, 2, (ctx) => {
    const rand = seeded(12);
    ctx.translate(-width / 2 + pad, -height / 2 + pad);
    for (let row = 0; row < rows; row++) {
      const mid = (row + 0.5) * board.cellHeight;
      const reach = board.cellHeight * 0.41;
      const edge = (side) => Array.from({ length: 13 }, (_, i) => [
        -22 + (i * (cols * board.cellWidth + 44)) / 12,
        mid + side * (reach + (rand() - 0.5) * 11),
      ]);
      const outline = [...edge(-1), ...edge(1).reverse()];
      const path = shape((p) => {
        const middle = (a, b) => [(a[0] + b[0]) / 2, (a[1] + b[1]) / 2];
        p.moveTo(...middle(outline.at(-1), outline[0]));
        outline.forEach((pt, i) => p.quadraticCurveTo(...pt, ...middle(pt, outline[(i + 1) % outline.length])));
        p.closePath();
      });
      ctx.save();
      ctx.shadowColor = 'rgba(35,60,45,.5)';
      ctx.shadowBlur = 14;
      ctx.shadowOffsetY = 7;
      ctx.fillStyle = PALETTE.mossLight;
      ctx.fill(path);
      ctx.restore();
      ctx.save();
      ctx.clip(path);
      for (let i = 0; i < 240; i++) {
        ctx.fillStyle = rand() < 0.5 ? 'rgba(222,232,176,.35)' : 'rgba(134,166,96,.28)';
        ctx.beginPath();
        ctx.ellipse(rand() * cols * board.cellWidth, mid + (rand() - 0.5) * reach * 2, 5 + rand() * 20, 2 + rand() * 6, 0, 0, 7);
        ctx.fill();
      }
      ctx.restore();
      ctx.globalAlpha = 0.55;
      for (let col = 0; col < cols; col++) {
        const spot = new Path2D();
        spot.ellipse((col + 0.5) * board.cellWidth, mid + 30, 54, 23, 0, 0, 7);
        fillAndSketch(ctx, spot, PALETTE.mossPale, 1.4);
      }
      ctx.globalAlpha = 1;
    }
  });
}

/** Cream paper with a pencil border. */
export function createPaperTexture(scene, key, width, height) {
  canvas(scene, key, width + 16, height + 16, 2, (ctx) => {
    const rand = seeded(Math.round(width));
    const x = width / 2;
    const y = height / 2;
    const wobble = () => (rand() - 0.5) * 3;
    const sheet = shape((p) => p.roundRect(-x, -y, width, height, [24, 19, 26, 21]));
    ctx.save();
    ctx.shadowColor = 'rgba(35,50,40,.4)';
    ctx.shadowBlur = 8;
    ctx.shadowOffsetY = 4;
    ctx.fillStyle = PALETTE.paper;
    ctx.fill(sheet);
    ctx.restore();
    fillAndSketch(ctx, sheet, PALETTE.paper, 2);
    ctx.save();
    ctx.clip(sheet);
    ctx.strokeStyle = PALETTE.paperEdge;
    ctx.lineWidth = 1;
    for (let i = 0; i < (width * height) / 700; i++) {
      const px = (rand() - 0.5) * width;
      const py = (rand() - 0.5) * height;
      ctx.beginPath();
      ctx.moveTo(px, py);
      ctx.lineTo(px + 7 + wobble(), py + wobble());
      ctx.stroke();
    }
    ctx.restore();
  });
}
