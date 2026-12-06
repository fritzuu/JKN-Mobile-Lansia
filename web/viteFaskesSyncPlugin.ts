import { execFile } from 'node:child_process';
import fs from 'node:fs';
import type { IncomingMessage, ServerResponse } from 'node:http';
import os from 'node:os';
import path from 'node:path';
import type { Connect, Plugin } from 'vite';
import { DEFAULT_VISIT_HISTORY } from './src/data/mockPatientData.ts';
import {
  SyncActionSchema,
  createEmptySyncState,
  reduceClinicalSyncState,
  type SyncClinicalState,
} from './src/services/clinicalSyncReducer.ts';

function getLocalLanIp(): string | null {
  const interfaces = os.networkInterfaces();
  for (const entries of Object.values(interfaces)) {
    if (!entries) continue;
    for (const info of entries) {
      if (info.family === 'IPv4' && !info.internal) {
        return info.address;
      }
    }
  }
  return null;
}

function readJsonBody(req: IncomingMessage): Promise<unknown> {
  return new Promise((resolve, reject) => {
    const chunks: Uint8Array[] = [];
    const decoder = new TextDecoder('utf-8');
    req.on('data', (chunk: Uint8Array) => {
      chunks.push(chunk);
    });
    req.on('end', () => {
      try {
        const text = chunks.map((c) => decoder.decode(c, { stream: true })).join('') + decoder.decode();
        resolve(text ? JSON.parse(text) : {});
      } catch (err) {
        reject(err instanceof Error ? err : new Error('Invalid JSON body'));
      }
    });
    req.on('error', reject);
  });
}

function attachCloseListener(
  req: IncomingMessage,
  res: ServerResponse,
  onClose: () => void,
): void {
  let closed = false;
  const cleanup = () => {
    if (closed) return;
    closed = true;
    onClose();
  };
  req.on('close', cleanup);
  res.on('close', cleanup);
}

function writeCorsHeaders(res: ServerResponse): void {
  res.setHeader('Access-Control-Allow-Origin', '*');
  res.setHeader('Access-Control-Allow-Methods', 'GET, POST, OPTIONS');
  res.setHeader('Access-Control-Allow-Headers', 'Content-Type');
}

function resolveAdbBinary(): string {
  const candidates = [
    process.env.ANDROID_HOME ? path.join(process.env.ANDROID_HOME, 'platform-tools', 'adb') : '',
    process.env.ANDROID_SDK_ROOT
      ? path.join(process.env.ANDROID_SDK_ROOT, 'platform-tools', 'adb')
      : '',
    path.join(os.homedir(), 'Library', 'Android', 'sdk', 'platform-tools', 'adb'),
    path.join(os.homedir(), 'Android', 'Sdk', 'platform-tools', 'adb'),
  ];
  for (const candidate of candidates) {
    if (candidate && fs.existsSync(candidate)) {
      return candidate;
    }
  }
  return 'adb';
}

function execAdb(adbPath: string, args: string[]): Promise<string> {
  return new Promise((resolve, reject) => {
    execFile(adbPath, args, { timeout: 2500 }, (err, stdout) => {
      if (err) {
        reject(err instanceof Error ? err : new Error(String(err)));
        return;
      }
      resolve(stdout);
    });
  });
}

async function ensureUsbAdbReverse(adbPath: string, port: number): Promise<void> {
  try {
    const devicesOut = await execAdb(adbPath, ['devices']);
    const serials = devicesOut
      .split('\n')
      .map((line) => line.trim())
      .filter((line) => line.length > 0 && !line.startsWith('List of devices'))
      .map((line) => /^([^\s]+)\s+device$/.exec(line)?.[1] ?? null)
      .filter((serial): serial is string => serial !== null);

    const expected = `tcp:${String(port)} tcp:${String(port)}`;
    for (const serial of serials) {
      const current = await execAdb(adbPath, ['-s', serial, 'reverse', '--list']);
      if (!current.includes(expected)) {
        await execAdb(adbPath, ['-s', serial, 'reverse', `tcp:${String(port)}`, `tcp:${String(port)}`]);
      }
    }
  } catch {
    // Ignore when adb is unavailable or device is mid-reconnect.
  }
}

