import { describe, expect, it } from 'vitest';
import {
  formatKenyanPhone,
  kenyanPhoneSchema,
  normalizeKenyanPhone,
  whatsappNumber,
} from './phone.js';

describe('normalizeKenyanPhone', () => {
  it.each([
    ['0712345678', '+254712345678'],
    ['0712 345 678', '+254712345678'],
    ['712345678', '+254712345678'],
    ['254712345678', '+254712345678'],
    ['+254 712-345-678', '+254712345678'],
    ['(0712) 345678', '+254712345678'],
    ['0110123456', '+254110123456'],
  ])('%s becomes %s', (input, expected) => {
    expect(normalizeKenyanPhone(input)).toBe(expected);
  });

  it.each(['', '12345', '0812345678', '07123456789', '+255712345678', 'phone'])(
    'rejects %s',
    (input) => {
      expect(normalizeKenyanPhone(input)).toBeNull();
    },
  );
});

describe('display helpers', () => {
  it('formats for people and for WhatsApp', () => {
    expect(formatKenyanPhone('+254712345678')).toBe('0712 345 678');
    expect(whatsappNumber('+254712345678')).toBe('254712345678');
  });
});

describe('kenyanPhoneSchema', () => {
  it('normalises valid input', () => {
    expect(kenyanPhoneSchema.parse(' 0712 345 678 ')).toBe('+254712345678');
  });

  it('gives the hint on invalid input', () => {
    const result = kenyanPhoneSchema.safeParse('123');
    expect(result.success).toBe(false);
    expect(result.error?.issues[0]?.message).toContain('Kenyan phone number');
  });
});
