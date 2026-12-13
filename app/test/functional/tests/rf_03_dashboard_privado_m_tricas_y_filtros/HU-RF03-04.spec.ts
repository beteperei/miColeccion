import { expectNoHorizontalOverflow, expectNoToken, storedToken } from '../../fixtures/asserts';
import { expect, names, test } from '../../fixtures/inventory';
import { delayApi, trackApiRequests } from '../../fixtures/network';
import { file, png } from '../../data/images';
import { item, PLACEHOLDER, SERVER_FAILURE } from '../../data/items';
import { ItemModal } from '../../pages/ItemModal';
import type { Page, Route } from '@playwright/test';

const SMOKE = { tag: ['@smoke'] };
const REGRESION = { tag: ['@regresion'] };
// Fijan su propia ventana: se ejecutan una sola vez.
const VIEWPORT = { tag: ['@regresion', '@viewport'] };
const RESOLUTIONS = [{ width: 1920, height: 1080 }, { width: 375, height: 812 }];

/** Intercepta solo GET /api/items. */
const onInventory = (page: Page, handler: (route: Route) => Promise<void>) =>
  page.route((url) => url.pathname === '/api/items',
    (route) => (route.request().method() === 'GET' ? handler(route) : route.fallback()));

const imageLoaded = (image: HTMLElement | SVGElement) =>
  (image as HTMLImageElement).complete && (image as HTMLImageElement).naturalWidth > 0;

test('TC-RF03-04-001 - Mostrar métricas y una tarjeta por cada ítem', SMOKE,
  async ({ inventory, dashboardPage }) => {
    const first = await inventory.add({ name: 'Goku SSJ', isPublic: true });
    const second = await inventory.add('Vegeta');

    await inventory.open();

    await expect(dashboardPage.totalItems).toHaveText('2');
    await expect(dashboardPage.totalInvestment).toHaveText('S/ 2.00');
    await expect(dashboardPage.cards).toHaveCount(2);
    await expect(dashboardPage.card(first.id)).toContainText('Goku SSJ');
    await expect(dashboardPage.card(second.id)).toContainText('Vegeta');
  });

test('TC-RF03-04-002 - Redirigir al login sin sesión', SMOKE,
  async ({ dashboardPage, page }) => {
    const requests = trackApiRequests(page);

    await dashboardPage.goto();

    await expect(page).toHaveURL(/\/login$/);
    await expect(page.getByTestId('auth-submit-btn')).toBeVisible();
    expect(await storedToken(page)).toBeNull();
    expect(requests.filter((r) => new URL(r.url()).pathname === '/api/items')).toHaveLength(0);
  });

test('TC-RF03-04-003 - Abrir la vitrina del usuario en la misma pestaña', SMOKE,
  async ({ inventory, dashboardPage, page, context }) => {
    await inventory.open();

    await dashboardPage.showcase.click();

    await expect(page).toHaveURL(/\/showcase\/ana_01$/);
    expect(context.pages()).toHaveLength(1);
  });

test('TC-RF03-04-004 - Actualizar tarjetas y métricas al registrar un ítem', SMOKE,
  async ({ inventory, dashboardPage, page }) => {
    const modal = new ItemModal(page);
    await test.step('Precondición: dashboard vacío y formulario completado', async () => {
      await inventory.open();
      await expect(dashboardPage.emptyState).toBeVisible();
      await modal.open();
      await modal.fill(item({ price: '45.50', quantity: '2' }));
      await page.evaluate(() => Object.assign(window, { sinRecarga: true }));
    });
    await test.step('Paso: guardar', () => modal.save.click());
    await test.step('Resultado: tarjeta y métricas sin recargar', async () => {
      await expect(dashboardPage.cards).toHaveText(dashboardPage.cardNames(['Goku SSJ']));
      await expect(dashboardPage.totalItems).toHaveText('2');
      await expect(dashboardPage.totalInvestment).toHaveText('S/ 91.00');
      await expect(dashboardPage.emptyState).toBeHidden();
      expect(await page.evaluate(() => 'sinRecarga' in window), 'la página se recargó').toBe(true);
    });
  });

