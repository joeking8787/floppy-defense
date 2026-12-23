import Phaser from 'phaser';
import { BOARD, FAMILIARS, LAYOUT, PACING } from '../config.js';
import { Defense } from '../sim/defense.js';
import { cellAt, cellCenter, fitView, pathX } from '../sim/layout.js';
import { addArt, createPaperTexture, createPathsTexture, createTextures, loadArtwork } from '../art/textures.js';
import { PALETTE, toNumber } from '../art/palette.js';
import { CorruptedView, FamiliarView } from './views.js';

const FONT = 'Mali';
const SPARKLES = {
  twinkle: [0xffe27a, 0xffffff],
  mariposa: [0xff9fc0, 0xffe08a, 0x9fe3b4, 0x9fcdf5, 0xcbb0f2],
  grizzla: [0xc9efff, 0xffffff],
  unicorn: [0xfff3c4, 0xf7bcd4, 0xc6b2f0],
};

export class GameScene extends Phaser.Scene {
  constructor() {
    super('game');
  }

  preload() {
    loadArtwork(this);
  }

  create() {
    createTextures(this);
    this.defense = new Defense();
    this.familiarViews = new Map();
    this.corruptedViews = new Map();
    this.held = null;

    this.drawForest();
    this.drawSpaces();
    this.drawPortal();
    this.drawTopBar();
    this.drawTray();
    this.arrangeTray();

    this.input.on('pointerdown', this.pickUp, this);
    this.input.on('pointermove', this.carry, this);
    this.input.on('pointerup', this.letGo, this);
    this.input.on('pointerupoutside', this.letGo, this);
    this.game.events.on('hidden', this.putBack, this);
    this.scale.on('resize', this.fit, this);
    this.fit();
  }

  fit() {
    const { width, height } = this.scale;
    const zoom = fitView(width, height);
    this.cameras.main.setZoom(zoom).centerOn(LAYOUT.width / 2, LAYOUT.height / 2);
    for (const label of this.labels) label.setResolution(Math.max(1, zoom));
  }

  label(x, y, text, size, color = PALETTE.pencil) {
    const label = this.add.text(x, y, text, { fontFamily: FONT, fontStyle: '700', fontSize: size, color });
    label.setPadding(4, 6, 4, 6).setOrigin(0.5);
    (this.labels ??= []).push(label);
    return label;
  }

  drawForest() {
    this.labels = [];
    addArt(this, 'background', LAYOUT.width / 2, LAYOUT.height / 2).setDepth(-10);
    const { board, nook } = LAYOUT;
    createPathsTexture(this, board, BOARD.rows, BOARD.cols);
    this.add
      .image(board.x + (BOARD.cols * board.cellWidth) / 2, board.y + (BOARD.rows * board.cellHeight) / 2, 'paths')
      .setScale(0.5);
    this.add.image(nook.x, nook.y + 92, 'glow').setTint(0xffe9a0).setAlpha(0.6).setDisplaySize(320, 230);
    this.nook = addArt(this, 'nook', nook.x - 6, nook.y - 20).setDepth(2);
    this.floppy = addArt(this, 'floppy', nook.x + 72, nook.y + 100).setDepth(3);
    this.home = { x: nook.x - 6, y: nook.y + 72 };
  }

  drawSpaces() {
    this.spaces = [];
    for (let row = 0; row < BOARD.rows; row++) {
      for (let col = 0; col < BOARD.cols; col++) {
        const { x, y } = cellCenter(row, col);
        const glow = this.add.ellipse(x, y + 30, 122, 58, 0xf6ffd0, 0.5).setStrokeStyle(4, 0xffffff, 0.95);
        this.spaces.push({ row, col, glow: glow.setDepth(1).setVisible(false) });
      }
    }
    this.reachHint = this.add.rectangle(0, 0, 10, 10, 0xfff6c0, 0.3).setOrigin(0, 0.5).setDepth(1).setVisible(false);
  }

  drawPortal() {
    const { x, y } = LAYOUT.portal;
    this.add.image(x, y, 'glow').setTint(0xc9f4ff).setDisplaySize(330, 700).setAlpha(0.75).setDepth(3);
    // The outer container squashes the turning swirl into a tall doorway.
    this.swirl = this.add.image(0, 0, 'swirl').setScale(0.5);
    this.innerSwirl = this.add.image(0, 0, 'swirl').setScale(0.3).setAlpha(0.75);
    this.portal = this.add.container(x, y, [this.swirl, this.innerSwirl]).setScale(0.8, 2.75).setDepth(4);
    this.add.particles(x, y, 'spark', {
      tint: [0xfff3b0, 0xc8f3ea, 0xffffff],
      scale: { start: 0.22, end: 0 },
      alpha: { start: 0.9, end: 0 },
      speed: { min: 6, max: 26 },
      lifespan: 1800,
      frequency: 170,
      emitZone: { type: 'edge', source: new Phaser.Geom.Ellipse(0, 0, 160, 520), quantity: 40 },
    }).setDepth(5);
  }

