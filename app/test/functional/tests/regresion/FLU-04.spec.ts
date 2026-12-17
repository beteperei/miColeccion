import { expect, test } from '../../fixtures/inventory';
import {
  SHOWCASE_CARDS, createItemUi, deleteItemUi, desktopTags, editItemUi, showcaseCard, smokeTags, visitor,
} from '../../fixtures/regresion';

// FLU-04: publicar un ítem y verlo en la vitrina sin precio; ocultarlo o eliminarlo lo retira (RF-02, RF-03, RF-04, RF-05)

const goku = { name: 'Goku', category: 'Figuras', description: 'Edición limitada', price: '50.00', quantity: '4', isPublic: true };

test('TC-REG-FLU04-001 - Un ítem público aparece en la vitrina sin precio y uno privado no aparece',
  { tag: smokeTags('FLU-04', 'alto', ['@RF-02', '@RF-03', '@RF-05']) },
  async ({ browser, page, itemModal, dashboardPage }) => {
    let publicItem!: { id: number };
    let privateItem!: { id: number };
    await test.step('Crear ítem público y privado', async () => {
      publicItem = await createItemUi(page, goku);
      privateItem = await createItemUi(page, { name: 'Secreto', category: 'Figuras', price: '99.00', isPublic: false });
    });
    await test.step('Ir a la vitrina desde el dashboard', async () => {
      await dashboardPage.showcase.click();
      await expect(page).toHaveURL(/\/showcase\/ana_01$/);
    });
    const guest = await visitor(browser, page);
    try {
      await test.step('Verificar vitrina como visitante sin sesión', async () => {
        await guest.page.goto('/showcase/ana_01');
        await expect(guest.page).toHaveURL(/\/showcase\/ana_01$/);
        await expect(guest.page.getByTestId('showcase-header-username')).toHaveText('ana_01');
        const id = publicItem.id;
        await expect(showcaseCard(guest.page, id).getByTestId(`showcase-item-image-${id}`)).toBeVisible();
        await expect(guest.page.getByTestId(`showcase-item-name-${id}`)).toHaveText('Goku');
        await expect(guest.page.getByTestId(`showcase-item-category-${id}`)).toHaveText('Figuras');
        await expect(guest.page.getByTestId(`showcase-item-description-${id}`)).toHaveText('Edición limitada');
        await expect(guest.page.getByTestId(`showcase-item-quantity-${id}`)).toHaveText('Cantidad: 4');
        await expect(showcaseCard(guest.page, privateItem.id)).toHaveCount(0);
        const html = await guest.page.content();
        expect(html).not.toContain('50.00');
        expect(html).not.toContain('99.00');
        expect(html).not.toContain('cost_price');
      });
    } finally {
      await guest.close();
    }
    void itemModal;
  });

test('TC-REG-FLU04-002 - Desactivar la cantidad en el dashboard la oculta en la vitrina y reactivarla la muestra',
  { tag: desktopTags('FLU-04', 'medio', ['@RF-03', '@RF-05']) },
  async ({ browser, page, inventory }) => {
    const saved = await inventory.add(goku);
    await inventory.open();
    const toggle = page.getByTestId('showcase-quantity-toggle');
    const message = page.getByTestId('showcase-settings-msg');
    const settingsPut = (r: { url(): string; request(): { method(): string } }) =>
      new URL(r.url()).pathname === '/api/me/showcase-settings' && r.request().method() === 'PUT';
    const guest = await visitor(browser, page);
    try {
      await test.step('Desactivar la cantidad', async () => {
        await expect(toggle).toBeChecked();
        await Promise.all([page.waitForResponse(settingsPut), toggle.click()]);
        await expect(message).toHaveText('Configuración guardada');
        await expect(toggle).not.toBeChecked();
      });
      await test.step('Vitrina sin cantidad', async () => {
        await guest.page.goto('/showcase/ana_01');
        await expect(showcaseCard(guest.page, saved.id)).toBeVisible();
        await expect(guest.page.getByTestId(`showcase-item-quantity-${saved.id}`)).toHaveCount(0);
      });
      await test.step('Reactivar la cantidad', async () => {
        await Promise.all([page.waitForResponse(settingsPut), toggle.click()]);
        await expect(toggle).toBeChecked();
      });
      await test.step('Vitrina con cantidad', async () => {
        await guest.page.reload();
        await expect(guest.page.getByTestId(`showcase-item-quantity-${saved.id}`)).toHaveText('Cantidad: 4');
      });
    } finally {
      await guest.close();
    }
  });

