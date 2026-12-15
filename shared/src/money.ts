import { z } from 'zod';

// Money is whole KES (D-23).
export const kesSchema = z.number().int().nonnegative();

export const formatKes = (amount: number): string => `KES ${amount.toLocaleString('en-KE')}`;
