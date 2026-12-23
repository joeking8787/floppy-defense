import Phaser from 'phaser';
import '@fontsource/mali/latin-700.css';
import './style.css';
import { LAYOUT } from './config.js';
import { GameScene } from './scenes/GameScene.js';
import { keepOffline } from './offline.js';

const screenSize = () => {
  const ratio = Math.min(window.devicePixelRatio || 1, LAYOUT.maxPixelRatio);
  return { width: Math.round(window.innerWidth * ratio), height: Math.round(window.innerHeight * ratio), zoom: 1 / ratio };
};

// Safari still zooms on a pinch even when the page asks it not to.
for (const gesture of ['gesturestart', 'dblclick', 'contextmenu']) {
  document.addEventListener(gesture, (event) => event.preventDefault());
}
document.addEventListener('touchmove', (event) => event.preventDefault(), { passive: false });

async function start() {
  // Text is drawn once, so the font has to be ready first.
  await document.fonts.load('700 24px Mali').catch(() => {});
  const game = new Phaser.Game({
    type: Phaser.AUTO,
    parent: 'game',
    backgroundColor: '#5f7a58',
    scale: { mode: Phaser.Scale.NONE, ...screenSize() },
    input: { activePointers: 2 },
    audio: { noAudio: true },
    banner: false,
    scene: GameScene,
  });
  const resize = () => {
    const { width, height, zoom } = screenSize();
    game.scale.setZoom(zoom);
    game.scale.resize(width, height);
  };
  window.addEventListener('resize', resize);
  window.addEventListener('orientationchange', () => setTimeout(resize, 300));
  if (new URLSearchParams(location.search).has('test')) window.floppyDefense = game;

  // The scene shows this once it is on screen, whichever is ready first.
  keepOffline(() => game.registry.set('offlineReady', true));
}

start();
