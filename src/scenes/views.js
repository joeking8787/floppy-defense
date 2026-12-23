import Phaser from 'phaser';
import { addArt, artScale } from '../art/textures.js';
import { PALETTE, toNumber } from '../art/palette.js';
import { FAMILIARS } from '../config.js';

const calm = window.matchMedia('(prefers-reduced-motion: reduce)');

/** A defender Familiar: its picture, a soft shadow and its rarity glow. */
export class FamiliarView {
  constructor(scene, familiar, x, y) {
    this.scene = scene;
    this.familiar = familiar;
    const tint = toNumber(PALETTE.rarity[FAMILIARS[familiar.kind].rarity]);
    this.aura = scene.add.image(0, 26, 'glow').setTint(tint).setAlpha(0.75).setDisplaySize(140, 84);
    this.art = addArt(scene, familiar.kind);
    this.root = scene.add.container(x, y, [this.aura, this.art]).setDepth(10);
    this.bobAt = Math.random() * Math.PI * 2;
  }

  bob(time) {
    this.art.y = calm.matches ? 0 : Math.sin(time / 520 + this.bobAt) * 4;
  }

  glideTo(x, y, scale) {
    this.scene.tweens.killTweensOf(this.root);
    this.scene.tweens.add({ targets: this.root, x, y, scale, duration: 220, ease: 'Back.out' });
  }

  cast() {
    const base = artScale(this.scene, this.familiar.kind);
    this.scene.tweens.killTweensOf(this.art);
    this.art.setScale(base);
    this.scene.tweens.add({ targets: this.art, scale: base * 1.12, duration: 90, yoyo: true });
  }
}

/** A corrupted Familiar: its healthy picture waits underneath the blighted one. */
export class CorruptedView {
  constructor(scene, target) {
    this.scene = scene;
    this.target = target;
    this.bright = addArt(scene, target.kind).setAlpha(0);
    this.dim = addArt(scene, `${target.kind}-corrupted`);
    this.creature = scene.add.container(0, 0, [this.bright, this.dim]);
    this.shadow = scene.add.image(0, 48, 'smoke').setTint(0x2c3440).setAlpha(0.35).setDisplaySize(100, 30);
    this.smoke = scene.add.particles(0, 12, 'smoke', {
      tint: [0x4b3d63, 0x6a5488],
      alpha: { start: 0.25, end: 0 },
      scale: { start: 0.55, end: 1.2 },
      speedY: { min: -34, max: -14 },
      speedX: { min: -10, max: 24 },
      lifespan: 1300,
      frequency: 150,
      emitZone: { type: 'random', source: new Phaser.Geom.Ellipse(0, 6, 78, 56) },
    });
    this.barBack = scene.add.rectangle(0, -62, 66, 9, 0x3b2f4a, 0.75).setStrokeStyle(1.5, 0xfbf1da, 0.9);
    this.bar = scene.add.rectangle(-31, -62, 62, 5, toNumber(PALETTE.violetBright)).setOrigin(0, 0.5);
    this.root = scene.add.container(0, 0, [this.shadow, this.smoke, this.creature, this.barBack, this.bar]);
    this.root.setDepth(20 + target.row).setAlpha(0);
    scene.tweens.add({ targets: this.root, alpha: 1, duration: 500 });
    this.phase = Math.random() * 100;
  }

  update(time, x, y) {
    const { blight, maxBlight, slow } = this.target;
    this.root.setPosition(x, y);
    const t = time / 1000 + this.phase;
    // Slow overlapping waves, like a candle, never a strobe.
    const flicker = calm.matches ? 0 : Math.sin(t * 5.1) * 0.5 + Math.sin(t * 8.3) * 0.5;
    this.creature.y = calm.matches ? 0 : Math.sin(t * 1.9) * 6;
    this.creature.setAlpha(0.88 + flicker * 0.1);
    this.bar.scaleX = Math.max(blight / maxBlight, 0.02);
    if (slow) this.dim.setTint(0xa8dcff);
    else this.dim.clearTint();
  }

  hit() {
    this.scene.tweens.killTweensOf(this.creature);
    this.creature.setScale(1);
    this.scene.tweens.add({ targets: this.creature, scaleX: 1.1, scaleY: 0.92, duration: 70, yoyo: true });
  }

  /** Moss-glow drains the Blight, the light comes back, then it flies home. */
  cleanse(home, onHome) {
    const { scene, root, creature } = this;
    this.smoke.stop();
    scene.tweens.killTweensOf([root, creature]);
    root.setAlpha(1).setDepth(35);
    this.dim.clearTint();
    creature.setAlpha(1).setScale(1);
    this.bar.setVisible(false);
    this.barBack.setVisible(false);
    const ring = addArt(scene, 'cleanse-ring').setAlpha(0);
    const ringScale = ring.scale;
    ring.setScale(ringScale * 0.3);
    root.addAt(ring, 0);
    const wash = scene.add.image(0, 0, 'glow').setTint(toNumber(PALETTE.glow)).setAlpha(0).setDisplaySize(130, 130);
    root.add(wash);
    scene.tweens.add({ targets: ring, alpha: 1, scale: ringScale, duration: 420, ease: 'Back.out' });
    scene.tweens.add({ targets: wash, alpha: 0.6, duration: 320, yoyo: true });
    scene.tweens.add({ targets: this.bright, alpha: 1, duration: 300, delay: 260 });
    scene.tweens.add({ targets: this.dim, alpha: 0, duration: 380, delay: 360 });
    scene.time.delayedCall(680, () => {
      scene.burst(root.x, root.y, [0xfff2a8, 0xffffff, 0xa8f57e], 16);
      scene.tweens.add({ targets: ring, alpha: 0, scale: ringScale * 1.25, duration: 500 });
      scene.tweens.add({ targets: creature, scale: 1.18, duration: 170, yoyo: true });
    });
    const start = { x: root.x, y: root.y };
    const path = new Phaser.Curves.QuadraticBezier(
      new Phaser.Math.Vector2(start.x, start.y),
      new Phaser.Math.Vector2((start.x + home.x) / 2, Math.min(start.y, home.y) - 150),
      new Phaser.Math.Vector2(home.x, home.y),
    );
    scene.tweens.addCounter({
      from: 0,
      to: 1,
      delay: 1080,
      duration: 700 + Math.abs(start.x - home.x) * 0.7,
      ease: 'Sine.inOut',
      onUpdate: (tween) => {
        const point = path.getPoint(tween.getValue());
        root.setPosition(point.x, point.y).setScale(1 - tween.getValue() * 0.6);
      },
      onComplete: () => {
        root.destroy();
        onHome();
      },
    });
  }

  /** Slipped past: it fades out and will come through the portal another time. */
  fadeAway() {
    this.scene.tweens.add({ targets: this.root, alpha: 0, x: this.root.x - 46, duration: 500, onComplete: () => this.root.destroy() });
  }
}
