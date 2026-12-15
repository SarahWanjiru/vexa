import { describe, expect, it } from 'vitest';
import { ERROR_CODES, ERROR_STATUS, DEFAULT_ERROR_MESSAGES, isApiErrorBody } from './errors.js';

describe('errors', () => {
  it('has a status and a message for every code', () => {
    for (const code of ERROR_CODES) {
      expect(ERROR_STATUS[code]).toBeGreaterThanOrEqual(400);
      expect(DEFAULT_ERROR_MESSAGES[code]).toBeTruthy();
    }
    expect(DEFAULT_ERROR_MESSAGES.NETWORK_ERROR).toBeTruthy();
  });

  it('recognises the error format', () => {
    expect(isApiErrorBody({ error: { code: 'NOT_FOUND', message: 'Gone' } })).toBe(true);
    expect(
      isApiErrorBody({
        error: { code: 'VALIDATION_ERROR', message: 'Check', fields: { phone: 'Bad' } },
      }),
    ).toBe(true);
  });

  it('rejects anything else', () => {
    expect(isApiErrorBody({ error: { code: 'MADE_UP', message: 'x' } })).toBe(false);
    expect(isApiErrorBody({ message: 'x' })).toBe(false);
    expect(isApiErrorBody('<html>502</html>')).toBe(false);
    expect(isApiErrorBody(null)).toBe(false);
  });
});
