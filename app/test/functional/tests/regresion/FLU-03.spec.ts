import { expect, test } from '../../fixtures/inventory';
import { deleteItemUi, desktopTags, editItemUi } from '../../fixtures/regresion';
import { BASE, CONFIRM_TEXT, isItemRequest, openDelete, openEdit, serverItem, trackWrites } from '../../fixtures/rf04';

// FLU-03: editar y eliminar un ítem con métricas y listado actualizados (RF-03, RF-04)
const TAGS = (risk: 'alto' | 'medio') => desktopTags('FLU-03', risk, ['@RF-03', '@RF-04']);

test('TC-REG-FLU03-001 - Editar la cantidad de un ítem y luego eliminarlo actualiza tarjeta y métricas',
  { tag: TAGS('alto') },
  async ({ page, inventory, dashboardPage, session }) => {
    const goku = await inventory.add(BASE);
    await inventory.open();
    await expect(dashboardPage.card(goku.id)).toBeVisible();

    await test.step('Editar nombre y cantidad', async () => {
      await editItemUi(page, goku.id, { name: 'Goku SSJ', quantity: '5' });
      await expect(dashboardPage.card(goku.id)).toContainText('Goku SSJ');
      await expect(dashboardPage.card(goku.id)).toContainText('Cantidad: 5');
      expect((await serverItem(session, goku.id))!.image_url).toBe(goku.image_url);
      await expect(dashboardPage.totalItems).toHaveText('5');
      await expect(dashboardPage.totalInvestment).toHaveText('S/ 250.00');
    });
    await test.step('Eliminar con confirmación', async () => {
      await deleteItemUi(page, goku.id);
      await expect(dashboardPage.card(goku.id)).toHaveCount(0);
      await expect(dashboardPage.emptyState).toHaveText('Aún no tienes ítems');
    });
    await test.step('Verificar métricas', async () => {
      await expect(dashboardPage.totalItems).toHaveText('0');
      await expect(dashboardPage.totalInvestment).toHaveText('S/ 0.00');
    });
  });

test('TC-REG-FLU03-002 - Cancelar la eliminación conserva el ítem y las métricas',
  { tag: TAGS('alto') },
  async ({ page, inventory, dashboardPage }) => {
    const goku = await inventory.add(BASE);
    await inventory.open();
    const writes = trackWrites(page);

    await test.step('Abrir y cancelar la confirmación', async () => {
      const dialog = await openDelete(page, goku.id);
      await expect(dialog).toContainText(CONFIRM_TEXT);
      await page.getByTestId('btn-cancel-delete').click();
      await expect(dialog).toBeHidden();
      expect(writes()).toHaveLength(0);
    });
    await test.step('Verificar dashboard antes y después de recargar', async () => {
      await expect(dashboardPage.card(goku.id)).toBeVisible();
      await page.reload();
      await expect(dashboardPage.card(goku.id)).toBeVisible();
      await expect(dashboardPage.totalItems).toHaveText('2');
      await expect(dashboardPage.totalInvestment).toHaveText('S/ 100.00');
    });
  });

test('TC-REG-FLU03-003 - Guardar cantidad 0 pide confirmación; cancelar conserva el ítem y confirmar lo elimina',
  { tag: TAGS('alto') },
  async ({ page, inventory, dashboardPage, session }) => {
    const goku = await inventory.add(BASE);
    await inventory.open();
    const writes = trackWrites(page);
    const modal = await openEdit(page, goku.id);
    const confirm = page.getByTestId('confirm-delete-modal');

    await test.step('Guardar cantidad 0', async () => {
      await modal.quantity.fill('0');
      await modal.save.click();
      await expect(confirm).toContainText(CONFIRM_TEXT);
      expect(writes()).toHaveLength(0);
    });
    await test.step('Cancelar el borrado', async () => {
      await page.getByTestId('btn-cancel-delete').click();
      await expect(confirm).toBeHidden();
      await expect(modal.dialog).toBeVisible();
      await expect(modal.quantity).toHaveValue('0');
      const stored = (await serverItem(session, goku.id))!;
      expect(stored.quantity).toBe(2);
      expect(stored.cost_price).toBe(50);
    });
    await test.step('Confirmar el borrado', async () => {
      await modal.save.click();
      await expect(confirm).toBeVisible();
      const [response] = await Promise.all([
        page.waitForResponse(isItemRequest('DELETE', goku.id)), page.getByTestId('btn-confirm-delete').click(),
      ]);
      expect(response.status()).toBe(204);
      expect(writes().map((r) => r.method())).toEqual(['DELETE']);
    });
    await test.step('Verificar dashboard', async () => {
      await expect(dashboardPage.card(goku.id)).toHaveCount(0);
      await expect(dashboardPage.emptyState).toHaveText('Aún no tienes ítems');
      await expect(dashboardPage.totalItems).toHaveText('0');
      await expect(dashboardPage.totalInvestment).toHaveText('S/ 0.00');
    });
  });

test('TC-REG-FLU03-004 - Editar con un filtro de categoría activo conserva el filtro y recalcula las métricas',
  { tag: TAGS('medio') },
  async ({ page, inventory, dashboardPage }) => {
    await inventory.add(BASE);
    const vegeta = await inventory.add({ name: 'Vegeta', category: 'Cartas', price: '10.00', quantity: '1' });
    await inventory.open();

    await test.step('Filtrar por Cartas', async () => {
      await dashboardPage.selectCategory('Cartas');
      await expect(dashboardPage.cards).toHaveCount(1);
    });
    await test.step('Editar Vegeta', async () => {
      await editItemUi(page, vegeta.id, { quantity: '4' });
    });
    await test.step('Verificar filtro, tarjeta y métricas', async () => {
      await expect(dashboardPage.categorySelect).toHaveValue('Cartas');
      await expect(dashboardPage.cards).toHaveCount(1);
      await expect(dashboardPage.card(vegeta.id)).toContainText('Cantidad: 4');
      await expect(dashboardPage.totalItems).toHaveText('6');
      await expect(dashboardPage.totalInvestment).toHaveText('S/ 140.00');
    });
  });

test('TC-REG-FLU03-005 - Eliminar el único ítem de la página 2 vuelve a la página 1',
  { tag: TAGS('medio') },
  async ({ page, inventory, dashboardPage }) => {
    const items = await inventory.numbered(11);
    await inventory.open();
    const last = items[10];

    await test.step('Ir a la página 2', async () => {
      await dashboardPage.next.click();
      await expect(dashboardPage.pageInfo).toHaveText('Página 2 de 2');
      await expect(dashboardPage.cards).toHaveCount(1);
      await expect(dashboardPage.card(last.id)).toBeVisible();
    });
    await test.step('Eliminar el ítem', async () => {
      await deleteItemUi(page, last.id);
    });
    await test.step('Verificar página 1 y métricas', async () => {
      await expect(dashboardPage.cards).toHaveCount(10);
      await expect(dashboardPage.card(last.id)).toHaveCount(0);
      await expect(dashboardPage.pageInfo).toHaveCount(0);
      await expect(dashboardPage.previous).toHaveCount(0);
      await expect(dashboardPage.next).toHaveCount(0);
      await expect(dashboardPage.totalItems).toHaveText('10');
    });
  });
