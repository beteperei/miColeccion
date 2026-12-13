import { request, type APIRequestContext } from '@playwright/test';
import { API_URL } from '../config';
import type { FilePayload } from '../data/images';
import { expect, test as base } from './items';

export interface NewItem {
  name: string;
  category?: string;
  description?: string;
  price?: string;
  quantity?: string;
  isPublic?: boolean;
  image?: FilePayload;
}

export interface SavedItem {
  id: number;
  name: string;
  image_url: string;
}

export interface Inventory {
  /** Precondicion por API: items de "ana_01", salvo que se indique el token de otro. */
  add(item: string | NewItem, token?: string): Promise<SavedItem>;
  /** "N items numerados": "<prefijo> 01" a "<prefijo> N". */
  numbered(count: number, changes?: Partial<NewItem>, prefix?: string): Promise<SavedItem[]>;
  /** Registra a "beto_02" y devuelve su token. */
  beto(): Promise<string>;
  /** Inicia la sesion de "ana_01" y abre /dashboard. */
  open(): Promise<void>;
  /** Guarda el token en el navegador sin abrir /dashboard. */
  login(token?: string): Promise<void>;
}

export const names = (count: number, prefix = 'Item', from = 1) =>
  Array.from({ length: count }, (_, i) => `${prefix} ${String(from + i).padStart(2, '0')}`);

async function createItem(context: APIRequestContext, token: string, item: NewItem): Promise<SavedItem> {
  const response = await context.post('/api/items', {
    headers: { Authorization: `Bearer ${token}` },
    multipart: {
      name: item.name,
      category: item.category ?? 'Figuras',
      cost_price: item.price ?? '1.00',
      quantity: item.quantity ?? '1',
      is_public: String(item.isPublic ?? false),
      ...(item.description ? { description: item.description } : {}),
      ...(item.image ? { image: item.image } : {}),
    },
  });
  expect(response.status(), await response.text()).toBe(201);
  return response.json();
}

export const test = base.extend<{ inventory: Inventory }>({
  inventory: async ({ api, session, page }, use) => {
    const context = await request.newContext({ baseURL: API_URL });
    const add: Inventory['add'] = (item, token = session.token) =>
      createItem(context, token, typeof item === 'string' ? { name: item } : item);
    const login = async (token = session.token) => {
      await page.goto('/login');
      await page.evaluate((value) => localStorage.setItem('access_token', value), token);
    };
    await use({
      add,
      async numbered(count, changes = {}, prefix = 'Item') {
        const saved: SavedItem[] = [];
        for (const name of names(count, prefix)) saved.push(await add({ ...changes, name }));
        return saved;
      },
      async beto() {
        const body = (await api.createUser({ username: 'beto_02', email: 'beto@example.com' })) as {
          access_token?: string;
        };
        return body.access_token!;
      },
      login,
      async open() {
        await login();
        await page.goto('/dashboard');
      },
    });
    await context.dispose();
  },
});

export { expect };