for (const viewport of RESOLUTIONS) {
  const size = `${viewport.width}x${viewport.height}`;

  test(`TC-RF03-04-005 - Mostrar el dashboard sin desbordamiento ni tarjetas solapadas: ${size}`, VIEWPORT,
    async ({ inventory, dashboardPage, page }) => {
      await page.setViewportSize(viewport);
      await inventory.numbered(10);
      await inventory.add({ name: 'A'.repeat(100), price: '99999999.99', quantity: '9999' });

      await inventory.open();

      await expect(dashboardPage.cards).toHaveCount(10);
      await expect(dashboardPage.totalInvestment).toBeVisible();
      await expectNoHorizontalOverflow(page);
      const boxes = await Promise.all((await dashboardPage.cards.all()).map((card) => card.boundingBox()));
      boxes.forEach((a, i) => boxes.slice(i + 1).forEach((b) => {
        const apart = a!.x + a!.width <= b!.x + 0.5 || b!.x + b!.width <= a!.x + 0.5
          || a!.y + a!.height <= b!.y + 0.5 || b!.y + b!.height <= a!.y + 0.5;
        expect(apart, `tarjetas superpuestas: ${JSON.stringify([a, b])}`).toBe(true);
      }));
    });

  test(`TC-RF03-04-006 - Mostrar el modal de registro sin desbordamiento: ${size}`, VIEWPORT,
    async ({ inventory, dashboardPage, page }) => {
      const modal = new ItemModal(page);
      await page.setViewportSize(viewport);
      await inventory.numbered(11);
      await inventory.open();
      await expect(dashboardPage.cards).toHaveCount(10);

      await modal.open();

      await expectNoHorizontalOverflow(page);
      const box = (await modal.dialog.boundingBox())!;
      expect(box.x).toBeGreaterThanOrEqual(0);
      expect(box.x + box.width).toBeLessThanOrEqual(viewport.width);
      for (const button of [modal.save, modal.cancel]) {
        await button.scrollIntoViewIfNeeded();
        await expect(button).toBeInViewport({ ratio: 1 });
      }
    });
}

test('TC-RF03-04-007 - Mostrar los datos principales en la tarjeta', SMOKE,
  async ({ inventory, dashboardPage }) => {
    const saved = await inventory.add({
      name: 'Goku SSJ', isPublic: true, quantity: '3', price: '1234.50',
      description: 'Edición limitada', image: file('foto.png', png(), 'image/png'),
    });

    await inventory.open();

    const card = dashboardPage.card(saved.id);
    await expect(card.getByRole('img')).toHaveAttribute('src', saved.image_url);
    expect(saved.image_url).not.toBe(PLACEHOLDER);
    await expect.poll(() => card.getByRole('img').evaluate(imageLoaded)).toBe(true);
    for (const text of ['Goku SSJ', 'Figuras', 'S/ 1,234.50', 'Público']) {
      await expect(card).toContainText(text);
    }
    await expect(card.getByText(/^(Cantidad:?\s*)?3$/)).toBeVisible();
    await expect(card).not.toContainText('Edición limitada');
    await expect(dashboardPage.totalInvestment).toHaveText('S/ 3,703.50');
  });

test('TC-RF03-04-008 - Identificar un ítem privado sin fotografía', REGRESION,
  async ({ inventory, dashboardPage }) => {
    const saved = await inventory.add('Vegeta');

    await inventory.open();

    const card = dashboardPage.card(saved.id);
    await expect(card).toContainText('Privado');
    await expect(card.getByRole('img')).toHaveAttribute('src', PLACEHOLDER);
    await expect.poll(() => card.getByRole('img').evaluate(imageLoaded)).toBe(true);
  });

test('TC-RF03-04-009 - Mostrar como texto un nombre con código HTML', REGRESION,
  async ({ inventory, dashboardPage, page }) => {
    const name = '<img src=x onerror=alert(1)>';
    const saved = await inventory.add(name);
    const dialogs: string[] = [];
    page.on('dialog', (dialog) => {
      dialogs.push(dialog.message());
      void dialog.dismiss();
    });

    await inventory.open();

    await expect(dashboardPage.card(saved.id)).toContainText(name);
    // Solo la fotografia: el nombre no genero otro elemento <img>.
    await expect(dashboardPage.card(saved.id).getByRole('img')).toHaveCount(1);
    expect(dialogs).toEqual([]);
  });

test('TC-RF03-04-010 - Mostrar el mensaje de inventario vacío', REGRESION,
  async ({ inventory, dashboardPage }) => {
    await inventory.open();

    await expect(dashboardPage.emptyState).toHaveText('Aún no tienes ítems');
    await expect(dashboardPage.totalItems).toHaveText('0');
    await expect(dashboardPage.totalInvestment).toHaveText('S/ 0.00');
    await expect(dashboardPage.noResults).toBeHidden();
  });

