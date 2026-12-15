import { expectNoHorizontalOverflow } from '../../fixtures/asserts';
import { deactivateUser } from '../../fixtures/db';
import { expect, test } from '../../fixtures/inventory';
import { expectNoOverlap, setShowQuantity, SHOWCASE_URL } from '../../fixtures/showcase';
import { SERVER_FAILURE } from '../../data/items';
import { ANA } from '../../data/users';

const SMOKE = { tag: ['@smoke'] };
const REGRESION = { tag: ['@regresion'] };
// Fijan su propia ventana: se ejecutan una sola vez.
const VIEWPORT = { tag: ['@regresion', '@viewport'] };
const CARDS = /^showcase-item-card-\d+$/;

const goku = { name: 'Goku', category: 'Figuras', description: 'Edición limitada', price: '50.00', quantity: '4', isPublic: true };

test('TC-RF05-03-001 - Abrir la vitrina sin sesión sin redirigir a /login', SMOKE,
  async ({ inventory, page }) => {
    await inventory.add(goku);
    await page.goto('/');

    await page.goto('/showcase/ana_01');

    await expect(page).toHaveURL(/\/showcase\/ana_01$/);
    await expect(page.getByTestId('showcase-header-username')).toHaveText('ana_01');
  });

test('TC-RF05-03-002 - Mostrar solo las tarjetas de ítems públicos', SMOKE,
  async ({ inventory, page }) => {
    const publicItem = await inventory.add(goku);
    const privateItem = await inventory.add({ name: 'Secreto', price: '10.00', isPublic: false });

    await page.goto('/showcase/ana_01');

    await expect(page.getByTestId(`showcase-item-card-${publicItem.id}`)).toBeVisible();
    await expect(page.getByTestId(`showcase-item-card-${privateItem.id}`)).toHaveCount(0);
  });

test('TC-RF05-03-003 - Mostrar foto, nombre, categoría, descripción y cantidad en la tarjeta', REGRESION,
  async ({ inventory, page }) => {
    const { id } = await inventory.add(goku);

    await page.goto('/showcase/ana_01');

    const card = page.getByTestId(`showcase-item-card-${id}`);
    await expect(card.getByTestId(`showcase-item-image-${id}`)).toBeVisible();
    await expect(page.getByTestId(`showcase-item-name-${id}`)).toHaveText('Goku');
    await expect(page.getByTestId(`showcase-item-category-${id}`)).toHaveText('Figuras');
    await expect(page.getByTestId(`showcase-item-description-${id}`)).toHaveText('Edición limitada');
    await expect(page.getByTestId(`showcase-item-quantity-${id}`)).toHaveText('Cantidad: 4');
  });

test('TC-RF05-03-004 - Omitir la descripción cuando es nula', REGRESION,
  async ({ inventory, page }) => {
    const { id } = await inventory.add({ name: 'Sin texto', isPublic: true });

    await page.goto('/showcase/ana_01');

    const card = page.getByTestId(`showcase-item-card-${id}`);
    await expect(card).toBeVisible();
    await expect(card.getByTestId(`showcase-item-description-${id}`)).toHaveCount(0);
  });

test('TC-RF05-03-005 - No renderizar cost_price en la página', SMOKE,
  async ({ inventory, page }) => {
    const { id } = await inventory.add(goku);
    const bodies: string[] = [];
    page.on('response', async (response) => {
      if (SHOWCASE_URL(new URL(response.url()))) bodies.push(await response.text());
    });

    await page.goto('/showcase/ana_01');
    await expect(page.getByTestId(`showcase-item-card-${id}`)).toBeVisible();

    const html = await page.content();
    expect(html).not.toContain('50.00');
    expect(html).not.toContain('cost_price');
    expect(bodies.length).toBeGreaterThan(0);
    for (const body of bodies) expect(body).not.toContain('cost_price');
  });

test('TC-RF05-03-006 - Mostrar el estado vacío cuando no hay ítems públicos', SMOKE,
  async ({ api, inventory, page }) => {
    const other = (await api.createUser({ username: 'sin_items', email: 'sin@example.com' })) as unknown as { access_token: string };
    await inventory.add({ name: 'Secreto', isPublic: false }, other.access_token);

    await page.goto('/showcase/sin_items');

    await expect(page.getByTestId('showcase-empty-state')).toHaveText('Este coleccionista aún no tiene ítems públicos');
    await expect(page.getByTestId('showcase-not-found')).toHaveCount(0);
  });

for (const [username, reason] of [['no_existe', 'usuario inexistente'], ['x', 'formato inválido'], ['ana-01', 'formato inválido']]) {
  test(`TC-RF05-03-007 - Mostrar no encontrado para ${reason} (${username})`, SMOKE,
    async ({ inventory, page }) => {
      await inventory.add(goku);

      await page.goto(`/showcase/${username}`);

      await expect(page.getByTestId('showcase-not-found')).toHaveText('Vitrina no encontrada');
      await expect(page.getByTestId('showcase-empty-state')).toHaveCount(0);
    });
}

test('TC-RF05-03-008 - Mostrar no encontrado para un usuario inactivo', REGRESION,
  async ({ api, inventory, page }) => {
    const other = (await api.createUser({ username: 'inactivo_01', email: 'inactivo@example.com' })) as unknown as { access_token: string };
    await inventory.add({ name: 'Visible', isPublic: true }, other.access_token);
    deactivateUser('inactivo_01');

    await page.goto('/showcase/inactivo_01');

    await expect(page.getByTestId('showcase-not-found')).toHaveText('Vitrina no encontrada');
    await expect(page.getByTestId(CARDS)).toHaveCount(0);
  });

