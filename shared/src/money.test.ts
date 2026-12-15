import { describe, expect, it } from 'vitest';
import { formatKes, kesSchema } from './money.js';

describe('money', () => {
  it('formats like the design', () => {
    expect(formatKes(1500)).toBe('KES 1,500');
    expect(formatKes(10000)).toBe('KES 10,000');
    expect(formatKes(0)).toBe('KES 0');
  });

  it('accepts whole KES only', () => {
    expect(kesSchema.safeParse(2500).success).toBe(true);
    expect(kesSchema.safeParse(25.5).success).toBe(false);
    expect(kesSchema.safeParse(-1).success).toBe(false);
  });
});
