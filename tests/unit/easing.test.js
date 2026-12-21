import { describe, it, expect } from 'vitest';
import { createRequire } from 'module';

const require = createRequire(import.meta.url);
const { cssEasing, smilSplines } = require('../../lib/easing.js');

describe('easing', () => {
  it('gives SMIL only keySplines a browser accepts: four numbers, each within [0,1]', () => {
    for (const [name, value] of Object.entries(smilSplines)) {
      const points = value.trim().split(/[\s,]+/).map(Number);
      expect(points, name).toHaveLength(4);
      for (const p of points) {
        expect(Number.isFinite(p), name).toBe(true);
        expect(p, name).toBeGreaterThanOrEqual(0);
        expect(p, name).toBeLessThanOrEqual(1);
      }
    }
  });

  it('names every SMIL curve the same as its CSS twin', () => {
    for (const name of Object.keys(smilSplines)) expect(cssEasing, name).toHaveProperty(name);
  });
});