test('TC-RF05-03-009 - Recorrer las páginas de una vitrina de 120 ítems', REGRESION,
  async ({ inventory, page }) => {
    test.setTimeout(120_000);
    await inventory.numbered(120, { isPublic: true });
    const cards = page.getByTestId(CARDS);

    await page.goto('/showcase/ana_01');

    await expect(cards).toHaveCount(50);
    await expect(page.getByTestId('showcase-pagination-info')).toHaveText('Página 1 de 3');
    await expect(page.getByTestId('showcase-prev-page')).toBeDisabled();
    const first = await cards.evaluateAll((nodes) => nodes.map((n) => n.getAttribute('data-testid')));

    await page.getByTestId('showcase-next-page').click();

    await expect(page.getByTestId('showcase-pagination-info')).toHaveText('Página 2 de 3');
    await expect(cards).toHaveCount(50);
    // La información de página cambia antes que las tarjetas: se espera a que se renueven.
    await expect.poll(async () => {
      const current = await cards.evaluateAll((nodes) => nodes.map((n) => n.getAttribute('data-testid')));
      return current.length === 50 && current.every((id) => !first.includes(id));
    }).toBe(true);
  });

for (const [total, visible, shown] of [[1, false, 1], [50, false, 50], [51, true, 50]] as const) {
  test(`TC-RF05-03-010 - Mostrar los controles de paginación con ${total} ítems públicos`, REGRESION,
    async ({ inventory, page }) => {
      test.setTimeout(120_000);
      await inventory.numbered(total, { isPublic: true });

      await page.goto('/showcase/ana_01');

      await expect(page.getByTestId(CARDS)).toHaveCount(shown);
      for (const id of ['showcase-prev-page', 'showcase-next-page', 'showcase-pagination-info']) {
        await expect(page.getByTestId(id)).toHaveCount(visible ? 1 : 0);
      }
    });
}

for (const size of [{ width: 1920, height: 1080 }, { width: 375, height: 812 }]) {
  test(`TC-RF05-03-011 - Renderizar la vitrina sin desbordamiento ni solapamiento en ${size.width}x${size.height}`, VIEWPORT,
    async ({ inventory, page }) => {
      await inventory.numbered(12, { isPublic: true, description: 'Descripción completa de la pieza' });
      await page.setViewportSize(size);

      await page.goto('/showcase/ana_01');

      await expect(page.getByTestId(CARDS)).toHaveCount(12);
      await expectNoHorizontalOverflow(page);
      await expectNoOverlap(page, page.getByTestId(CARDS));
    });
}

test('TC-RF05-03-012 - Mostrar Cargando mientras la API no responde', REGRESION,
  async ({ inventory, page }) => {
    const { id } = await inventory.add(goku);
    await page.route(SHOWCASE_URL, async (route) => {
      await new Promise((resolve) => setTimeout(resolve, 3000));
      await route.continue();
    });

    await page.goto('/showcase/ana_01');

    await expect(page.getByText('Cargando...')).toBeVisible();
    await expect(page.getByTestId(`showcase-item-card-${id}`)).toBeVisible({ timeout: 10_000 });
  });

for (const [fallo, handler] of [
  ['responde 500', (route: import('@playwright/test').Route) => route.fulfill({ status: 500, body: 'Internal Server Error' })],
  ['se aborta sin conexión', (route: import('@playwright/test').Route) => route.abort('internetdisconnected')],
] as const) {
  test(`TC-RF05-03-013 - Mostrar el error de carga ante ${fallo}`, REGRESION,
    async ({ inventory, page }) => {
      await inventory.add(goku);
      await page.route(SHOWCASE_URL, handler);

      await page.goto('/showcase/ana_01');

      await expect(page.getByTestId('showcase-error-msg')).toHaveText(SERVER_FAILURE);
      await expect(page.getByTestId('showcase-not-found')).toHaveCount(0);
    });
}

test('TC-RF05-03-014 - Ocultar la cantidad en todas las tarjetas cuando show_quantity es false', REGRESION,
  async ({ inventory, session, page }) => {
    await inventory.numbered(3, { isPublic: true, quantity: '4' });
    await setShowQuantity(session.token, false);

    await page.goto('/showcase/ana_01');

    await expect(page.getByTestId(CARDS)).toHaveCount(3);
    await expect(page.getByTestId(/^showcase-item-quantity-/)).toHaveCount(0);
    await expect(page.locator('body')).not.toContainText('Cantidad');
  });

for (const route of ['/showcase/ANA_01', '/showcase/%20ana_01%20']) {
  test(`TC-RF05-03-015 - Normalizar el username de la URL "${route}"`, REGRESION,
    async ({ inventory, page }) => {
      await inventory.add(goku);

      await page.goto(route);

      await expect(page.getByTestId('showcase-header-username')).toHaveText(ANA.username);
    });
}

test('TC-RF05-03-016 - Mostrar como texto un nombre de ítem con HTML', REGRESION,
  async ({ inventory, page }) => {
    const { id } = await inventory.add({ name: '<script>alert(1)</script>', isPublic: true });
    const dialogs: string[] = [];
    page.on('dialog', async (dialog) => { dialogs.push(dialog.message()); await dialog.dismiss(); });

    await page.goto('/showcase/ana_01');

    await expect(page.getByTestId(`showcase-item-name-${id}`)).toHaveText('<script>alert(1)</script>');
    expect(dialogs).toEqual([]);
  });
