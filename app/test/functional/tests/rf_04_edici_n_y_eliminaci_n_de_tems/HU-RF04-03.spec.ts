import { storedToken } from '../../fixtures/asserts';
import { expect, test, type SavedItem } from '../../fixtures/inventory';
import { delayApi } from '../../fixtures/network';
import {
  BASE, CONFIRM_TEXT, FORBIDDEN, NOT_FOUND, deleteByApi, expireSession, isItemRequest, openDelete, openEdit,
  serverItem, serverItems, trackWrites,
} from '../../fixtures/rf04';
import { expiredToken } from '../../data/jwt';
import { file, GIF, MAX_BYTES, pngOfSize } from '../../data/images';
import { SERVER_FAILURE, fieldError } from '../../data/items';
import { isInventory } from '../../pages/DashboardPage';

const SMOKE = { tag: ['@smoke'] };
const REGRESION = { tag: ['@regresion'] };

let base: SavedItem;

/** Antecedentes: "ana_01" con el ítem base, sesión iniciada y /dashboard abierto. */
test.beforeEach(async ({ inventory, dashboardPage }) => {
  base = await inventory.add(BASE);
  await inventory.open();
  await expect(dashboardPage.card(base.id)).toBeVisible();
});

test('TC-RF04-03-001 - Mostrar el botón de edición en la tarjeta del ítem', SMOKE,
  async ({ dashboardPage }) => {
    await expect(dashboardPage.card(base.id).getByTestId(`btn-edit-item-${base.id}`)).toBeVisible();
  });

test('TC-RF04-03-002 - Abrir el formulario de edición con los datos actuales', SMOKE,
  async ({ page }) => {
    const modal = await openEdit(page, base.id);

    await expect(modal.dialog).toBeVisible();
    for (const control of [modal.name, modal.category, modal.description, modal.price, modal.quantity,
      modal.publicToggle, modal.image, modal.save, modal.cancel]) await expect(control).toBeVisible();
    await expect(modal.name).toHaveValue('Goku');
    expect(await modal.selectedCategoryText()).toBe('Figuras');
    await expect(modal.description).toHaveValue('Edición 1');
    await expect(modal.price).toHaveValue('50.00');
    await expect(modal.quantity).toHaveValue('2');
    await expect(modal.publicToggle).not.toBeChecked();
  });

test('TC-RF04-03-003 - Guardar una edición y recalcular las métricas', SMOKE,
  async ({ page, dashboardPage, session }) => {
    const modal = await openEdit(page, base.id);
    await expect(dashboardPage.totalItems).toHaveText('2');
    await expect(dashboardPage.totalInvestment).toHaveText('S/ 100.00');
    let navigations = 0;
    page.on('framenavigated', () => { navigations += 1; });

    await modal.quantity.fill('5');
    const [response] = await Promise.all([
      page.waitForResponse(isItemRequest('PUT', base.id)), modal.save.click(),
    ]);

    const headers = await response.request().allHeaders();
    expect(headers.authorization).toBe(`Bearer ${session.token}`);
    expect(response.status()).toBe(200);
    await expect(modal.dialog).toBeHidden();
    await expect(modal.success).toHaveText('Ítem guardado');
    await expect(dashboardPage.card(base.id)).toContainText('Cantidad: 5');
    await expect(dashboardPage.totalItems).toHaveText('5');
    await expect(dashboardPage.totalInvestment).toHaveText('S/ 250.00');
    expect(navigations, 'la página no se recarga').toBe(0);
  });

test('TC-RF04-03-004 - Conservar la foto cuando no se elige imagen nueva', REGRESION,
  async ({ page, dashboardPage, session }) => {
    const modal = await openEdit(page, base.id);
    const before = base.image_url;

    await modal.name.fill('Goku SSJ');
    const [response] = await Promise.all([
      page.waitForResponse(isItemRequest('PUT', base.id)), modal.save.click(),
    ]);

    expect(response.request().postDataBuffer()?.toString('latin1') ?? '').not.toContain('name="image"');
    await expect(dashboardPage.card(base.id)).toContainText('Goku SSJ');
    expect((await serverItem(session, base.id))!.image_url).toBe(before);
  });

test('TC-RF04-03-005 - Reemplazar la foto del ítem por una imagen válida', REGRESION,
  async ({ page, session }) => {
    const modal = await openEdit(page, base.id);

    await modal.image.setInputFiles(file('nueva.png', pngOfSize(MAX_BYTES), 'image/png'));
    const [response] = await Promise.all([
      page.waitForResponse(isItemRequest('PUT', base.id)), modal.save.click(),
    ]);

    expect(response.status()).toBe(200);
    const after = (await serverItem(session, base.id))!.image_url;
    expect(after).not.toBe(base.image_url);
    expect(after).toMatch(/^\/static\/[0-9a-f-]{32,36}\.png$/i);
  });