  drawTopBar() {
    createPaperTexture(this, 'paper-count', 300, 62);
    this.label(LAYOUT.width / 2, 50, 'Floppy Defense', 40, PALETTE.paper).setStroke(PALETTE.forestDeep, 9).setDepth(50);
    this.add.image(166, 50, 'paper-count').setScale(0.5).setDepth(49);
    this.countLabel = this.label(166, 50, 'Welcomed home: 0', 25).setDepth(50);
    this.toast = this.label(LAYOUT.width - 20, 50, '', 21, PALETTE.paper).setOrigin(1, 0.5).setDepth(50);
    this.toast.setStroke(PALETTE.forestDeep, 7);
  }

  say(message) {
    this.toast.setText(message).setAlpha(1);
    this.tweens.killTweensOf(this.toast);
    this.tweens.add({ targets: this.toast, alpha: 0, delay: 6000, duration: 800 });
  }

  drawTray() {
    const { x, y, slot, height } = LAYOUT.tray;
    const width = this.defense.tray.length * slot + 60;
    createPaperTexture(this, 'paper-tray', width, height);
    this.add.image(x, y, 'paper-tray').setScale(0.5).setDepth(6);
    this.hint = this.label(x, y - height / 2 - 6, 'Drag a Familiar onto a path', 24, PALETTE.paper);
    this.hint.setStroke(PALETTE.forestDeep, 8).setDepth(7);
    this.emptyTray = this.label(x, y, 'Everyone is out on the paths', 24).setDepth(7).setVisible(false);
    for (const familiar of this.defense.tray) {
      this.familiarViews.set(familiar.id, new FamiliarView(this, familiar, x, y));
    }
  }

  trayX(index) {
    return LAYOUT.tray.x + (index - (this.defense.tray.length - 1) / 2) * LAYOUT.tray.slot;
  }

  arrangeTray() {
    this.defense.tray.forEach((familiar, i) => {
      if (this.held?.view.familiar === familiar) return;
      this.familiarViews.get(familiar.id).glideTo(this.trayX(i), LAYOUT.tray.y, 0.92);
    });
    this.emptyTray.setVisible(this.defense.tray.length === 0);
  }

  familiarUnder(x, y) {
    const { slot, height, y: trayY } = LAYOUT.tray;
    if (Math.abs(y - trayY) <= height / 2) {
      return this.defense.tray.find((_, i) => Math.abs(x - this.trayX(i)) <= slot / 2);
    }
    const cell = cellAt(x, y);
    return cell && this.defense.familiarAt(cell.row, cell.col);
  }

  pickUp(pointer) {
    if (this.held) return;
    const familiar = this.familiarUnder(pointer.worldX, pointer.worldY);
    if (!familiar) return;
    const view = this.familiarViews.get(familiar.id);
    this.tweens.killTweensOf(view.root);
    view.root.setDepth(60).setScale(1.12);
    this.held = { view, pointerId: pointer.id };
    for (const { row, col, glow } of this.spaces) glow.setVisible(this.defense.canPlace(row, col));
    this.carry(pointer);
  }

  carry(pointer) {
    if (this.held?.pointerId !== pointer.id) return;
    const { view } = this.held;
    view.root.setPosition(pointer.worldX, pointer.worldY - LAYOUT.dragLift);
    const cell = cellAt(pointer.worldX, pointer.worldY);
    const open = cell && this.defense.canPlace(cell.row, cell.col);
    for (const { row, col, glow } of this.spaces) {
      const chosen = open && row === cell.row && col === cell.col;
      glow.setFillStyle(chosen ? 0xfff1a0 : 0xf6ffd0, chosen ? 0.95 : 0.5).setScale(chosen ? 1.12 : 1);
    }
    this.showReach(open ? cell : null, view.familiar.kind);
  }

  showReach(cell, kind) {
    this.reachHint.setVisible(Boolean(cell));
    if (!cell) return;
    const { reach } = FAMILIARS[kind];
    const from = reach === 'path' ? 0 : cell.col;
    const to = reach === 'path' ? BOARD.cols : Math.min(BOARD.cols, cell.col + 1 + reach);
    this.reachHint.setPosition(pathX(from), cellCenter(cell.row, 0).y);
    this.reachHint.setSize(pathX(to) - pathX(from), LAYOUT.board.cellHeight * 0.76);
  }

