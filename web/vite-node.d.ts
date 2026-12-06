declare interface NodeIntervalHandle {
  unref?: () => void;
}
declare function setInterval(handler: () => void, timeoutMs: number): NodeIntervalHandle;
declare function clearInterval(handle: NodeIntervalHandle): void;

declare const process: {
  env: Record<string, string | undefined>;
};

declare class TextDecoder {
  constructor(label?: string);
  decode(input?: Uint8Array, options?: { stream?: boolean }): string;
}

declare module 'node:os' {
  export interface NetworkInterfaceInfo {
    address: string;
    family: string;
    internal: boolean;
  }
  export function networkInterfaces(): Record<string, NetworkInterfaceInfo[] | undefined>;
  export function homedir(): string;
}

declare module 'node:fs' {
  export function existsSync(filePath: string): boolean;
}

declare module 'node:path' {
  export function join(...paths: string[]): string;
}

declare module 'node:child_process' {
  export function execFile(
    file: string,
    args: string[],
    options: { timeout?: number },
    callback: (err: Error | null, stdout: string, stderr: string) => void,
  ): void;
}

declare module 'http' {
  export class IncomingMessage {
    method?: string;
    on(event: 'data', listener: (chunk: Uint8Array) => void): this;
    on(event: 'end' | 'close', listener: () => void): this;
    on(event: 'error', listener: (err: Error) => void): this;
  }
  export class ServerResponse {
    statusCode: number;
    writableEnded?: boolean;
    destroyed?: boolean;
    setHeader(name: string, value: string): void;
    writeHead(statusCode: number, headers: Record<string, string>): this;
    write(chunk: string): boolean;
    end(data?: string): this;
    on(event: 'close', listener: () => void): this;
  }
}

declare module 'node:http' {
  export { IncomingMessage, ServerResponse } from 'http';
}