for (const [initial, label] of [[false, 'Público'], [true, 'Privado']] as const) {
  test(`TC-RF04-03-006 - Cambiar la privacidad del ítem a ${initial ? 'privado' : 'público'} (is_public ${initial})`,
    REGRESION, async ({ page, inventory, dashboardPage }) => {
      const other = await inventory.add({ ...BASE, name: 'Otro', isPublic: initial, image: undefined });
      await page.reload();
      const modal = await openEdit(page, other.id);

      await modal.publicToggle.setChecked(!initial);
      await Promise.all([page.waitForResponse(isItemRequest('PUT', other.id)), modal.save.click()]);

      await expect(dashboardPage.card(other.id)).toContainText(label);
    });
}

for (const [name, content, message] of [
  ['foto.gif', GIF, 'Formato de imagen no soportado'],
  ['foto.PNG', pngOfSize(MAX_BYTES + 1), 'La imagen supera el máximo de 5 MB'],
] as const) {
  test(`TC-RF04-03-007 - Descartar al instante el archivo ${name} (${message})`, REGRESION,
    async ({ page }) => {
      const writes = trackWrites(page);
      const modal = await openEdit(page, base.id);

      await modal.image.setInputFiles(file(name, Buffer.from(content), name.endsWith('gif') ? 'image/gif' : 'image/png'));

      await expect(modal.error).toHaveText(message);
      expect(await modal.selectedFiles()).toBe(0);
      expect(writes()).toHaveLength(0);
    });
}

const INVALID = [
  ['item-price-input', '-1', 'precio'], ['item-name-input', 'a', 'nombre'],
  ['item-quantity-input', '10000', 'cantidad'], ['item-quantity-input', '-1', 'cantidad'],
  ['item-quantity-input', '1.5', 'cantidad'], ['item-quantity-input', '', 'cantidad'],
] as const;
for (const [testid, value, campo] of INVALID) {
  test(`TC-RF04-03-008 - Mostrar el error de validación del campo ${campo} (${testid} "${value}")`, REGRESION,
    async ({ page, session }) => {
      const modal = await openEdit(page, base.id);
      const field = page.getByTestId(testid);

      await field.fill(value);
      const [response] = await Promise.all([
        page.waitForResponse(isItemRequest('PUT', base.id)), modal.save.click(),
      ]);

      expect(response.status()).toBe(422);
      await expect(modal.error).toHaveText(fieldError(campo));
      await expect(modal.dialog).toBeVisible();
      await expect(field).toHaveValue(value);
      const stored = (await serverItem(session, base.id))!;
      expect([stored.name, stored.quantity, stored.cost_price]).toEqual(['Goku', 2, 50]);
    });
}

for (const quantity of ['1', '9999']) {
  test(`TC-RF04-03-009 - Guardar la cantidad límite ${quantity}`, REGRESION,
    async ({ page, dashboardPage }) => {
      const modal = await openEdit(page, base.id);

      await modal.quantity.fill(quantity);
      const [response] = await Promise.all([
        page.waitForResponse(isItemRequest('PUT', base.id)), modal.save.click(),
      ]);

      expect(response.status()).toBe(200);
      await expect(dashboardPage.card(base.id)).toContainText(`Cantidad: ${quantity}`);
    });
}

test('TC-RF04-03-010 - Pedir confirmación de borrado al guardar cantidad 0', SMOKE,
  async ({ page }) => {
    const writes = trackWrites(page);
    const modal = await openEdit(page, base.id);

    await modal.quantity.fill('0');
    await modal.save.click();

    const dialog = page.getByTestId('confirm-delete-modal');
    await expect(dialog).toBeVisible();
    await expect(dialog).toContainText(CONFIRM_TEXT);
    expect(writes()).toHaveLength(0);
  });

test('TC-RF04-03-011 - Eliminar el ítem al confirmar la cantidad 0', SMOKE,
  async ({ page, dashboardPage, session }) => {
    const writes = trackWrites(page);
    const modal = await openEdit(page, base.id);
    await modal.quantity.fill('0');
    await modal.save.click();
    await expect(page.getByTestId('confirm-delete-modal')).toBeVisible();

    await page.getByTestId('btn-confirm-delete').click();

    await expect(dashboardPage.card(base.id)).toBeHidden();
    expect(writes().map((r) => `${r.method()} ${new URL(r.url()).pathname}`)).toEqual([`DELETE /api/items/${base.id}`]);
    expect((await serverItems(session)).items.map((i) => i.id)).not.toContain(base.id);
  });

test('TC-RF04-03-012 - Cancelar el borrado por cantidad 0 sin cambiar el ítem', SMOKE,
  async ({ page, session }) => {
    const modal = await openEdit(page, base.id);
    await modal.quantity.fill('0');
    await modal.save.click();
    await expect(page.getByTestId('confirm-delete-modal')).toBeVisible();
    const writes = trackWrites(page);

    await page.getByTestId('btn-cancel-delete').click();

    await expect(page.getByTestId('confirm-delete-modal')).toBeHidden();
    expect(writes()).toHaveLength(0);
    await expect(modal.dialog).toBeVisible();
    await expect(modal.quantity).toHaveValue('0');
    const stored = (await serverItem(session, base.id))!;
    expect([stored.name, stored.quantity, stored.cost_price]).toEqual(['Goku', 2, 50]);
  });

