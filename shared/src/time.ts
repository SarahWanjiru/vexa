import { z } from 'zod';

// Times are stored in UTC and shown in Nairobi time (R-03).
// Nairobi is UTC+3 all year, with no daylight saving.
export const NAIROBI_TIME_ZONE = 'Africa/Nairobi';
const OFFSET_MS = 3 * 60 * 60 * 1000;

export const daySchema = z.string().regex(/^\d{4}-\d{2}-\d{2}$/, 'Use YYYY-MM-DD');
export const timeOfDaySchema = z.string().regex(/^([01]\d|2[0-3]):[0-5]\d$/, 'Use HH:mm');

export interface NairobiDateTime {
  day: string;
  time: string;
  weekday: number;
}

export const nairobiToUtc = (day: string, time: string): Date => {
  daySchema.parse(day);
  timeOfDaySchema.parse(time);
  const [y, m, d] = day.split('-').map(Number) as [number, number, number];
  const [h, min] = time.split(':').map(Number) as [number, number];
  const date = new Date(Date.UTC(y, m - 1, d, h, min) - OFFSET_MS);
  if (Number.isNaN(date.getTime()) || utcToNairobi(date).day !== day) {
    throw new RangeError(`Not a real date: ${day}`);
  }
  return date;
};

export const utcToNairobi = (date: Date): NairobiDateTime => {
  const local = new Date(date.getTime() + OFFSET_MS);
  const pad = (n: number) => String(n).padStart(2, '0');
  return {
    day: `${local.getUTCFullYear()}-${pad(local.getUTCMonth() + 1)}-${pad(local.getUTCDate())}`,
    time: `${pad(local.getUTCHours())}:${pad(local.getUTCMinutes())}`,
    weekday: local.getUTCDay(),
  };
};
