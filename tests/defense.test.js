import { describe, expect, test } from 'vitest';
import { Defense } from '../src/sim/defense.js';

const make = (options = {}) => new Defense({ tray: ['twinkle'], arrivals: [], ...options });
const run = (sim, seconds, step = 0.05) => {
  const events = [];
  for (let i = 0; i < Math.round(seconds / step); i++) events.push(...sim.step(step));
  return events;
};
const place = (sim, row, col) => sim.place(sim.tray[0].id, row, col);

describe('placing', () => {
  test('moves a Familiar from the tray to an empty space', () => {
    const sim = make();
    expect(place(sim, 1, 2)).toBe(true);
    expect(sim.tray).toHaveLength(0);
    expect(sim.familiarAt(1, 2).kind).toBe('twinkle');
  });
  test('refuses a taken space and keeps the Familiar in the tray', () => {
    const sim = make({ tray: ['twinkle', 'mariposa'] });
    place(sim, 0, 0);
    expect(place(sim, 0, 0)).toBe(false);
    expect(sim.tray.map((f) => f.kind)).toEqual(['mariposa']);
  });
  test('refuses a space off the paths', () => {
    const sim = make();
    expect(place(sim, 3, 0)).toBe(false);
    expect(place(sim, 0, 5)).toBe(false);
  });
  test('moves a placed Familiar and frees its old space', () => {
    const sim = make();
    place(sim, 0, 0);
    expect(sim.place(sim.familiarAt(0, 0).id, 2, 4)).toBe(true);
    expect(sim.familiarAt(0, 0)).toBeUndefined();
    expect(sim.familiarAt(2, 4).kind).toBe('twinkle');
  });
});

describe('drifting', () => {
  test('a Glimmerbug crosses one space in 4 seconds', () => {
    const sim = make();
    const bug = sim.arrive('glimmerbug', 0);
    run(sim, 4);
    expect(bug.x).toBeCloseTo(4);
  });
  test('one that reaches the left edge returns through the portal and nothing is lost', () => {
    const sim = make();
    sim.arrive('glimmerbug', 0);
    const events = run(sim, 20.1);
    expect(events.map((e) => e.type)).toEqual(['returned']);
    expect(sim.corrupted).toHaveLength(0);
  });
  test('arrivals come every 3 seconds in the given order', () => {
    const sim = make({ arrivals: ['glimmerbug', 'puffpaw'] });
    const events = run(sim, 9.1).filter((e) => e.type === 'arrived');
    expect(events.map((e) => e.target.kind)).toEqual(['glimmerbug', 'puffpaw', 'glimmerbug']);
  });
});

describe('cleansing', () => {
  test('Twinkle wears a Glimmerbug down and cleanses it', () => {
    const sim = make();
    place(sim, 0, 2);
    sim.arrive('glimmerbug', 0);
    const events = run(sim, 6);
    expect(events.filter((e) => e.type === 'hit').map((e) => e.power)).toEqual([10, 10, 10, 10]);
    expect(events.filter((e) => e.type === 'cleansed')).toHaveLength(1);
    expect(sim.corrupted).toHaveLength(0);
    expect(sim.welcomed).toBe(1);
  });
  test('Familiars leave other paths alone', () => {
    const sim = make();
    place(sim, 0, 2);
    const bug = sim.arrive('glimmerbug', 1);
    run(sim, 6);
    expect(bug.blight).toBe(40);
  });
  test('Twinkle reaches 3 spaces ahead and no further', () => {
    const sim = make();
    place(sim, 0, 0);
    const bug = sim.arrive('shellsnail', 0);
    bug.x = 4.5;
    expect(sim.step(0.05).some((e) => e.type === 'cast')).toBe(false);
    bug.x = 3.9;
    expect(sim.step(0.05).some((e) => e.type === 'cast')).toBe(true);
  });
  test('Twinkle does not reach behind itself, but the Unicorn covers the whole path', () => {
    for (const [kind, casts] of [['twinkle', false], ['unicorn', true]]) {
      const sim = make({ tray: [kind] });
      place(sim, 0, 3);
      sim.arrive('shellsnail', 0).x = 1.5;
      expect(sim.step(0.05).some((e) => e.type === 'cast')).toBe(casts);
    }
  });
  test('Mariposa shares her hits between the 2 nearest', () => {
    const sim = make({ tray: ['mariposa'] });
    place(sim, 0, 0);
    const bugs = [2.8, 1.5, 2].map((x) => Object.assign(sim.arrive('shellsnail', 0), { x }));
    run(sim, 0.5);
    expect(bugs.map((b) => b.blight)).toEqual([500, 492, 492]);
  });
  test('Mariposa gives both hits to one that is alone', () => {
    const sim = make({ tray: ['mariposa'] });
    place(sim, 0, 0);
    const bug = Object.assign(sim.arrive('shellsnail', 0), { x: 2 });
    run(sim, 0.5);
    expect(bug.blight).toBe(484);
  });
  test('Grizzla slows by 40% for 2 seconds', () => {
    const sim = make({ tray: ['grizzla'] });
    const snail = sim.arrive('shellsnail', 0);
    place(sim, 0, 3);
    run(sim, 0.4);
    const before = snail.x;
    run(sim, 1);
    expect(before - snail.x).toBeCloseTo(0.6 / 6);
    sim.familiars.length = 0;
    run(sim, 2.5);
    const later = snail.x;
    run(sim, 1);
    expect(later - snail.x).toBeCloseTo(1 / 6);
  });
  test('a sparkle whose target is already cleansed fades without a second cleanse', () => {
    const sim = make({ tray: ['unicorn', 'unicorn'] });
    place(sim, 0, 0);
    place(sim, 0, 1);
    sim.arrive('glimmerbug', 0);
    const events = run(sim, 1);
    expect(events.filter((e) => e.type === 'cleansed')).toHaveLength(1);
    expect(sim.welcomed).toBe(1);
  });
});
