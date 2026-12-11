import { request, type Response } from '@playwright/test';
import { API_URL } from '../config';
import { ANA } from '../data/users';
import { PLACEHOLDER, SAVED, type ItemData } from '../data/items';
import { ItemModal } from '../pages/ItemModal';
import { countItems } from './db';
import { expect, test as base } from './test';
import { deleteUploads, listUploads } from './uploads';

export interface Session {
  userId: number;
  token: string;
}

interface Fixtures {
  cleanUploads: void;
  session: Session;
  /** "ana_01" con sesion iniciada en /dashboard, con el formulario cerrado. */
  itemModal: ItemModal;
}

export const test = base.extend<Fixtures>({
  cleanUploads: [
    async ({ api: _api }, use) => {
      const before = new Set(listUploads());
      await use();
      deleteUploads(listUploads().filter((name) => !before.has(name)));
    },
    { auto: true },
  ],
  session: async ({ api }, use) => {
    const body = (await api.createUser()) as { id: number; access_token?: string };
    await use({ userId: body.id, token: body.access_token! });
  },
  itemModal: async ({ page, session }, use) => {
    await page.goto('/login');
    await page.evaluate((token) => localStorage.setItem('access_token', token), session.token);
    await page.goto('/dashboard');
    await expect(page.getByTestId('btn-open-create-modal')).toBeVisible();
    await use(new ItemModal(page));
  },
});

/** Precondicion por API: registra un item de ana y devuelve el cuerpo del 201. */
export async function createItemByApi(session: Session, data: ItemData) {
  const context = await request.newContext({ baseURL: API_URL });
  const response = await context.post('/api/items', {
    headers: { Authorization: `Bearer ${session.token}` },
    multipart: {
      name: data.name,
      category: data.category!,
      cost_price: data.price,
      is_public: String(data.isPublic),
      ...(data.image ? { image: data.image } : {}),
    },
  });
  expect(response.status(), await response.text()).toBe(201);
  const body = await response.json();
  await context.dispose();
  return body as { id: number; image_url: string; name: string };
}

export async function expectSaved(modal: ItemModal, response: Response) {
  expect(response.status(), await response.text()).toBe(201);
  await expect(modal.success).toHaveText(SAVED);
  return response.json();
}

export async function expectKept(modal: ItemModal, data: ItemData): Promise<void> {
  await expect(modal.dialog).toBeVisible();
  await expect(modal.name).toHaveValue(data.name);
  await expect(modal.category).toHaveValue(data.category ?? '');
  await expect(modal.description).toHaveValue(data.description);
  await expect(modal.price).toHaveValue(data.price);
  await expect(modal.quantity).toHaveValue(data.quantity);
  await expect(modal.publicToggle).toBeChecked({ checked: data.isPublic });
}

export async function expectRejected(
  modal: ItemModal, response: Response, data: ItemData, status: number, message: string,
): Promise<void> {
  expect(response.status(), await response.text()).toBe(status);
  await expect(modal.error).toHaveText(message);
  await expectKept(modal, data);
  await expect(modal.success).toBeHidden();
  expectNoItems();
}

/** Verificacion en la base de datos de que no se creo ningun item. */
export function expectNoItems(): void {
  expect(countItems(), 'items en la base de datos').toBe(0);
}

/** El archivo tiene un nombre nuevo, esta en /uploads y se entrega byte a byte. */
export async function expectStoredImage(modal: ItemModal, url: string, content: Buffer): Promise<void> {
  expect(url).not.toBe(PLACEHOLDER);
  expect(listUploads()).toContain(url.replace('/static/', ''));
  const response = await modal.page.request.get(url);
  expect(response.status()).toBe(200);
  expect((await response.body()).equals(content), 'el archivo difiere del enviado').toBe(true);
}

export { expect, listUploads };
