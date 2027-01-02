import prisma from '@/lib/prisma';

// Always run the check again. A saved old answer would be useless here.
export const dynamic = 'force-dynamic';

const TIMEOUT_MS = 3000;

/**
 * Tells Docker, Kubernetes and the pipeline if the app can really do its work.
 *
 * /api/heartbeat only shows that the web server answers. This check also sends a
 * small query to the database, because the app is of no use without it.
 */
export async function GET() {
  let timer: ReturnType<typeof setTimeout> | undefined;

  const timeout = new Promise<never>((_, reject) => {
    timer = setTimeout(() => reject(new Error('Database check timed out')), TIMEOUT_MS);
  });

  try {
    await Promise.race([prisma.client.$queryRaw`select 1`, timeout]);

    return Response.json({ status: 'ok', database: 'up' });
  } catch (e) {
    // The reason goes to the log only. It can contain the database address.
    console.error('Health check failed:', e);

    return Response.json({ status: 'error', database: 'down' }, { status: 503 });
  } finally {
    clearTimeout(timer);
  }
}
