import { request, type Locator, type Page, type Request } from '@playwright/test';
import { API_URL } from '../config';
import { file, png } from '../data/images';
import { ItemModal } from '../pages/ItemModal';
import { expect, type SavedItem } from './inventory';
import type { Session } from './items';
import { trackApiRequests } from './network';

export const CONFIRM_TEXT = '¿Eliminar este ítem? Esta acción no se puede deshacer';
export const FORBIDDEN = 'No tienes permiso sobre este ítem';
export const NOT_FOUND = 'Ítem no encontrado';

/** "Ítem base": Goku, Figuras, "Edición 1", 50.00, cantidad 2, privado y con imagen PNG propia. */
export const BASE = {
  name: 'Goku', category: 'Figuras', description: 'Edición 1', price: '50.00', quantity: '2',
  isPublic: false, image: file('a1.png', png(), 'image/png'),
};

export interface ApiItem {
  id: number; name: string; category: string; description: string | null; cost_price: number;
  quantity: number; is_public: boolean; image_url: string;
}

async function api<T>(run: (context: Awaited<ReturnType<typeof request.newContext>>) => Promise<T>): Promise<T> {
  const context = await request.newContext({ baseURL: API_URL });
  try {
    return await run(context);
  } finally {
    await context.dispose();
  }
}

/** Inventario del usuario segun la API (GET /api/items, hasta 50 por pagina). */
export const serverItems = (session: Session) => api(async (context) => {
  const response = await context.get('/api/items?limit=50', {
    headers: { Authorization: `Bearer ${session.token}` },
  });
  expect(response.status()).toBe(200);
  return (await response.json()) as { items: ApiItem[]; metrics: { total_items: number; total_investment: number } };
});

export const serverItem = async (session: Session, id: number) =>
  (await serverItems(session)).items.find((i) => i.id === id);

/** Elimina el item por API, para que la interfaz quede con una tarjeta obsoleta. */
export const deleteByApi = (session: Session, id: number) => api(async (context) => {
  const response = await context.delete(`/api/items/${id}`, { headers: { Authorization: `Bearer ${session.token}` } });
  expect(response.status()).toBe(204);
});

/** Solicitudes PUT y DELETE hacia /api/items/{id} observadas en el navegador. */
export function trackWrites(page: Page): () => Request[] {
  const requests = trackApiRequests(page);
  return () => requests.filter((r) => ['PUT', 'DELETE'].includes(r.method()));
}

export async function openEdit(page: Page, id: number): Promise<ItemModal> {
  const modal = new ItemModal(page);
  await page.getByTestId(`btn-edit-item-${id}`).click();
  await expect(modal.name).toBeVisible();
  return modal;
}

export async function openDelete(page: Page, id: number): Promise<Locator> {
  await page.getByTestId(`btn-delete-item-${id}`).click();
  const dialog = page.getByTestId('confirm-delete-modal');
  await expect(dialog).toBeVisible();
  return dialog;
}

export const isItemRequest = (method: string, id: number) => (r: { url(): string; request(): Request }) =>
  new URL(r.url()).pathname === `/api/items/${id}` && r.request().method() === method;

/** Hace expirar el token guardado en el navegador. */
export const expireSession = (page: Page, token: string) =>
  page.evaluate((value) => localStorage.setItem('access_token', value), token);

export { expect };
