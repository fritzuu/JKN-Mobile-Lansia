import { z } from 'zod';
import { createDefaultAccountState } from '../data/mockPatientData.ts';
import {
  AccountStateSchema,
  ElderPrefsSchema,
  QueueTicketSchema,
  normalizeEmergencyContacts,
  type AccountState,
  type ElderPrefs,
  type QueueTicket,
} from '../schemas/jknSchemas.ts';

const PREFS_KEY = 'jkn-lansia-prefs-v2';
const TICKET_KEY = 'jkn-lansia-ticket-v2';
const ACCOUNT_KEY = 'jkn-lansia-account-v1';

export const DEFAULT_ELDER_PREFS: ElderPrefs = {
  textScale: 'besar',
  activePreset: 'standar',
  warmAntiGlare: false,
  highContrastBorders: false,
  largeTouchSpacing: false,
  reduceMotion: false,
  autoVoice: false,
  tactileFeedback: true,
  hapticStrength: 'lembut',
  isAuthenticated: false,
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
  return (
    readValidatedJson(PREFS_KEY, ElderPrefsSchema) ??
    readValidatedJson('jkn-lansia-prefs-v1', ElderPrefsSchema) ??
    DEFAULT_ELDER_PREFS
  );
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

export function loadAccountState(): AccountState {
  const loaded = readValidatedJson(ACCOUNT_KEY, AccountStateSchema);
  if (!loaded) return createDefaultAccountState();
  return {
    ...loaded,
    emergencyContacts: normalizeEmergencyContacts(loaded.emergencyContacts),
  };
}

export function saveAccountState(account: AccountState): void {
  try {
    const valid = AccountStateSchema.parse(account);
    window.localStorage.setItem(ACCOUNT_KEY, JSON.stringify(valid));
  } catch {
    // Storage quota or unavailable storage should not crash elderly UI.
  }
}
