import { EventEmitter } from 'node:events';
import { afterEach, describe, expect, it, vi } from 'vitest';

const { createConnection } = vi.hoisted(() => ({ createConnection: vi.fn() }));
vi.mock('node:net', () => ({ createConnection }));
import { connectSmtpIpv4 } from '../src/config/smtp-socket.js';

function fakeSocket() {
  const socket = Object.assign(new EventEmitter(), {
    setKeepAlive: vi.fn(),
    destroy: vi.fn((error: Error) => socket.emit('error', error)),
  });
  createConnection.mockReturnValue(socket);
  return socket;
}

afterEach(() => {
  vi.useRealTimers();
  vi.clearAllMocks();
});

describe('SMTP IPv4 connection', () => {
  it('forces IPv4 and enables keepalive after connecting', async () => {
    const socket = fakeSocket();
    const connected = connectSmtpIpv4('smtp.gmail.com', 587, 15000);
    socket.emit('connect');
    expect(await connected).toBe(socket);
    expect(createConnection).toHaveBeenCalledWith({ host: 'smtp.gmail.com', port: 587, family: 4 });
    expect(socket.setKeepAlive).toHaveBeenCalledWith(true);
  });

  it('destroys a stalled socket and reports a bounded timeout', async () => {
    vi.useFakeTimers();
    const socket = fakeSocket();
    const result = connectSmtpIpv4('smtp.gmail.com', 587, 15000);
    const rejected = expect(result).rejects.toMatchObject({ code: 'ETIMEDOUT', command: 'CONN' });
    await vi.advanceTimersByTimeAsync(15000);
    await rejected;
    expect(socket.destroy).toHaveBeenCalledOnce();
  });

  it('propagates connection failures and clears the timeout', async () => {
    vi.useFakeTimers();
    const socket = fakeSocket();
    const result = connectSmtpIpv4('smtp.gmail.com', 587, 15000);
    socket.emit('error', Object.assign(new Error('unreachable'), { code: 'ENETUNREACH' }));
    await expect(result).rejects.toMatchObject({ code: 'ENETUNREACH' });
    expect(vi.getTimerCount()).toBe(0);
  });
});