test('TC-REG-FLU04-003 - Cambiar un ítem entre privado y público lo agrega y lo retira de la vitrina',
  { tag: desktopTags('FLU-04', 'alto', ['@RF-03', '@RF-04', '@RF-05']) },
  async ({ browser, page, inventory, dashboardPage }) => {
    const saved = await inventory.add({ ...goku, isPublic: false });
    await inventory.open();
    const guest = await visitor(browser, page);
    try {
      await test.step('Publicar el ítem', async () => {
        await editItemUi(page, saved.id, { isPublic: true });
        await expect(dashboardPage.card(saved.id)).toContainText('Público');
      });
      await test.step('Verificar vitrina con el ítem', async () => {
        await guest.page.goto('/showcase/ana_01');
        await expect(showcaseCard(guest.page, saved.id)).toBeVisible();
      });
      await test.step('Volver el ítem privado', async () => {
        await editItemUi(page, saved.id, { isPublic: false });
        await expect(dashboardPage.card(saved.id)).toContainText('Privado');
      });
      await test.step('Verificar vitrina vacía', async () => {
        await guest.page.reload();
        await expect(guest.page.getByTestId('showcase-empty-state'))
          .toHaveText('Este coleccionista aún no tiene ítems públicos');
        await expect(showcaseCard(guest.page, saved.id)).toHaveCount(0);
      });
    } finally {
      await guest.close();
    }
  });

test('TC-REG-FLU04-004 - Eliminar un ítem público lo retira de la vitrina',
  { tag: desktopTags('FLU-04', 'alto', ['@RF-03', '@RF-04', '@RF-05']) },
  async ({ browser, page, inventory }) => {
    const first = await inventory.add(goku);
    const second = await inventory.add({ ...goku, name: 'Vegeta' });
    await inventory.open();
    const guest = await visitor(browser, page);
    try {
      await test.step('Eliminar Goku', async () => {
        await deleteItemUi(page, first.id);
      });
      await test.step('Verificar vitrina con un ítem', async () => {
        await guest.page.goto('/showcase/ana_01');
        await expect(guest.page.getByTestId(SHOWCASE_CARDS)).toHaveCount(1);
        await expect(showcaseCard(guest.page, second.id)).toBeVisible();
      });
      await test.step('Eliminar Vegeta', async () => {
        await deleteItemUi(page, second.id);
      });
      await test.step('Verificar vitrina vacía', async () => {
        await guest.page.reload();
        await expect(guest.page.getByTestId('showcase-empty-state'))
          .toHaveText('Este coleccionista aún no tiene ítems públicos');
      });
    } finally {
      await guest.close();
    }
  });

for (const [route, expected] of [
  ['ANA_01', 'ana_01'], ['no_existe', 'Vitrina no encontrada'],
] as const) {
  test(`TC-REG-FLU04-005 - La vitrina distingue usuarios inexistentes y normaliza mayúsculas en la URL (/showcase/${route})`,
    { tag: desktopTags('FLU-04', 'medio', ['@RF-01', '@RF-05']) },
    async ({ page, inventory }) => {
      await inventory.add(goku);
      await test.step('Abrir la vitrina sin sesión', async () => {
        await page.goto(`/showcase/${route}`);
      });
      await test.step('Verificar resultado', async () => {
        if (route === 'no_existe') await expect(page.getByTestId('showcase-not-found')).toHaveText(expected);
        else await expect(page.getByTestId('showcase-header-username')).toHaveText(expected);
      });
    });
}