  letGo(pointer) {
    if (this.held?.pointerId !== pointer.id) return;
    const cell = pointer.wasCanceled ? null : cellAt(pointer.worldX, pointer.worldY);
    const { familiar } = this.held.view;
    const placed = cell && this.defense.place(familiar.id, cell.row, cell.col);
    this.putBack();
    if (placed) {
      const { x, y } = cellCenter(cell.row, cell.col);
      this.burst(x, y + 20, [0xffffff, 0xd3f0a0], 9);
      this.hint.setVisible(false);
    }
  }

  /** Ends a drag: the Familiar settles wherever the rules say it is now. */
  putBack() {
    if (!this.held) return;
    const { view } = this.held;
    this.held = null;
    for (const { glow } of this.spaces) glow.setVisible(false);
    this.reachHint.setVisible(false);
    const { row, col } = view.familiar;
    if (row !== undefined) {
      const { x, y } = cellCenter(row, col);
      view.root.setDepth(10 + row);
      view.glideTo(x, y, 1);
    } else {
      view.root.setDepth(10);
    }
    this.arrangeTray();
  }

  burst(x, y, tint, count) {
    const sparks = this.add.particles(x, y, 'spark', {
      tint,
      speed: { min: 60, max: 210 },
      scale: { start: 0.42, end: 0 },
      rotate: { min: 0, max: 180 },
      lifespan: { min: 380, max: 800 },
      emitting: false,
    });
    sparks.setDepth(40).explode(count);
    this.time.delayedCall(900, () => sparks.destroy());
  }

  sparkle({ familiar, target }) {
    const from = this.familiarViews.get(familiar.id);
    const to = this.corruptedViews.get(target.id);
    from.cast();
    const colors = SPARKLES[familiar.kind];
    const spark = this.add.image(from.root.x, from.root.y - 8, 'spark').setDepth(30);
    spark.setTint(Phaser.Utils.Array.GetRandom(colors)).setScale(familiar.kind === 'unicorn' ? 1.1 : 0.62);
    const start = { x: spark.x, y: spark.y };
    this.tweens.addCounter({
      from: 0,
      to: 1,
      duration: PACING.sparkleFlight * 1000,
      onUpdate: (tween) => {
        const t = tween.getValue();
        spark.setPosition(
          Phaser.Math.Linear(start.x, to.root.x, t),
          Phaser.Math.Linear(start.y, to.root.y, t) - Math.sin(t * Math.PI) * 26,
        );
        spark.rotation = t * 3;
      },
      onComplete: () => {
        this.burst(spark.x, spark.y, colors, familiar.kind === 'unicorn' ? 14 : 5);
        spark.destroy();
      },
    });
  }

  show(event) {
    const { type, target } = event;
    if (type === 'arrived') {
      this.corruptedViews.set(target.id, new CorruptedView(this, target));
      this.tweens.add({ targets: this.portal, scaleX: 0.9, duration: 160, yoyo: true });
      return;
    }
    if (type === 'cast') {
      this.sparkle(event);
      return;
    }
    const view = this.corruptedViews.get(target.id);
    if (type === 'hit') view.hit();
    if (type === 'returned') view.fadeAway();
    if (type === 'cleansed') view.cleanse(this.home, () => this.welcomeHome());
    if (type !== 'hit') this.corruptedViews.delete(target.id);
  }

  welcomeHome() {
    this.homeCount = (this.homeCount ?? 0) + 1;
    this.countLabel.setText(`Welcomed home: ${this.homeCount}`);
    this.burst(this.home.x, this.home.y, [0xffe27a, 0xffffff], 10);
    if (!this.tweens.isTweening(this.floppy)) {
      this.tweens.add({ targets: this.floppy, y: this.floppy.y - 16, duration: 150, yoyo: true, ease: 'Sine.out' });
    }
  }

  update(time, delta) {
    const step = Math.min(delta / 1000, PACING.maxStep);
    for (const event of this.defense.step(step)) this.show(event);
    for (const { target, root } of this.corruptedViews.values()) {
      // Neighbours float at slightly different heights so a crowd stays readable.
      const y = cellCenter(target.row, 0).y - 6 + ((target.id % 3) - 1) * 13;
      this.corruptedViews.get(target.id).update(time, pathX(target.x), y);
      root.setDepth(20 + target.row);
    }
    for (const view of this.familiarViews.values()) view.bob(time);
    this.swirl.rotation -= step * 0.5;
    this.innerSwirl.rotation -= step * 0.9;
  }
}
