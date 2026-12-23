import { defineConfig } from 'vite';
import { offlinePlugin } from './build/offline-plugin.js';

export default defineConfig({
  // Relative, so the game works at /floppy-defense/ on GitHub Pages and anywhere else.
  base: './',
  // Phaser alone is over the default warning size.
  build: { chunkSizeWarningLimit: 2000 },
  plugins: [offlinePlugin()],
});
