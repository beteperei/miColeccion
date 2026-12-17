import { expectNoToken } from '../../fixtures/asserts';
import { expect, test } from '../../fixtures/inventory';
import {
  createItemUi, deleteItemUi, editItemUi, showcaseCard, smokeTags, uiLogout, visitor,
} from '../../fixtures/regresion';
import { file, png } from '../../data/images';
import { ANA } from '../../data/users';

// FLU-06: ciclo de vida completo del coleccionista (RF-01 a RF-05)

test('TC-REG-FLU06-001 - Registro, creación, edición, publicación, eliminación y cierre de sesión',
  { tag: smokeTags('FLU-06', 'medio', ['@RF-01', '@RF-02', '@RF-03', '@RF-04', '@RF-05']) },
  async ({ browser, page, registerPage, dashboardPage }) => {
    let id = 0;
    const guest = await visitor(browser, page);
    try {
      await test.step('Registro', async () => {
        await registerPage.goto();
        await registerPage.register(ANA);
        await expect(page).toHaveURL(/\/dashboard$/);
        await expect(dashboardPage.totalItems).toHaveText('0');
      });
      await test.step('Crear ítem privado con imagen', async () => {
        ({ id } = await createItemUi(page, {
          name: 'Goku', category: 'Figuras', price: '50.00', quantity: '2', isPublic: false,
          image: file('foto.png', png(), 'image/png'),
        }));
        await expect(dashboardPage.card(id)).toContainText('Privado');
        await expect(dashboardPage.totalInvestment).toHaveText('S/ 100.00');
      });
      await test.step('Editar cantidad y publicar', async () => {
        await editItemUi(page, id, { quantity: '3', isPublic: true });
        await expect(dashboardPage.card(id)).toContainText('Público');
        await expect(dashboardPage.card(id)).toContainText('Cantidad: 3');
        await expect(dashboardPage.totalInvestment).toHaveText('S/ 150.00');
      });
      await test.step('Verificar vitrina', async () => {
        await guest.page.goto('/showcase/ana_01');
        await expect(guest.page.getByTestId(`showcase-item-name-${id}`)).toHaveText('Goku');
        await expect(guest.page.getByTestId(`showcase-item-quantity-${id}`)).toHaveText('Cantidad: 3');
        expect(await guest.page.content()).not.toContain('50.00');
      });
      await test.step('Eliminar el ítem', async () => {
        await deleteItemUi(page, id);
        await expect(dashboardPage.emptyState).toHaveText('Aún no tienes ítems');
        await guest.page.reload();
        await expect(guest.page.getByTestId('showcase-empty-state')).toBeVisible();
        await expect(showcaseCard(guest.page, id)).toHaveCount(0);
      });
      await test.step('Cierre de sesión', async () => {
        await uiLogout(page);
        await expectNoToken(page);
        await page.goto('/dashboard');
        await expect(page).toHaveURL(/\/login$/);
      });
    } finally {
      await guest.close();
    }
  });
