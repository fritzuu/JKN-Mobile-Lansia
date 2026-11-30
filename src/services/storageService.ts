import { z } from 'zod';
import {
  ElderPrefsSchema,
  QueueTicketSchema,
  type ElderPrefs,
  type QueueTicket,
} from '../schemas/jknSchemas.ts';

const PREFS_KEY = 'jkn-lansia-prefs-v1';
const TICKET_KEY = 'jkn-lansia-ticket-v2';

export const DEFAULT_ELDER_PREFS: ElderPrefs = {
  textScale: 'besar',
  autoVoice: false,
  isAuthenticated: true,
  lastAuthMode: 'pin',
};

function readValidatedJson<T>(key: string, schema: z.ZodType<T>): T | null {
  try {
    const raw = window.localStorage.getItem(key);
    if (!raw) return null;
    const parsed: unknown = JSON.parse(raw);
    const result = schema.safeParse(parsed);
    return result.success ? result.data : null;
  } catch {
    return null;
  }
}

export function loadElderPrefs(): ElderPrefs {
  return readValidatedJson(PREFS_KEY, ElderPrefsSchema) ?? DEFAULT_ELDER_PREFS;
}

export function saveElderPrefs(prefs: ElderPrefs): void {
  try {
    const valid = ElderPrefsSchema.parse(prefs);
    window.localStorage.setItem(PREFS_KEY, JSON.stringify(valid));
  } catch {
    // Storage quota or unavailable storage should not crash elderly UI.
  }
}

export function loadActiveTicket(): QueueTicket | null {
  return readValidatedJson(TICKET_KEY, QueueTicketSchema);
}

export function saveActiveTicket(ticket: QueueTicket | null): void {
  try {
    if (ticket === null) {
      window.localStorage.removeItem(TICKET_KEY);
      return;
    }
    const valid = QueueTicketSchema.parse(ticket);
    window.localStorage.setItem(TICKET_KEY, JSON.stringify(valid));
  } catch {
    // Storage quota or unavailable storage should not crash elderly UI.
  }
}
