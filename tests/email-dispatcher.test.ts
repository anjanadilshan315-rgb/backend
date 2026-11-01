import { beforeEach, describe, expect, it, vi } from 'vitest';

const mocks = vi.hoisted(() => ({
  verify: vi.fn(),
  send: vi.fn(),
  failQueued: vi.fn(),
  listQueued: vi.fn(),
  counts: vi.fn(),
  complete: vi.fn(),
}));
vi.mock('../src/config/mailer.js', () => ({ verifySmtp: mocks.verify, sendMail: mocks.send }));
vi.mock('../src/modules/guests/guest.repository.js', () => ({
  guestRepository: {
    failQueuedForBatch: mocks.failQueued,
    listQueuedForBatch: mocks.listQueued,
  },
}));
vi.mock('../src/modules/invitations/invitation.repository.js', () => ({
  invitationRepository: {
    findById: vi.fn().mockResolvedValue({ id: 1, slug: 'wedding' }),
  },
}));
vi.mock('../src/modules/invitations/photo.repository.js', () => ({
  photoRepository: {
    listByCategory: vi.fn().mockResolvedValue([]),
  },
}));
vi.mock('../src/modules/emails/email-batch.repository.js', () => ({
  emailBatchRepository: {
    findById: vi.fn().mockResolvedValue({ id: 10, invitation_id: 1, status: 'queued' }),
    markProcessing: vi.fn(),
    refreshCounts: mocks.counts,
    complete: mocks.complete,
  },
}));
import { emailDispatcher } from '../src/modules/emails/email-dispatcher.js';

beforeEach(() => {
  vi.clearAllMocks();
  mocks.listQueued.mockResolvedValue([]);
});

describe('batch SMTP preflight', () => {
  it('fails queued recipients together when SMTP is unavailable, without attempting each send', async () => {
    mocks.verify.mockRejectedValueOnce(new Error('Connection timeout'));
    emailDispatcher.enqueue(10);
    await vi.waitFor(() => expect(mocks.complete).toHaveBeenCalledWith(10));
    expect(mocks.verify).toHaveBeenCalledOnce();
    expect(mocks.failQueued).toHaveBeenCalledWith(
      10,
      'SMTP connection/login failed: Connection timeout',
    );
    expect(mocks.send).not.toHaveBeenCalled();
    expect(mocks.listQueued).not.toHaveBeenCalled();
    expect(mocks.counts).toHaveBeenCalledWith(10);
  });

  it('processes a batch after SMTP succeeds', async () => {
    mocks.verify.mockResolvedValueOnce(undefined);
    emailDispatcher.enqueue(11);
    await vi.waitFor(() => expect(mocks.complete).toHaveBeenCalledWith(11));
    expect(mocks.listQueued).toHaveBeenCalled();
    expect(mocks.failQueued).not.toHaveBeenCalled();
  });
});
