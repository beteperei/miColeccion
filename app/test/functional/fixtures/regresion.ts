import { request, type Browser, type Page } from '@playwright/test';
import { API_URL } from '../config';
import { SAVED, item, type ItemData } from '../data/items';
import { ANA, type User } from '../data/users';
import { LoginPage } from '../pages/LoginPage';
import { ItemModal } from '../pages/ItemModal';
import { expect } from './inventory';
import { isItemRequest, openEdit } from './rf04';

export const BETO: User = { username: 'beto_02', email: 'beto@example.com', password: 'Clave123' };

/** Etiquetas comunes de la regresión. Los casos que no son @smoke corren solo en 1920x1080. */
export const tags = (flow: string, risk: 'alto' | 'medio', extra: string[] = []) => [
  '@e2e', '@regresion', `@${flow}`, `@riesgo-${risk}`, ...extra,
];
export const smokeTags = (flow: string, risk: 'alto' | 'medio', extra: string[] = []) =>
  [...tags(flow, risk, extra), '@smoke'];
export const desktopTags = (flow: string, risk: 'alto' | 'medio', extra: string[] = []) =>
  [...tags(flow, risk, extra), '@solo-escritorio'];

/** Inicio de sesión por la interfaz. */
export async function uiLogin(page: Page, user: User = ANA): Promise<void> {
  const login = new LoginPage(page);
  await login.goto();
  await login.login(user.email, user.password);
  await expect(page).toHaveURL(/\/dashboard$/);
}

/** Cierre de sesión por la interfaz: lleva a /login. */
export async function uiLogout(page: Page): Promise<void> {
  await page.getByTestId('btn-logout').click();
  await expect(page).toHaveURL(/\/login$/);
}

/** Crea un ítem desde el formulario del dashboard y devuelve el cuerpo del 201. */
export async function createItemUi(page: Page, changes: Partial<ItemData>) {
  const modal = new ItemModal(page);
  await modal.open();
  await modal.fill(item({ price: '1.00', ...changes }));
  const response = await modal.submit();
  expect(response.status(), await response.text()).toBe(201);
  await expect(modal.success).toHaveText(SAVED);
  await expect(modal.dialog).toBeHidden();
  return (await response.json()) as { id: number; name: string; image_url: string };
}

/** Edita un ítem desde su tarjeta y espera la respuesta del PUT. */
export async function editItemUi(
  page: Page, id: number, changes: { name?: string; quantity?: string; isPublic?: boolean },
): Promise<void> {
  const modal = await openEdit(page, id);
  if (changes.name !== undefined) await modal.name.fill(changes.name);
  if (changes.quantity !== undefined) await modal.quantity.fill(changes.quantity);
  if (changes.isPublic !== undefined) await modal.publicToggle.setChecked(changes.isPublic);
  const [response] = await Promise.all([page.waitForResponse(isItemRequest('PUT', id)), modal.save.click()]);
  expect(response.status(), await response.text()).toBe(200);
  await expect(modal.dialog).toBeHidden();
  await expect(modal.success).toHaveText(SAVED);
}

/** Elimina un ítem con confirmación y espera el DELETE. */
export async function deleteItemUi(page: Page, id: number): Promise<void> {
  await page.getByTestId(`btn-delete-item-${id}`).click();
  const [response] = await Promise.all([
    page.waitForResponse(isItemRequest('DELETE', id)), page.getByTestId('btn-confirm-delete').click(),
  ]);
  expect(response.status()).toBe(204);
  await expect(page.getByTestId('confirm-delete-modal')).toBeHidden();
}

/** Visitante anónimo: contexto nuevo, sin sesión, con el mismo tamaño de ventana. */
export async function visitor(browser: Browser, page: Page): Promise<{ page: Page; close: () => Promise<void> }> {
  const context = await browser.newContext({ viewport: page.viewportSize() ?? undefined });
  return { page: await context.newPage(), close: () => context.close() };
}

export const showcaseCard = (page: Page, id: number) => page.getByTestId(`showcase-item-card-${id}`);
export const SHOWCASE_CARDS = /^showcase-item-card-\d+$/;

/** PUT/DELETE de otro usuario por API (acción auxiliar de aislamiento). */
export async function writeWithToken(method: 'PUT' | 'DELETE', id: number, token: string) {
  const context = await request.newContext({ baseURL: API_URL });
  const headers = { Authorization: `Bearer ${token}` };
  const response = method === 'PUT'
    ? await context.put(`/api/items/${id}`, { headers, multipart: { name: 'Robado' } })
    : await context.delete(`/api/items/${id}`, { headers });
  const result = { status: response.status(), body: await response.json().catch(() => null) };
  await context.dispose();
  return result;
}
