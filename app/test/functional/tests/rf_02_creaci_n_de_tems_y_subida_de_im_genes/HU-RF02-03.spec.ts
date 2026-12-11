import { expect, expectKept, expectNoItems, expectRejected, expectSaved, test } from '../../fixtures/items';
import { expectNoToken } from '../../fixtures/asserts';
import { deactivateUser, truncateUsers } from '../../fixtures/db';
import { delayApi, trackApiRequests } from '../../fixtures/network';
import { expiredToken, signToken } from '../../data/jwt';
import { file, GIF, MB, png, pngOfSize } from '../../data/images';
import {
  BAD_FORMAT, fieldError, item, PLACEHOLDER, SAVED, SERVER_FAILURE, TOO_BIG, type ItemData,
} from '../../data/items';
import type { ItemModal } from '../../pages/ItemModal';
import type { Page, Request } from '@playwright/test';

const REGRESION = { tag: ['@regresion'] };
const SMOKE = { tag: ['@smoke'] };
const photo = () => file('foto.png', png(), 'image/png');
const gif = () => file('foto.gif', GIF, 'image/gif');
const itemPosts = (requests: Request[]) =>
  requests.filter((r) => r.method() === 'POST' && new URL(r.url()).pathname === '/api/items');

async function openAndFill(itemModal: ItemModal, data: ItemData = item()) {
  await test.step('Precondición: formulario abierto y completado', async () => {
    await itemModal.open();
    await itemModal.fill(data);
  });
}

async function expectInitial(itemModal: ItemModal) {
  await expect(itemModal.name).toHaveValue('');
  await expect(itemModal.description).toHaveValue('');
  await expect(itemModal.price).toHaveValue('');
  expect(await itemModal.selectedFiles()).toBe(0);
  await expect(itemModal.category).toHaveValue('');
  expect(await itemModal.selectedCategoryText()).toBe('Selecciona una categoría');
  await expect(itemModal.quantity).toHaveValue('1');
  await expect(itemModal.publicToggle).not.toBeChecked();
}

test('TC-RF02-03-001 - Mostrar el formulario con sus valores iniciales', SMOKE, async ({ itemModal }) => {
  await expect(itemModal.dialog).toBeHidden();
  await itemModal.open();
  for (const element of [itemModal.name, itemModal.category, itemModal.description, itemModal.price,
    itemModal.quantity, itemModal.publicToggle, itemModal.image, itemModal.save, itemModal.cancel]) {
    await expect(element).toBeVisible();
  }
  await expectInitial(itemModal);
});

test('TC-RF02-03-002 - Cerrar el modal y confirmar el registro al guardar', SMOKE,
  async ({ session, itemModal }) => {
    await openAndFill(itemModal);
    const response = await itemModal.submit();
    expect(await response.request().headerValue('authorization')).toBe(`Bearer ${session.token}`);
    await expectSaved(itemModal, response);
    await expect(itemModal.dialog).toBeHidden();
  });

test('TC-RF02-03-003 - Registrar un ítem público con una fotografía de 5 MB', REGRESION,
  async ({ itemModal }) => {
    const image = file('foto.png', pngOfSize(5 * MB), 'image/png');
    await openAndFill(itemModal, item({ isPublic: true, image }));
    const body = await expectSaved(itemModal, await itemModal.submit());
    expect(body.is_public).toBe(true);
    expect(body.image_url).not.toBe(PLACEHOLDER);
  });

test('TC-RF02-03-004 - Validar solo en el backend y conservar lo escrito', REGRESION,
  async ({ page, itemModal }) => {
    const requests = trackApiRequests(page);
    const data = item({ price: '-1', description: 'Edición limitada' });
    await openAndFill(itemModal, data);
    await expectRejected(itemModal, await itemModal.submit(), data, 422, fieldError('precio'));
    expect(itemPosts(requests)).toHaveLength(1);
  });

test('TC-RF02-03-005 - Enviar una sola solicitud al pulsar dos veces guardar', REGRESION,
  async ({ page, itemModal }) => {
    const requests = trackApiRequests(page);
    await openAndFill(itemModal);
    await delayApi(page, 3000);
    const response = page.waitForResponse('**/api/items');
    await itemModal.save.dblclick();
    await expect(itemModal.save).toBeDisabled();
    await expectSaved(itemModal, await response);
    expect(itemPosts(requests)).toHaveLength(1);
    await expect(itemModal.error).toBeHidden();
  });

const setToken = (page: Page, token: string) =>
  page.evaluate((value) => localStorage.setItem('access_token', value), token);
const inOneHour = () => Math.floor(Date.now() / 1000) + 3600;

type State = (context: {
  page: Page; userId: number; createUser: (changes: object) => Promise<{ id: number }>;
}) => Promise<void>;

const expired: State = ({ page }) => setToken(page, expiredToken());

const STATES: [string, string, State][] = [
  ['vencido', '45.50', expired],
  ['firma inválida', '45.50', ({ page, userId }) =>
    setToken(page, signToken({ user_id: userId, username: 'ana_01', exp: inOneHour() }, 'x'.repeat(40)))],
  ['ilegible', '45.50', ({ page }) => setToken(page, 'no-es-un-jwt')],
  ['ausente', '45.50', ({ page }) => page.evaluate(() => localStorage.removeItem('access_token'))],
  ['usuario inexistente', '45.50', async () => truncateUsers()],
  ['vencido y precio inválido', '-1', expired],
  ['usuario inactivo', '45.50', async () => deactivateUser('ana_01')],
  ['username distinto', '45.50', async ({ userId, createUser }) => {
    truncateUsers();
    const other = await createUser({ username: 'otro_01', email: 'otro@example.com' });
    expect(other.id, 'debe recibir el mismo user_id').toBe(userId);
  }],
];

