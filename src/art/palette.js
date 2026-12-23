export const PALETTE = {
  paper: '#fbf1da',
  paperEdge: '#ecdcb8',
  pencil: '#4d3b47',
  forest: '#3f5b4b',
  forestDeep: '#2c463e',
  moss: '#8bab63',
  mossLight: '#b5cb82',
  mossPale: '#d3dfa3',
  glow: '#a8f57e',
  violet: '#8d56dd',
  violetBright: '#c89bff',
  blush: '#f29ca3',
  gold: '#ffd05c',
  rarity: { common: '#8fc77b', rare: '#79b4e8', epic: '#b08be0', legendary: '#f0bd45' },
};

export const toNumber = (hex) => parseInt(hex.slice(1), 16);
