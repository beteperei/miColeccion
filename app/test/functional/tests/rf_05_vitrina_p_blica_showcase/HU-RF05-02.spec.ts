import { expectNoToken, storedToken } from '../../fixtures/asserts';
import { expect, test } from '../../fixtures/inventory';
import { FAILURES } from '../../fixtures/network';
import { SETTINGS_URL, onSettingsPut, setShowQuantity } from '../../fixtures/showcase';
import { SERVER_FAILURE } from '../../data/items';

const SMOKE = { tag: ['@smoke'] };
const REGRESION = { tag: ['@regresion'] };
const SAVED = 'Configuración guardada';

test.beforeEach(async ({ inventory }) => {
  await inventory.add({ name: 'Goku', category: 'Figuras', price: '50.00', quantity: '4', isPublic: true });
});

test('TC-RF05-02-001 - Mostrar el interruptor activado por defecto junto al botón de la vitrina', SMOKE,
  async ({ inventory, page }) => {
    await inventory.open();

    const toggle = page.getByTestId('showcase-quantity-toggle');
    await expect(toggle).toBeChecked();
    await expect(page.getByTestId('btn-view-showcase')).toBeVisible();
    const [button, control] = await Promise.all([
      page.getByTestId('btn-view-showcase').boundingBox(),
      toggle.boundingBox(),
    ]);
    expect(control!.y - (button!.y + button!.height), 'el interruptor está pegado al botón').toBeLessThan(120);
  });

test('TC-RF05-02-002 - Desactivar la cantidad desde el interruptor', SMOKE,
  async ({ inventory, page }) => {
    await inventory.open();
    const toggle = page.getByTestId('showcase-quantity-toggle');
    await expect(toggle).toBeChecked();

    const request = page.waitForRequest((r) => SETTINGS_URL(new URL(r.url())) && r.method() === 'PUT');
    await toggle.click();

    expect((await request).postDataJSON()).toEqual({ show_quantity: false });
    await expect(page.getByTestId('showcase-settings-msg')).toHaveText(SAVED);
    await expect(toggle).not.toBeChecked();
  });

test('TC-RF05-02-003 - Reactivar la cantidad y conservar el valor al recargar', REGRESION,
  async ({ inventory, session, page }) => {
    await setShowQuantity(session.token, false);
    await inventory.open();
    const toggle = page.getByTestId('showcase-quantity-toggle');
    await expect(toggle).not.toBeChecked();

    await toggle.click();
    await expect(page.getByTestId('showcase-settings-msg')).toHaveText(SAVED);
    await page.reload();

    await expect(toggle).toBeChecked();
  });

for (const failure of FAILURES) {
  test(`TC-RF05-02-004 - Revertir el interruptor ante ${failure.name} al guardar`, REGRESION,
    async ({ inventory, page }) => {
      await inventory.open();
      const toggle = page.getByTestId('showcase-quantity-toggle');
      await expect(toggle).toBeChecked();
      await onSettingsPut(page, (route) => failure.name === 'sin conexión'
        ? route.abort('internetdisconnected')
        : route.fulfill({ status: 500, body: 'Internal Server Error' }));

      await toggle.click();

      await expect(page.getByTestId('showcase-settings-error-msg')).toHaveText(SERVER_FAILURE);
      await expect(toggle).toBeChecked();
    });
}

test('TC-RF05-02-005 - Cerrar la sesión cuando el cambio recibe 401', REGRESION,
  async ({ inventory, page }) => {
    await inventory.open();
    const toggle = page.getByTestId('showcase-quantity-toggle');
    await expect(toggle).toBeChecked();
    await onSettingsPut(page, (route) => route.fulfill({
      status: 401, contentType: 'application/json', body: JSON.stringify({ detail: 'No autenticado' }),
    }));

    await toggle.click();

    await expect(page).toHaveURL(/\/login$/);
    await expectNoToken(page);
    expect(await storedToken(page)).toBeNull();
  });

test('TC-RF05-02-006 - Ocultar la cantidad de todos los ítems en la vitrina tras desactivarla', SMOKE,
  async ({ inventory, page }) => {
    await inventory.add({ name: 'Vegeta', quantity: '2', isPublic: true });
    await inventory.add({ name: 'Trunks', quantity: '3', isPublic: true });
    await inventory.open();
    await page.getByTestId('showcase-quantity-toggle').click();
    await expect(page.getByTestId('showcase-settings-msg')).toHaveText(SAVED);
    await page.evaluate(() => localStorage.removeItem('access_token')); // visitante sin sesión

    await page.goto('/showcase/ana_01');

    await expect(page.getByTestId(/^showcase-item-card-\d+$/)).toHaveCount(3);
    await expect(page.getByTestId(/^showcase-item-quantity-/)).toHaveCount(0);
  });

test('TC-RF05-02-007 - Mostrar la cantidad en la vitrina con el interruptor activado', REGRESION,
  async ({ inventory, page }) => {
    await inventory.open();
    await expect(page.getByTestId('showcase-quantity-toggle')).toBeChecked();
    await page.evaluate(() => localStorage.removeItem('access_token'));

    await page.goto('/showcase/ana_01');

    await expect(page.getByTestId(/^showcase-item-quantity-/)).toHaveText('Cantidad: 4');
  });
