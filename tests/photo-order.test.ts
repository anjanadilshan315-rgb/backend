import { beforeEach, describe, expect, it, vi } from 'vitest';

const mocks = vi.hoisted(() => ({ list: vi.fn(), order: vi.fn(), all: vi.fn() }));
vi.mock('../src/modules/invitations/photo.repository.js', () => ({
  photoRepository: { listByCategory: mocks.list, setSortOrder: mocks.order, listForInvitation: mocks.all },
}));
import { photoService } from '../src/modules/invitations/photo.service.js';

beforeEach(() => {
  vi.clearAllMocks();
  mocks.list.mockResolvedValue([{ id: 1 }, { id: 2 }]);
  mocks.all.mockResolvedValue([]);
});
describe('gallery photo ordering', () => {
  it('rejects duplicate IDs even when the array has the correct length', async () => {
    await expect(photoService.reorderGallery(10, [1, 1])).rejects.toMatchObject({ code: 'INVALID_ORDER' });
    expect(mocks.order).not.toHaveBeenCalled();
  });
  it('accepts a permutation containing every gallery photo once', async () => {
    await photoService.reorderGallery(10, [2, 1]);
    expect(mocks.order).toHaveBeenCalledWith(10, [2, 1]);
  });
});
