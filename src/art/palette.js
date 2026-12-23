export const PALETTE = {
  paper: '#f7efdf',
  paperEdge: '#e9dcc0',
  pencil: '#3f2f2a',
  forestDeep: '#2f4238',
  glow: '#a8f57e',
  violetBright: '#c89bff',
  rarity: { common: '#8fc77b', rare: '#79b4e8', epic: '#b08be0', legendary: '#f0bd45' },
};

export const toNumber = (hex) => parseInt(hex.slice(1), 16);
