import { useCallback, useEffect, useRef, useState } from 'react';
import {
  SyncClinicalStateSchema,
  createEmptySyncState,
  reduceClinicalSyncState,
  type SyncAction,
  type SyncClinicalState,
} from '../services/clinicalSyncReducer.ts';

export type WebSyncStatus = 'local' | 'connecting' | 'connected';

export interface SyncServerInfo {
  lanIp: string | null;
  connectedClients: number;
}

interface UseClinicalSyncOptions {
  initialState?: SyncClinicalState;
  onRemoteState: (state: SyncClinicalState) => void;
}

function isRealBrowserRuntime(): boolean {
  if (typeof window === 'undefined' || typeof EventSource === 'undefined') {
    return false;
  }
  return !(
    typeof navigator !== 'undefined' && navigator.userAgent.toLowerCase().includes('jsdom')
  );
}

/**
 * Syncs queue tickets, referrals, and follow-up schedules in real time across
 * the local Vite SSE relay (`/api/sync/events`) and same-origin browser tabs.
 */
export function useClinicalSync({
  initialState,
  onRemoteState,
}: UseClinicalSyncOptions) {
  const [syncState, setSyncState] = useState<SyncClinicalState>(
    () => initialState ?? createEmptySyncState([]),
  );
  const [status, setStatus] = useState<WebSyncStatus>(() =>
    isRealBrowserRuntime() ? 'connecting' : 'local',
  );
  const [serverInfo, setServerInfo] = useState<SyncServerInfo>({
    lanIp: null,
    connectedClients: 0,
  });

  const onRemoteStateRef = useRef(onRemoteState);
  const channelRef = useRef<BroadcastChannel | null>(null);
  const syncStateRef = useRef<SyncClinicalState>(syncState);
  const lastVersionRef = useRef<number>(syncState.version);

  useEffect(() => {
    onRemoteStateRef.current = onRemoteState;
  }, [onRemoteState]);

  useEffect(() => {
    syncStateRef.current = syncState;
  }, [syncState]);

  const applyServerSnapshot = useCallback((raw: unknown) => {
    const parsed = SyncClinicalStateSchema.safeParse(raw);
    if (!parsed.success) return;
    if (parsed.data.version === lastVersionRef.current && parsed.data.version > 0) {
      return;
    }
    lastVersionRef.current = parsed.data.version;
    syncStateRef.current = parsed.data;
    setSyncState(parsed.data);
    onRemoteStateRef.current(parsed.data);
  }, []);

  useEffect(() => {
    if (typeof window === 'undefined') return undefined;

    if (typeof BroadcastChannel !== 'undefined') {
      const ch = new BroadcastChannel('jkn-faskes-sync');
      channelRef.current = ch;
      ch.onmessage = (event: MessageEvent<unknown>) => {
        applyServerSnapshot(event.data);
      };
    }

    if (!isRealBrowserRuntime()) {
      return () => {
        channelRef.current?.close();
      };
    }

    const es = new EventSource('/api/sync/events');

    const handleSyncEvent = (evt: Event) => {
      const msg = evt as MessageEvent<string>;
      try {
        const decoded: unknown = JSON.parse(msg.data);
        applyServerSnapshot(decoded);
        setStatus('connected');
      } catch {
        // Ignore malformed frame.
      }
    };

    const handleClientsEvent = (evt: Event) => {
      const msg = evt as MessageEvent<string>;
      try {
        const decoded = JSON.parse(msg.data) as { connectedClients?: unknown };
        if (typeof decoded.connectedClients === 'number') {
          const count = decoded.connectedClients;
          setServerInfo((prev) => ({ ...prev, connectedClients: count }));
        }
      } catch {
        // Ignore malformed frame.
      }
    };

    es.addEventListener('sync', handleSyncEvent);
    es.addEventListener('clients', handleClientsEvent);
    es.onopen = () => {
      setStatus('connected');
      void fetch('/api/sync/info')
        .then((res) => (res.ok ? res.json() : null))
        .then((data: { lanIp?: string | null; connectedClients?: number } | null) => {
          if (data) {
            setServerInfo({
              lanIp: data.lanIp ?? null,
              connectedClients: data.connectedClients ?? 1,
            });
          }
        })
        .catch(() => undefined);
    };
    es.onerror = () => {
      setStatus('connecting');
    };

    return () => {
      es.removeEventListener('sync', handleSyncEvent);
      es.removeEventListener('clients', handleClientsEvent);
      es.close();
      channelRef.current?.close();
    };
  }, [applyServerSnapshot]);

  const dispatchAction = useCallback(
    (action: SyncAction): SyncClinicalState => {
      const next = reduceClinicalSyncState(syncStateRef.current, action);
      lastVersionRef.current = next.version;
      syncStateRef.current = next;
      setSyncState(next);
      channelRef.current?.postMessage(next);

      if (isRealBrowserRuntime() && typeof fetch !== 'undefined') {
        void fetch('/api/sync/action', {
          method: 'POST',
          headers: { 'Content-Type': 'application/json' },
          body: JSON.stringify(action),
        })
          .then((res) => (res.ok ? res.json() : null))
          .then((payload: { ok?: boolean; state?: unknown } | null) => {
            if (payload?.ok && payload.state) {
              applyServerSnapshot(payload.state);
            }
          })
          .catch(() => undefined);
      }

      return next;
    },
    [applyServerSnapshot],
  );

  return {
    syncState,
    status,
    serverInfo,
    dispatchAction,
  };
}
