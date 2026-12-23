import { BOARD, CORRUPTED, FAMILIARS, PACING, PREVIEW } from '../config.js';

const EPSILON = 1e-9;

/**
 * The rules of the paths, with no drawing in it. A corrupted Familiar's `x` counts
 * spaces from the left edge: it arrives at BOARD.cols (the portal) and drifts to 0.
 * `step` returns what happened, so the scene can show it.
 */
export class Defense {
  constructor({ tray = PREVIEW.tray, arrivals = PREVIEW.arrivals, random = Math.random } = {}) {
    this.nextId = 1;
    this.random = random;
    this.arrivals = arrivals;
    this.arrivalCount = 0;
    this.untilArrival = PACING.spawnEvery;
    this.tray = tray.map((kind) => ({ id: this.nextId++, kind, cooldown: 0 }));
    this.familiars = [];
    this.corrupted = [];
    this.sparkles = [];
    this.welcomed = 0;
  }

  familiarAt(row, col) {
    return this.familiars.find((f) => f.row === row && f.col === col);
  }

  canPlace(row, col) {
    return row >= 0 && row < BOARD.rows && col >= 0 && col < BOARD.cols && !this.familiarAt(row, col);
  }

  /** Puts a Familiar from the tray, or one already on a path, on an empty space. */
  place(id, row, col) {
    if (!this.canPlace(row, col)) return false;
    const trayIndex = this.tray.findIndex((f) => f.id === id);
    if (trayIndex >= 0) this.familiars.push(...this.tray.splice(trayIndex, 1));
    const familiar = this.familiars.find((f) => f.id === id);
    if (!familiar) return false;
    familiar.row = row;
    familiar.col = col;
    return true;
  }

  arrive(kind, row) {
    const { blight } = CORRUPTED[kind];
    const target = { id: this.nextId++, kind, row, x: BOARD.cols, blight, maxBlight: blight, slow: null };
    this.corrupted.push(target);
    return target;
  }

  step(dt) {
    const events = [];
    this.sendArrivals(dt, events);
    this.drift(dt, events);
    this.cast(dt, events);
    this.landSparkles(dt, events);
    return events;
  }

  sendArrivals(dt, events) {
    if (this.arrivals.length === 0) return;
    this.untilArrival -= dt;
    if (this.untilArrival > EPSILON) return;
    this.untilArrival += PACING.spawnEvery;
    const kind = this.arrivals[this.arrivalCount++ % this.arrivals.length];
    const row = Math.floor(this.random() * BOARD.rows);
    events.push({ type: 'arrived', target: this.arrive(kind, row) });
  }

  drift(dt, events) {
    for (const target of this.corrupted) {
      const slowdown = target.slow ? 1 - target.slow.amount : 1;
      target.x -= (dt / CORRUPTED[target.kind].secondsPerSpace) * slowdown;
      if (target.slow && (target.slow.left -= dt) <= EPSILON) target.slow = null;
      if (target.x <= 0) events.push({ type: 'returned', target });
    }
    this.corrupted = this.corrupted.filter((t) => t.x > 0);
  }

  inReach(familiar) {
    const { reach } = FAMILIARS[familiar.kind];
    const ahead = familiar.col + 1 + reach;
    return this.corrupted
      .filter((t) => t.row === familiar.row)
      .filter((t) => reach === 'path' || (t.x >= familiar.col && t.x <= ahead))
      .sort((a, b) => Math.abs(a.x - familiar.col - 0.5) - Math.abs(b.x - familiar.col - 0.5));
  }

  cast(dt, events) {
    for (const familiar of this.familiars) {
      familiar.cooldown = Math.max(0, familiar.cooldown - dt);
      if (familiar.cooldown > EPSILON) continue;
      const nearest = this.inReach(familiar);
      if (nearest.length === 0) continue;
      const { every, targets, power, slow } = FAMILIARS[familiar.kind];
      familiar.cooldown = every;
      for (let i = 0; i < targets; i++) {
        const target = nearest[i % nearest.length];
        this.sparkles.push({ target, power, slow, left: PACING.sparkleFlight });
        events.push({ type: 'cast', familiar, target });
      }
    }
  }

  landSparkles(dt, events) {
    for (const sparkle of this.sparkles) {
      sparkle.left -= dt;
      const { target, power, slow } = sparkle;
      if (sparkle.left > EPSILON || !this.corrupted.includes(target)) continue;
      target.blight = Math.max(0, target.blight - power);
      if (slow) target.slow = { amount: slow.amount, left: slow.seconds };
      events.push({ type: 'hit', target, power });
      if (target.blight === 0) {
        this.corrupted = this.corrupted.filter((t) => t !== target);
        this.welcomed++;
        events.push({ type: 'cleansed', target });
      }
    }
    this.sparkles = this.sparkles.filter((s) => s.left > EPSILON);
  }
}
