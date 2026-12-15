import { request, type Page } from '@playwright/test';
import { API_URL } from '../config';
import { expect } from './inventory';

export const SETTINGS_URL = (url: URL) => url.pathname === '/api/me/showcase-settings';
export const SHOWCASE_URL = (url: URL) => url.pathname.startsWith('/api/showcase/');

/** Precondicion por API: PUT /api/me/showcase-settings. */
export async function setShowQuantity(token: string, value: boolean): Promise<void> {
  const context = await request.newContext({ baseURL: API_URL });
  const response = await context.put('/api/me/showcase-settings', {
    headers: { Authorization: `Bearer ${token}` },
    data: { show_quantity: value },
  });
  expect(response.status(), await response.text()).toBe(200);
  await context.dispose();
}

/** Intercepta solo el PUT de la configuracion. */
export const onSettingsPut = (page: Page, handler: Parameters<Page['route']>[1]) =>
  page.route(SETTINGS_URL, (route) => (route.request().method() === 'PUT' ? handler(route, route.request()) : route.fallback()));

/** Cajas de las tarjetas visibles: ninguna se solapa con otra. */
export async function expectNoOverlap(page: Page, cards: ReturnType<Page['getByTestId']>): Promise<void> {
  const boxes = await cards.evaluateAll((nodes) => nodes.map((n) => {
    const r = n.getBoundingClientRect();
    return { left: r.left, right: r.right, top: r.top, bottom: r.bottom };
  }));
  for (let i = 0; i < boxes.length; i++) {
    for (let j = i + 1; j < boxes.length; j++) {
      const a = boxes[i], b = boxes[j];
      const overlap = a.left < b.right - 0.5 && b.left < a.right - 0.5 && a.top < b.bottom - 0.5 && b.top < a.bottom - 0.5;
      expect(overlap, `las tarjetas ${i} y ${j} se solapan`).toBe(false);
    }
  }
}
