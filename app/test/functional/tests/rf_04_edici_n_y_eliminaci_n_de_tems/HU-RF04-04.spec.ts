import { storedToken } from '../../fixtures/asserts';
import { expect, test, type SavedItem } from '../../fixtures/inventory';
import {
  BASE, CONFIRM_TEXT, FORBIDDEN, NOT_FOUND, deleteByApi, expireSession, isItemRequest, openDelete, serverItem,
  serverItems, trackWrites,
} from '../../fixtures/rf04';
import { expiredToken } from '../../data/jwt';
import { SERVER_FAILURE } from '../../data/items';
import { isInventory } from '../../pages/DashboardPage';

const SMOKE = { tag: ['@smoke'] };
const REGRESION = { tag: ['@regresion'] };

let base: SavedItem;

/** Antecedentes: "ana_01" con el ítem base (50.00, cantidad 2), sesión iniciada y /dashboard abierto. */
test.beforeEach(async ({ inventory, dashboardPage }) => {
  base = await inventory.add(BASE);
  await inventory.open();
  await expect(dashboardPage.card(base.id)).toBeVisible();
});

test('TC-RF04-04-001 - Mostrar el botón de eliminar en la tarjeta del ítem', SMOKE,
  async ({ dashboardPage }) => {
    await expect(dashboardPage.card(base.id).getByTestId(`btn-delete-item-${base.id}`)).toBeVisible();
  });

test('TC-RF04-04-002 - Abrir el modal de confirmación sin borrar todavía', SMOKE,
  async ({ page, dashboardPage }) => {
    await expect(page.getByTestId('confirm-delete-modal')).toBeHidden();
    const writes = trackWrites(page);

    const dialog = await openDelete(page, base.id);

    await expect(dialog).toContainText(CONFIRM_TEXT);
    await expect(page.getByTestId('btn-confirm-delete')).toBeVisible();
    await expect(page.getByTestId('btn-cancel-delete')).toBeVisible();
    expect(writes()).toHaveLength(0);
    await expect(dashboardPage.card(base.id)).toBeVisible();
  });

test('TC-RF04-04-003 - Eliminar el ítem al confirmar y actualizar las métricas', SMOKE,
  async ({ page, inventory, dashboardPage, session }) => {
    await inventory.add({ name: 'Otro', price: '10.00', quantity: '1' });
    await page.reload();
    const dialog = await openDelete(page, base.id);
    let navigations = 0;
    page.on('framenavigated', () => { navigations += 1; });

    const [response] = await Promise.all([
      page.waitForResponse(isItemRequest('DELETE', base.id)), page.getByTestId('btn-confirm-delete').click(),
    ]);

    expect((await response.request().allHeaders()).authorization).toBe(`Bearer ${session.token}`);
    expect(response.status()).toBe(204);
    await expect(dialog).toBeHidden();
    await expect(dashboardPage.card(base.id)).toBeHidden();
    await expect(dashboardPage.totalItems).toHaveText('1');
    await expect(dashboardPage.totalInvestment).toHaveText('S/ 10.00');
    expect(navigations, 'la página no se recarga').toBe(0);
  });

test('TC-RF04-04-004 - Cancelar la eliminación conserva el ítem', SMOKE,
  async ({ page, dashboardPage, session }) => {
    const dialog = await openDelete(page, base.id);
    const writes = trackWrites(page);

    await page.getByTestId('btn-cancel-delete').click();

    await expect(dialog).toBeHidden();
    expect(writes()).toHaveLength(0);
    await expect(dashboardPage.card(base.id)).toBeVisible();
    expect(await serverItem(session, base.id)).toBeDefined();
  });

test('TC-RF04-04-005 - Mostrar el estado vacío al eliminar el último ítem', REGRESION,
  async ({ page, dashboardPage }) => {
    await openDelete(page, base.id);

    await page.getByTestId('btn-confirm-delete').click();

    await expect(dashboardPage.emptyState).toContainText('Aún no tienes ítems');
    await expect(dashboardPage.totalItems).toHaveText('0');
    await expect(dashboardPage.totalInvestment).toHaveText('S/ 0.00');
  });

test('TC-RF04-04-006 - Redirigir a /login cuando el token venció al eliminar', REGRESION,
  async ({ page }) => {
    await openDelete(page, base.id);
    await expireSession(page, expiredToken());

    const [response] = await Promise.all([
      page.waitForResponse(isItemRequest('DELETE', base.id)), page.getByTestId('btn-confirm-delete').click(),
    ]);

    expect(response.status()).toBe(401);
    await expect.poll(() => storedToken(page)).toBeNull();
    await expect(page).toHaveURL(/\/login$/);
  });

