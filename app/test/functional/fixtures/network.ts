import type { Page, Request } from '@playwright/test';

const API = '**/api/**';

export const FAILURES = [
  {
    name: 'error del servidor',
    apply: (page: Page) =>
      page.route(API, (route) => route.fulfill({ status: 500, body: 'Internal Server Error' })),
  },
  {
    name: 'sin conexión',
    apply: (page: Page) => page.route(API, (route) => route.abort('internetdisconnected')),
  },
];

export async function delayApi(page: Page, milliseconds: number): Promise<void> {
  await page.route(API, async (route) => {
    await new Promise((resolve) => setTimeout(resolve, milliseconds));
    await route.continue();
  });
}

export function trackApiRequests(page: Page): Request[] {
  const requests: Request[] = [];
  page.on('request', (request) => {
    if (new URL(request.url()).pathname.startsWith('/api/')) requests.push(request);
  });
  return requests;
}
