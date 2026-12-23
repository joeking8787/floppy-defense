// Every tunable number in the game lives here.
// Distances are in path spaces, times are in seconds unless the name says otherwise.

export const BOARD = {
  rows: 3,
  cols: 5,
};

export const FAMILIARS = {
  twinkle: {
    name: 'Twinkle',
    rarity: 'common',
    cost: 50,
    power: 10,
    every: 1,
    targets: 1,
    reach: 3,
    stock: 5,
  },
  mariposa: {
    name: 'Mariposa',
    rarity: 'rare',
    cost: 300,
    power: 8,
    // 2 hits a second, shared between the 2 nearest. One alone takes both.
    every: 1,
    targets: 2,
    reach: 2,
    stock: 3,
  },
  grizzla: {
    name: 'Grizzla',
    rarity: 'epic',
    cost: 1500,
    power: 25,
    every: 1.5,
    targets: 1,
    reach: 2,
    slow: { amount: 0.4, seconds: 2 },
    stock: 2,
  },
  unicorn: {
    name: "Princess Joy's Unicorn",
    rarity: 'legendary',
    cost: 8000,
    power: 150,
    every: 2,
    targets: 1,
    reach: 'path',
    stock: 1,
    restockChance: 0.25,
  },
};

export const CORRUPTED = {
  glimmerbug: { name: 'Blighted Glimmerbug', blight: 40, secondsPerSpace: 4, fromWave: 1, earns: 1 },
  puffpaw: { name: 'Blighted Puffpaw', blight: 150, secondsPerSpace: 4, fromWave: 3, earns: 4 },
  shellsnail: { name: 'Blighted Shellsnail', blight: 500, secondsPerSpace: 6, fromWave: 6, earns: 12 },
};

export const PACING = {
  spawnEvery: 3,
  // Time for a sparkle to fly from a Familiar to its target.
  sparkleFlight: 0.28,
  // Longest slice of time the game moves in one frame, so a stutter can't skip things.
  maxStep: 0.1,
};

// Stand-ins until the Familiar House (milestone 3) and waves (milestone 4) exist:
// a free tray to place from, and a fixed order of arrivals.
export const PREVIEW = {
  tray: ['twinkle', 'twinkle', 'twinkle', 'mariposa', 'grizzla', 'unicorn'],
  arrivals: ['glimmerbug', 'glimmerbug', 'puffpaw', 'glimmerbug', 'glimmerbug', 'shellsnail'],
};

// Screen layout in design units. The whole design area always fits on screen.
export const LAYOUT = {
  width: 1180,
  height: 820,
  board: { x: 246, y: 112, cellWidth: 140, cellHeight: 162 },
  floppy: { x: 118, y: 540 },
  portal: { x: 1064, y: 355 },
  tray: { x: 590, y: 733, slot: 112, height: 132 },
  // How far outside a space a finger can let go and still count.
  dropMargin: 24,
  // How far above the finger a dragged Familiar floats, so it can be seen.
  dragLift: 46,
  maxPixelRatio: 2,
};
