// The space each picture fills on screen, in design units. Pictures are fitted
// inside it without stretching. The file of the same name is in src/art/files/.
export const SPRITES = {
  background: { width: 1270, height: 890, fill: true },
  floppy: { width: 180, height: 232 },
  portal: { width: 260, height: 332 },

  moss: { width: 137, height: 137 },
  'moss-flowers': { width: 137, height: 137 },
  'moss-glowing': { width: 137, height: 137 },

  twinkle: { width: 92, height: 92 },
  mariposa: { width: 98, height: 100 },
  grizzla: { width: 106, height: 106 },
  unicorn: { width: 114, height: 108 },

  // A corrupted picture is drawn at the same scale as the healthy one, plus room
  // for its smoke. `shiftY` lines the two drawings up, in the picture's own pixels.
  glimmerbug: { width: 90, height: 98 },
  puffpaw: { width: 106, height: 100 },
  shellsnail: { width: 118, height: 90 },
  'glimmerbug-corrupted': { like: 'glimmerbug', shiftY: -7 },
  'puffpaw-corrupted': { like: 'puffpaw' },
  'shellsnail-corrupted': { like: 'shellsnail' },

  'cleanse-ring': { width: 200, height: 200 },
  'twinkle-sparkle': { width: 46, height: 46 },
  'mariposa-sparkle': { width: 46, height: 46 },
  'grizzla-sparkle': { width: 46, height: 46 },
};