for (const [falla, apply] of [
  ['una respuesta 500', (route: import('@playwright/test').Route) => route.fulfill({ status: 500, body: 'Internal Server Error' })],
  ['la ausencia de conexión', (route: import('@playwright/test').Route) => route.abort('internetdisconnected')],
] as const) {
  test(`TC-RF04-04-007 - Conservar el ítem ante ${falla} al eliminar`, REGRESION,
    async ({ page, dashboardPage }) => {
      const dialog = await openDelete(page, base.id);
      await page.route((url) => url.pathname === `/api/items/${base.id}`,
        (route) => (route.request().method() === 'DELETE' ? apply(route) : route.fallback()));

      await page.getByTestId('btn-confirm-delete').click();

      await expect(dashboardPage.errorMessage).toHaveText(SERVER_FAILURE);
      await expect(dialog).toBeHidden();
      await expect(dashboardPage.card(base.id)).toBeVisible();
    });
}

test('TC-RF04-04-008 - Retroceder a la página anterior al vaciar la última página', REGRESION,
  async ({ page, inventory, dashboardPage }) => {
    await inventory.numbered(5, {}, 'Extra'); // junto al ítem base: 6 en total
    await page.reload();
    await dashboardPage.pageSize.selectOption('5');
    await dashboardPage.next.click();
    await expect(dashboardPage.pageInfo).toHaveText(/Página 2 de 2/);
    await expect(dashboardPage.cards).toHaveCount(1);
    const id = Number((await dashboardPage.cards.first().getAttribute('data-testid'))!.replace('private-item-card-', ''));
    await openDelete(page, id);

    await page.getByTestId('btn-confirm-delete').click();

    await expect(dashboardPage.cards).toHaveCount(5);
    await expect(dashboardPage.pageInfo).toBeHidden();
    await expect(dashboardPage.next).toBeHidden();
  });

for (const codigo of [404, 403] as const) {
  test(`TC-RF04-04-009 - Mostrar el detail recibido cuando la API responde ${codigo} al eliminar`, REGRESION,
    async ({ page, dashboardPage, session }) => {
      const dialog = await openDelete(page, base.id);
      if (codigo === 404) await deleteByApi(session, base.id);
      else {
        await page.route((url) => url.pathname === `/api/items/${base.id}`, (route) =>
          (route.request().method() === 'DELETE'
            ? route.fulfill({ status: 403, contentType: 'application/json', body: JSON.stringify({ detail: FORBIDDEN }) })
            : route.fallback()));
      }
      const reload = page.waitForResponse(isInventory());

      await page.getByTestId('btn-confirm-delete').click();

      await expect(dashboardPage.errorMessage).toHaveText(codigo === 404 ? NOT_FOUND : FORBIDDEN);
      await expect(dialog).toBeHidden();
      await reload;
    });
}

async function filtered(page: import('@playwright/test').Page, inventory: any, dashboardPage: any, goToPage: number) {
  await inventory.numbered(12, {}, 'Goku');
  await page.reload();
  await dashboardPage.search('goku');
  await dashboardPage.selectCategory('Figuras');
  await dashboardPage.pageSize.selectOption('5');
  for (let p = 1; p < goToPage; p += 1) await dashboardPage.next.click();
  await expect(dashboardPage.pageInfo).toHaveText(new RegExp(`Página ${goToPage} de 3`));
  return Number((await dashboardPage.cards.first().getAttribute('data-testid'))!.replace('private-item-card-', ''));
}

async function expectFiltersKept(dashboardPage: any, page: number) {
  await expect(dashboardPage.searchInput).toHaveValue('goku');
  expect(await dashboardPage.categorySelect.evaluate((s: HTMLSelectElement) => s.options[s.selectedIndex].text)).toBe('Figuras');
  await expect(dashboardPage.pageSize).toHaveValue('5');
  await expect(dashboardPage.pageInfo).toHaveText(new RegExp(`Página ${page} de 3`));
}

test('TC-RF04-04-010 - Conservar búsqueda, categoría y tamaño tras eliminar', REGRESION,
  async ({ page, inventory, dashboardPage, session }) => {
    const id = await filtered(page, inventory, dashboardPage, 1);
    await openDelete(page, id);

    await page.getByTestId('btn-confirm-delete').click();

    await expect(dashboardPage.card(id)).toBeHidden();
    await expectFiltersKept(dashboardPage, 1);
    const { metrics } = await serverItems(session);
    expect(metrics.total_items).toBeLessThan(14); // 14 antes (base x2 + 12), sin el eliminado
    await expect(dashboardPage.totalItems).toHaveText(String(metrics.total_items));
  });

// Variante de TC-RF04-04-010 (CA-10): la página activa se conserva mientras siga existiendo.
test('TC-RF04-04-010 - Conservar la página 2 tras eliminar (variante de página activa)', REGRESION,
  async ({ page, inventory, dashboardPage }) => {
    const id = await filtered(page, inventory, dashboardPage, 2);
    await openDelete(page, id);

    await page.getByTestId('btn-confirm-delete').click();

    await expect(dashboardPage.card(id)).toBeHidden();
    await expectFiltersKept(dashboardPage, 2);
  });
