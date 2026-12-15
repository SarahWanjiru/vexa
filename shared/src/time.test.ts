import { describe, expect, it } from 'vitest';
import { nairobiToUtc, utcToNairobi } from './time.js';

describe('Nairobi time', () => {
  it('converts a Nairobi slot to UTC', () => {
    expect(nairobiToUtc('2026-12-15', '09:00').toISOString()).toBe('2026-12-15T06:00:00.000Z');
  });

  it('handles slots that are the previous day in UTC', () => {
    expect(nairobiToUtc('2026-12-15', '01:30').toISOString()).toBe('2026-12-14T22:30:00.000Z');
  });

  it('converts UTC back to Nairobi day, time and weekday', () => {
    expect(utcToNairobi(new Date('2026-12-14T22:30:00Z'))).toEqual({
      day: '2026-12-15',
      time: '01:30',
      weekday: 2,
    });
  });

  it('round trips', () => {
    const utc = nairobiToUtc('2027-01-01', '17:45');
    expect(utcToNairobi(utc)).toMatchObject({ day: '2027-01-01', time: '17:45' });
  });

  it('rejects bad input', () => {
    expect(() => nairobiToUtc('15-12-2026', '09:00')).toThrow();
    expect(() => nairobiToUtc('2026-12-15', '9am')).toThrow();
    expect(() => nairobiToUtc('2026-02-30', '09:00')).toThrow(RangeError);
  });
});