test('TC-RF03-04-011 - Mostrar el indicador de carga mientras llega la respuesta', REGRESION,
  async ({ inventory, dashboardPage, page }) => {
    await inventory.login();
    await delayApi(page, 3000);

    await dashboardPage.goto();

    await expect(dashboardPage.loading).toBeVisible();
    await expect(dashboardPage.totalItems).toBeHidden();
    await expect(dashboardPage.totalItems).toBeVisible();
    await expect(dashboardPage.loading).toBeHidden();
  });

const FAILURES: [string, (route: Route) => Promise<void>][] = [
  ['responde con el código 500', (route) => route.fulfill({ status: 500, body: 'Internal Server Error' })],
  ['falla por falta de conexión', (route) => route.abort('internetdisconnected')],
];

for (const [name, fail] of FAILURES) {
  test(`TC-RF03-04-012 - Informar un fallo al cargar el inventario: ${name}`, REGRESION,
    async ({ inventory, dashboardPage, page }) => {
      await inventory.login();
      await onInventory(page, fail);

      await dashboardPage.goto();

      await expect(dashboardPage.errorMessage).toHaveText(SERVER_FAILURE);
      await expect(page).toHaveURL(/\/dashboard$/);
    });
}

test('TC-RF03-04-013 - Cerrar la sesión cuando la API responde 401', REGRESION,
  async ({ inventory, dashboardPage, page }) => {
    await inventory.login();
    await onInventory(page, (route) => route.fulfill({ status: 401, json: { detail: 'No autenticado' } }));

    await dashboardPage.goto();

    await expect(page).toHaveURL(/\/login$/);
    await expectNoToken(page);
  });

for (const [count, visible] of [[1, false], [10, false], [11, true]] as const) {
  test(`TC-RF03-04-014 - Mostrar los controles de paginación solo con 2 o más páginas: ${count}`, REGRESION,
    async ({ inventory, dashboardPage }) => {
      await inventory.numbered(count);

      await inventory.open();

      await expect(dashboardPage.cards).toHaveCount(Math.min(count, 10));
      for (const control of [dashboardPage.previous, dashboardPage.next, dashboardPage.pageInfo]) {
        await expect(control).toBeVisible({ visible });
      }
      await expect(dashboardPage.pageSize).toBeVisible();
      await expect(dashboardPage.pageSize).toHaveValue('10');
    });
}

test('TC-RF03-04-015 - Avanzar a la última página', SMOKE,
  async ({ inventory, dashboardPage }) => {
    await inventory.numbered(11);
    await inventory.open();
    await expect(dashboardPage.pageInfo).toHaveText('Página 1 de 2');
    await expect(dashboardPage.previous).toBeDisabled();

    await dashboardPage.next.click();

    await expect(dashboardPage.cards).toHaveText(dashboardPage.cardNames(['Item 11']));
    await expect(dashboardPage.pageInfo).toHaveText('Página 2 de 2');
    await expect(dashboardPage.next).toBeDisabled();
    await expect(dashboardPage.previous).toBeEnabled();
  });

test('TC-RF03-04-016 - Retroceder a la primera página', REGRESION,
  async ({ inventory, dashboardPage }) => {
    await inventory.numbered(11);
    await inventory.open();
    await dashboardPage.next.click();
    await expect(dashboardPage.pageInfo).toHaveText('Página 2 de 2');

    await dashboardPage.previous.click();

    await expect(dashboardPage.cards).toHaveText(dashboardPage.cardNames(names(10)));
    await expect(dashboardPage.pageInfo).toHaveText('Página 1 de 2');
    await expect(dashboardPage.previous).toBeDisabled();
  });

test('TC-RF03-04-017 - Volver a la página 1 al cambiar el tamaño de página', REGRESION,
  async ({ inventory, dashboardPage }) => {
    await inventory.numbered(30);
    await inventory.open();
    await dashboardPage.next.click();
    await expect(dashboardPage.pageInfo).toHaveText('Página 2 de 3');

    await dashboardPage.pageSize.selectOption('25');

    await expect(dashboardPage.cards).toHaveText(dashboardPage.cardNames(names(25)));
    await expect(dashboardPage.pageInfo).toHaveText('Página 1 de 2');
  });