export function faskesSyncPlugin(): Plugin {
  let state: SyncClinicalState = createEmptySyncState(DEFAULT_VISIT_HISTORY);
  const clients = new Set<ServerResponse>();
  let heartbeatStarted = false;

  const broadcastEvent = (eventName: string, data: unknown) => {
    const payload = `event: ${eventName}\ndata: ${JSON.stringify(data)}\n\n`;
    for (const res of clients) {
      if (res.writableEnded || res.destroyed) {
        clients.delete(res);
        continue;
      }
      try {
        res.write(payload);
      } catch {
        clients.delete(res);
      }
    }
  };

  const broadcastState = () => {
    broadcastEvent('sync', state);
  };
  const broadcastClientCount = () => {
    broadcastEvent('clients', { connectedClients: clients.size });
  };

  const ensureHeartbeat = () => {
    if (heartbeatStarted) return;
    heartbeatStarted = true;
    setInterval(() => {
      for (const res of clients) {
        if (res.writableEnded || res.destroyed) {
          clients.delete(res);
          continue;
        }
        try {
          res.write(': keep-alive\n\n');
        } catch {
          clients.delete(res);
        }
      }
    }, 10_000);
  };

  const attachMiddlewares = (middlewares: Connect.Server) => {
    middlewares.use('/api/sync/info', (req, res, next) => {
      if (req.method === 'OPTIONS') {
        writeCorsHeaders(res);
        res.statusCode = 204;
        res.end();
        return;
      }
      if (req.method !== 'GET') {
        next();
        return;
      }
      writeCorsHeaders(res);
      res.setHeader('Content-Type', 'application/json');
      res.end(
        JSON.stringify({
          ok: true,
          lanIp: getLocalLanIp(),
          connectedClients: clients.size,
          version: state.version,
        }),
      );
    });

    middlewares.use('/api/sync/state', (req, res, next) => {
      if (req.method === 'OPTIONS') {
        writeCorsHeaders(res);
        res.statusCode = 204;
        res.end();
        return;
      }
      if (req.method !== 'GET') {
        next();
        return;
      }
      writeCorsHeaders(res);
      res.setHeader('Content-Type', 'application/json');
      res.end(JSON.stringify(state));
    });

    middlewares.use('/api/sync/events', (req, res, next) => {
      if (req.method !== 'GET') {
        next();
        return;
      }
      writeCorsHeaders(res);
      res.writeHead(200, {
        'Content-Type': 'text/event-stream; charset=utf-8',
        'Cache-Control': 'no-cache, no-transform',
        Connection: 'keep-alive',
      });
      ensureHeartbeat();
      clients.add(res);
      res.write(`event: sync\ndata: ${JSON.stringify(state)}\n\n`);
      broadcastClientCount();

      attachCloseListener(req, res, () => {
        clients.delete(res);
        broadcastClientCount();
      });
    });

    middlewares.use('/api/sync/action', (req, res, next) => {
      if (req.method === 'OPTIONS') {
        writeCorsHeaders(res);
        res.statusCode = 204;
        res.end();
        return;
      }
      if (req.method !== 'POST') {
        next();
        return;
      }
      writeCorsHeaders(res);
      void readJsonBody(req)
        .then((raw) => {
          const action = SyncActionSchema.parse(raw);
          state = reduceClinicalSyncState(state, action);
          broadcastState();
          res.setHeader('Content-Type', 'application/json');
          res.end(JSON.stringify({ ok: true, state }));
        })
        .catch((err: unknown) => {
          res.statusCode = 400;
          res.setHeader('Content-Type', 'application/json');
          res.end(
            JSON.stringify({
              ok: false,
              error: err instanceof Error ? err.message : 'Invalid sync action',
            }),
          );
        });
    });
  };

  return {
    name: 'jkn-faskes-sync-relay',
    configureServer(server) {
      attachMiddlewares(server.middlewares);
      if (process.env.VITEST) return;
      const adbPath = resolveAdbBinary();
      const port = server.config.server.port;
      let checkingUsb = false;
      const tickUsbReverse = () => {
        if (checkingUsb) return;
        checkingUsb = true;
        void ensureUsbAdbReverse(adbPath, port).finally(() => {
          checkingUsb = false;
        });
      };
      tickUsbReverse();
      const usbTimer = setInterval(tickUsbReverse, 4000);
      usbTimer.unref?.();
    },
    configurePreviewServer(server) {
      attachMiddlewares(server.middlewares);
    },
  };
}