for (const [label, price, apply] of STATES) {
  test(`TC-RF02-03-006 - Cerrar la sesión cuando la API rechaza el token: ${label}`, REGRESION,
    async ({ page, api, session, itemModal }) => {
      await openAndFill(itemModal, item({ price }));
      await apply({ page, userId: session.userId, createUser: (changes) => api.createUser(changes) });
      expect((await itemModal.submit()).status()).toBe(401);
      await expect(page).toHaveURL('/login');
      await expectNoToken(page);
      await expect(itemModal.success).toBeHidden();
      expectNoItems();
    });
}

test('TC-RF02-03-007 - Cancelar el registro sin enviar datos', REGRESION, async ({ page, itemModal }) => {
  const requests = trackApiRequests(page);
  await openAndFill(itemModal);
  await itemModal.cancel.click();
  await expect(itemModal.dialog).toBeHidden();
  expect(itemPosts(requests)).toHaveLength(0);
  await expect(itemModal.success).toBeHidden();
  expectNoItems();
});

for (const action of ['cancelar', 'guardar']) {
  test(`TC-RF02-03-008 - Mostrar el formulario vacío al reabrirlo después de ${action}`, REGRESION,
    async ({ itemModal }) => {
      await openAndFill(itemModal, item({
        description: 'Edición limitada', quantity: '3', isPublic: true, image: photo(),
      }));
      if (action === 'cancelar') await itemModal.cancel.click();
      else await expectSaved(itemModal, await itemModal.submit());
      await expect(itemModal.dialog).toBeHidden();
      await itemModal.open();
      await expectInitial(itemModal);
    });
}

test('TC-RF02-03-009 - Corregir la imagen rechazada y guardar sin volver a escribir', REGRESION,
  async ({ itemModal }) => {
    await openAndFill(itemModal);
    await itemModal.image.setInputFiles(gif());
    await expect(itemModal.error).toHaveText(BAD_FORMAT);
    await expectKept(itemModal, item());
    await itemModal.image.setInputFiles(photo());
    await expectSaved(itemModal, await itemModal.submit());
    await expect(itemModal.dialog).toBeHidden();
  });

for (const [label, changes, field] of [
  ['formulario vacío', { name: '', category: undefined, price: '' }, 'nombre'],
  ['categoría y precio', { category: undefined, price: '-1' }, 'categoría'],
  ['descripción y precio', { description: 'a'.repeat(501), price: '-1' }, 'descripción'],
  ['precio y cantidad', { price: '-1', quantity: '-1' }, 'precio'],
  ['cantidad e imagen', {
    quantity: '-1', image: file('foto.png', Buffer.from('texto'), 'image/png'),
  }, 'cantidad'],
] as [string, Partial<ItemData>, string][]) {
  test(`TC-RF02-03-010 - Informar solo el primer campo inválido: ${label}`, REGRESION, async ({ itemModal }) => {
    const data = item(changes);
    await openAndFill(itemModal, data);
    await expectRejected(itemModal, await itemModal.submit(), data, 422, fieldError(field));
  });
}

for (const [label, fail] of [
  ['error 500', (page: Page) =>
    page.route('**/api/items', (route) => route.fulfill({ status: 500, body: 'Internal Server Error' }))],
  ['sin conexión', (page: Page) =>
    page.route('**/api/items', (route) => route.abort('internetdisconnected'))],
] as const) {
  test(`TC-RF02-03-011 - Informar un fallo del servidor o de conexión: ${label}`, REGRESION,
    async ({ page, itemModal }) => {
      await openAndFill(itemModal);
      await fail(page);
      await itemModal.save.click();
      await expect(itemModal.error).toHaveText(SERVER_FAILURE);
      await expectKept(itemModal, item());
      await expect(itemModal.save).toBeEnabled();
      expectNoItems();
    });
}

for (const [label, name, make, message] of [
  ['GIF', 'foto.gif', () => GIF, BAD_FORMAT],
  ['BMP', 'foto.bmp', () => Buffer.from('BM'), BAD_FORMAT],
  ['SVG', 'foto.svg', () => Buffer.from('<svg xmlns="http://www.w3.org/2000/svg"/>'), BAD_FORMAT],
  ['PDF', 'manual.pdf', () => Buffer.from('%PDF-1.4\n%%EOF'), BAD_FORMAT],
  ['sin extensión', 'foto', () => png(), BAD_FORMAT],
  ['1 byte de más', 'foto.png', () => pngOfSize(5_242_881), TOO_BIG],
  ['20 MB', 'foto.png', () => pngOfSize(20_971_520), TOO_BIG],
] as const) {
  test(`TC-RF02-03-012 - Descartar al seleccionarlo un archivo no permitido: ${label}`, REGRESION,
    async ({ page, itemModal }) => {
      const requests = trackApiRequests(page);
      await itemModal.open();
      await itemModal.image.setInputFiles(file(name, make()));
      await expect(itemModal.error).toHaveText(message);
      expect(await itemModal.selectedFiles()).toBe(0);
      expect(itemPosts(requests)).toHaveLength(0);
      expectNoItems();
    });
}

test('TC-RF02-03-013 - Guardar con el placeholder después de un archivo descartado', REGRESION,
  async ({ itemModal }) => {
    await openAndFill(itemModal);
    await itemModal.image.setInputFiles(gif());
    await expect(itemModal.error).toHaveText(BAD_FORMAT);
    const response = await itemModal.submit();
    expect((await expectSaved(itemModal, response)).image_url).toBe(PLACEHOLDER);
    await expect(itemModal.success).toHaveText(SAVED);
  });