test('TC-RF04-03-013 - Cancelar la edición sin guardar', REGRESION,
  async ({ page, dashboardPage }) => {
    const writes = trackWrites(page);
    const modal = await openEdit(page, base.id);
    await modal.name.fill('Otro nombre');

    await modal.cancel.click();

    await expect(modal.dialog).toBeHidden();
    expect(writes()).toHaveLength(0);
    await expect(dashboardPage.card(base.id)).toContainText('Goku');
    await expect(dashboardPage.card(base.id)).not.toContainText('Otro nombre');
  });

test('TC-RF04-03-014 - Enviar una sola solicitud ante un doble clic en guardar', REGRESION,
  async ({ page }) => {
    const modal = await openEdit(page, base.id);
    await modal.quantity.fill('5');
    await delayApi(page, 3000);
    const writes = trackWrites(page);

    await modal.save.dblclick();

    await expect(modal.save).toBeDisabled();
    await expect(modal.dialog).toBeHidden({ timeout: 15_000 });
    expect(writes().filter((r) => r.method() === 'PUT')).toHaveLength(1);
  });

test('TC-RF04-03-015 - Redirigir a /login cuando el token venció al guardar', REGRESION,
  async ({ page }) => {
    const modal = await openEdit(page, base.id);
    await expireSession(page, expiredToken());

    const [response] = await Promise.all([
      page.waitForResponse(isItemRequest('PUT', base.id)), modal.save.click(),
    ]);

    expect(response.status()).toBe(401);
    await expect.poll(() => storedToken(page)).toBeNull();
    await expect(page).toHaveURL(/\/login$/);
  });

for (const [falla, apply] of [
  ['una respuesta 500', (route: import('@playwright/test').Route) => route.fulfill({ status: 500, body: 'Internal Server Error' })],
  ['la ausencia de conexión', (route: import('@playwright/test').Route) => route.abort('internetdisconnected')],
] as const) {
  test(`TC-RF04-03-016 - Mostrar el error genérico ante ${falla} al guardar`, REGRESION,
    async ({ page }) => {
      const modal = await openEdit(page, base.id);
      await modal.name.fill('Goku SSJ');
      await page.route((url) => url.pathname === `/api/items/${base.id}`,
        (route) => (route.request().method() === 'PUT' ? apply(route) : route.fallback()));

      await modal.save.click();

      await expect(modal.error).toHaveText(SERVER_FAILURE);
      await expect(modal.dialog).toBeVisible();
      await expect(modal.name).toHaveValue('Goku SSJ');
    });
}

test('TC-RF04-03-017 - Conservar búsqueda, categoría, tamaño y página tras editar', REGRESION,
  async ({ page, inventory, dashboardPage, session }) => {
    await inventory.numbered(12, {}, 'Goku');
    await page.reload();
    await dashboardPage.search('goku');
    await dashboardPage.selectCategory('Figuras');
    await dashboardPage.pageSize.selectOption('5');
    await expect(dashboardPage.pageInfo).toHaveText(/Página 1 de 3/);
    await dashboardPage.next.click();
    await expect(dashboardPage.pageInfo).toHaveText(/Página 2 de 3/);
    const id = (await dashboardPage.cards.first().getAttribute('data-testid'))!.replace('private-item-card-', '');
    const modal = await openEdit(page, Number(id));

    await modal.description.fill('Nueva');
    await Promise.all([page.waitForResponse(isItemRequest('PUT', Number(id))), modal.save.click()]);

    await expect(modal.dialog).toBeHidden();
    await expect(dashboardPage.searchInput).toHaveValue('goku');
    expect(await dashboardPage.categorySelect.evaluate((s: HTMLSelectElement) => s.options[s.selectedIndex].text)).toBe('Figuras');
    await expect(dashboardPage.pageSize).toHaveValue('5');
    await expect(dashboardPage.pageInfo).toHaveText(/Página 2 de 3/);
    expect((await serverItem(session, Number(id)))!.description).toBe('Nueva');
  });

for (const codigo of [404, 403] as const) {
  test(`TC-RF04-03-018 - Mostrar el detail recibido cuando la API responde ${codigo} al guardar`, REGRESION,
    async ({ page, dashboardPage, session }) => {
      const modal = await openEdit(page, base.id);
      if (codigo === 404) await deleteByApi(session, base.id);
      else {
        await page.route((url) => url.pathname === `/api/items/${base.id}`, (route) =>
          (route.request().method() === 'PUT'
            ? route.fulfill({ status: 403, contentType: 'application/json', body: JSON.stringify({ detail: FORBIDDEN }) })
            : route.fallback()));
      }
      const reload = page.waitForResponse(isInventory());

      await modal.save.click();

      await expect(modal.error).toHaveText(codigo === 404 ? NOT_FOUND : FORBIDDEN);
      await expect(modal.dialog).toBeVisible();
      await reload;
      if (codigo === 404) {
        await expect(dashboardPage.totalItems).toHaveText('0');
        await expect(dashboardPage.card(base.id)).toBeHidden();
      }
    });
}
