import { z } from 'zod';

export const PHONE_HINT = 'Enter a Kenyan phone number, e.g. 0712 345 678';

// Accepts 0712..., 712..., 254712..., +254712... (and 01... numbers).
// Returns +254XXXXXXXXX, or null if it is not a Kenyan mobile number.
export const normalizeKenyanPhone = (input: string): string | null => {
  let digits = input.replace(/[\s\-().]/g, '');
  if (digits.startsWith('+254')) digits = digits.slice(4);
  else if (digits.startsWith('254')) digits = digits.slice(3);
  else if (digits.startsWith('0')) digits = digits.slice(1);
  return /^[17]\d{8}$/.test(digits) ? `+254${digits}` : null;
};

// +254712345678 to 0712 345 678
export const formatKenyanPhone = (e164: string): string => {
  const local = `0${e164.slice(4)}`;
  return `${local.slice(0, 4)} ${local.slice(4, 7)} ${local.slice(7)}`;
};

// +254712345678 to 254712345678, the form wa.me links need
export const whatsappNumber = (e164: string): string => e164.replace(/^\+/, '');

export const kenyanPhoneSchema = z
  .string()
  .trim()
  .transform((value, ctx) => {
    const phone = normalizeKenyanPhone(value);
    if (!phone) {
      ctx.addIssue({ code: 'custom', message: PHONE_HINT });
      return z.NEVER;
    }
    return phone;
  });
