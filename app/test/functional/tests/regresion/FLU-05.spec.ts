import { expect, test } from '../../fixtures/inventory';
import { BETO, SHOWCASE_CARDS, desktopTags, showcaseCard, uiLogin, uiLogout, writeWithToken } from '../../fixtures/regresion';
import { FORBIDDEN } from '../../fixtures/rf04';

// FLU-05: aislamiento entre usuarios en dashboard y vitrina (RF-01 a RF-05)
const TAGS = (risk: 'alto' | 'medio') => desktopTags('FLU-05', risk, ['@RF-01', '@RF-02', '@RF-03', '@RF-04', '@RF-05']);
const publicItem = (name: string) => ({ name, category: 'Figuras', price: '10.00', quantity: '1', isPublic: true });

test('TC-REG-FLU05-001 - Cada usuario ve solo sus ítems y sus métricas en su dashboard',
  { tag: TAGS('alto') },
  async ({ page, inventory, dashboardPage }) => {
    const ana = [await inventory.add({ name: 'A1', price: '5.00' }), await inventory.add({ name: 'A2', price: '5.00' })];
    const betoToken = await inventory.beto();
    const beto: { id: number }[] = [];
    for (const name of ['B1', 'B2', 'B3']) beto.push(await inventory.add({ name, price: '10.00' }, betoToken));

    await test.step('Dashboard de ana_01', async () => {
      await uiLogin(page);
      await expect(dashboardPage.cards).toHaveCount(2);
      for (const i of beto) await expect(dashboardPage.card(i.id)).toHaveCount(0);
      await expect(dashboardPage.totalItems).toHaveText('2');
      await expect(dashboardPage.totalInvestment).toHaveText('S/ 10.00');
      await uiLogout(page);
    });
    await test.step('Dashboard de beto_02', async () => {
      await uiLogin(page, BETO);
      await expect(dashboardPage.cards).toHaveCount(3);
      for (const i of ana) await expect(dashboardPage.card(i.id)).toHaveCount(0);
      await expect(dashboardPage.totalItems).toHaveText('3');
      await expect(dashboardPage.totalInvestment).toHaveText('S/ 30.00');
    });
  });

test('TC-REG-FLU05-002 - La vitrina de cada usuario muestra solo sus ítems públicos',
  { tag: TAGS('alto') },
  async ({ page, inventory }) => {
    const goku = await inventory.add(publicItem('Goku'));
    const vegeta = await inventory.add(publicItem('Vegeta'), await inventory.beto());

    await test.step('Vitrina de ana_01', async () => {
      await page.goto('/showcase/ana_01');
      await expect(page.getByTestId('showcase-header-username')).toHaveText('ana_01');
      await expect(page.getByTestId(SHOWCASE_CARDS)).toHaveCount(1);
      await expect(showcaseCard(page, goku.id)).toBeVisible();
    });
    await test.step('Vitrina de beto_02', async () => {
      await page.goto('/showcase/beto_02');
      await expect(page.getByTestId('showcase-header-username')).toHaveText('beto_02');
      await expect(page.getByTestId(SHOWCASE_CARDS)).toHaveCount(1);
      await expect(showcaseCard(page, vegeta.id)).toBeVisible();
    });
  });

test('TC-REG-FLU05-003 - Un usuario no puede modificar ni eliminar el ítem de otro',
  { tag: TAGS('alto') },
  async ({ page, inventory, dashboardPage, session }) => {
    const betoToken = await inventory.beto();
    const vegeta = await inventory.add({ name: 'Vegeta', price: '10.00', quantity: '2' }, betoToken);

    await test.step('Intentar modificar y eliminar por API', async () => {
      for (const method of ['PUT', 'DELETE'] as const) {
        const result = await writeWithToken(method, vegeta.id, session.token);
        expect(result.status).toBe(403);
        expect(result.body).toEqual({ detail: FORBIDDEN });
      }
    });
    await test.step('Dashboard de ana_01 sin el ítem ajeno', async () => {
      await inventory.open();
      await expect(dashboardPage.emptyState).toHaveText('Aún no tienes ítems');
      await expect(dashboardPage.card(vegeta.id)).toHaveCount(0);
      await uiLogout(page);
    });
    await test.step('Dashboard de beto_02 con el ítem intacto', async () => {
      await uiLogin(page, BETO);
      await expect(dashboardPage.card(vegeta.id)).toContainText('Vegeta');
      await expect(dashboardPage.card(vegeta.id)).toContainText('Cantidad: 2');
      await expect(dashboardPage.totalInvestment).toHaveText('S/ 20.00');
    });
  });

test('TC-REG-FLU05-004 - Desactivar la cantidad de un usuario no afecta la vitrina de otro',
  { tag: TAGS('medio') },
  async ({ page, inventory }) => {
    const goku = await inventory.add({ ...publicItem('Goku'), quantity: '4' });
    const vegeta = await inventory.add({ ...publicItem('Vegeta'), quantity: '4' }, await inventory.beto());
    await inventory.open();

    await test.step('ana_01 desactiva la cantidad', async () => {
      const toggle = page.getByTestId('showcase-quantity-toggle');
      await Promise.all([
        page.waitForResponse((r) => new URL(r.url()).pathname === '/api/me/showcase-settings' && r.request().method() === 'PUT'),
        toggle.click(),
      ]);
      await expect(page.getByTestId('showcase-settings-msg')).toHaveText('Configuración guardada');
    });
    await test.step('Vitrina de ana_01 sin cantidad', async () => {
      await page.goto('/showcase/ana_01');
      await expect(showcaseCard(page, goku.id)).toBeVisible();
      await expect(page.getByTestId(`showcase-item-quantity-${goku.id}`)).toHaveCount(0);
    });
    await test.step('Vitrina de beto_02 con cantidad', async () => {
      await page.goto('/showcase/beto_02');
      await expect(page.getByTestId(`showcase-item-quantity-${vegeta.id}`)).toHaveText('Cantidad: 4');
    });
  });

test('TC-REG-FLU05-005 - Eliminar el ítem de un usuario no altera las métricas ni la vitrina de otro',
  { tag: TAGS('alto') },
  async ({ page, inventory, dashboardPage }) => {
    const goku = await inventory.add(publicItem('Goku'));
    const vegeta = await inventory.add(publicItem('Vegeta'), await inventory.beto());
    await inventory.open();

    await test.step('ana_01 elimina su ítem', async () => {
      await page.getByTestId(`btn-delete-item-${goku.id}`).click();
      await Promise.all([
        page.waitForResponse((r) => r.request().method() === 'DELETE'), page.getByTestId('btn-confirm-delete').click(),
      ]);
      await expect(dashboardPage.emptyState).toHaveText('Aún no tienes ítems');
      await uiLogout(page);
    });
    await test.step('beto_02 conserva su ítem y métricas', async () => {
      await uiLogin(page, BETO);
      await expect(dashboardPage.card(vegeta.id)).toBeVisible();
      await expect(dashboardPage.totalItems).toHaveText('1');
      await expect(dashboardPage.totalInvestment).toHaveText('S/ 10.00');
    });
    await test.step('Vitrina de beto_02 sigue mostrando su ítem', async () => {
      await page.goto('/showcase/beto_02');
      await expect(showcaseCard(page, vegeta.id)).toBeVisible();
    });
  });
