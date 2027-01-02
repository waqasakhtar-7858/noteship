import { afterEach, beforeEach, expect, test, vi } from 'vitest';
import prisma from '@/lib/prisma';
import { GET } from './route';

vi.mock('@/lib/prisma', () => ({
  default: { client: { $queryRaw: vi.fn() } },
}));

const queryRaw = vi.mocked(prisma.client.$queryRaw) as unknown as ReturnType<typeof vi.fn>;

beforeEach(() => {
  queryRaw.mockReset();
  vi.spyOn(console, 'error').mockImplementation(() => {});
});

afterEach(() => {
  vi.useRealTimers();
  vi.restoreAllMocks();
});

test('returns 200 when the database answers', async () => {
  queryRaw.mockResolvedValue([{ '?column?': 1 }]);

  const response = await GET();

  expect(response.status).toBe(200);
  expect(await response.json()).toEqual({ status: 'ok', database: 'up' });
});

test('returns 503 without the error details when the database fails', async () => {
  queryRaw.mockRejectedValue(new Error('connect ECONNREFUSED db:5432'));

  const response = await GET();
  const body = await response.text();

  expect(response.status).toBe(503);
  expect(JSON.parse(body)).toEqual({ status: 'error', database: 'down' });
  expect(body).not.toContain('5432');
});

test('returns 503 when the database does not answer in time', async () => {
  vi.useFakeTimers();
  queryRaw.mockReturnValue(new Promise(() => {}));

  const pending = GET();
  await vi.advanceTimersByTimeAsync(3000);

  expect((await pending).status).toBe(503);
});
