import { expect, names, test } from '../../fixtures/inventory';
import { isInventory, type DashboardPage } from '../../pages/DashboardPage';

const SMOKE = { tag: ['@smoke'] };
const REGRESION = { tag: ['@regresion'] };

async function expectMetrics(dashboard: DashboardPage, items: string, investment: string) {
  await expect(dashboard.totalItems).toHaveText(items);
  await expect(dashboard.totalInvestment).toHaveText(investment);
}

test('TC-RF03-02-001 - Calcular el total de piezas y la inversión con cantidades mayores que 1', SMOKE,
  async ({ inventory, dashboardPage }) => {
    await inventory.add({ name: 'Goku SSJ', price: '45.50', quantity: '3' });
    await inventory.add({ name: 'Vegeta', price: '10.00', quantity: '2' });

    await inventory.open();

    await expectMetrics(dashboardPage, '5', 'S/ 156.50');
  });

test('TC-RF03-02-002 - Sumar importes decimales sin error de redondeo', REGRESION,
  async ({ inventory, dashboardPage, page }) => {
    await inventory.add({ name: 'Goku SSJ', price: '0.10' });
    await inventory.add({ name: 'Vegeta', price: '0.20' });

    const response = page.waitForResponse(isInventory());
    await inventory.open();

    await expect(dashboardPage.totalInvestment).toHaveText('S/ 0.30');
    expect((await (await response).json()).metrics.total_investment).toBe(0.3);
  });

test('TC-RF03-02-003 - Mostrar las métricas en cero sin ítems', REGRESION,
  async ({ inventory, dashboardPage }) => {
    await inventory.open();

    await expectMetrics(dashboardPage, '0', 'S/ 0.00');
  });

test('TC-RF03-02-004 - Excluir de las métricas los ítems de otro usuario', SMOKE,
  async ({ inventory, dashboardPage }) => {
    await inventory.add({ name: 'Goku SSJ', price: '5.00' });
    await inventory.add({ name: 'Naruto', price: '100.00', quantity: '4' }, await inventory.beto());

    await inventory.open();

    await expectMetrics(dashboardPage, '1', 'S/ 5.00');
  });

test('TC-RF03-02-005 - Conservar las métricas al cambiar de página', REGRESION,
  async ({ inventory, dashboardPage }) => {
    await test.step('Precondición: 12 ítems y la primera página', async () => {
      await inventory.numbered(12);
      await inventory.open();
      await expectMetrics(dashboardPage, '12', 'S/ 12.00');
    });
    await test.step('Paso: pulsar siguiente', () => dashboardPage.next.click());
    await test.step('Resultado: las métricas no cambian', async () => {
      await expect(dashboardPage.cards).toHaveText(dashboardPage.cardNames(names(2, 'Item', 11)));
      await expectMetrics(dashboardPage, '12', 'S/ 12.00');
    });
  });

const AMOUNTS = [
  ['0.00', '1', 'S/ 0.00'],
  ['999.99', '1', 'S/ 999.99'],
  ['1000.00', '1', 'S/ 1,000.00'],
  ['99999999.99', '9999', 'S/ 999,899,999,900.01'],
];

for (const [price, quantity, investment] of AMOUNTS) {
  test(`TC-RF03-02-006 - Mostrar la inversión con precio ${price} y cantidad ${quantity}`, REGRESION,
    async ({ inventory, dashboardPage }) => {
      await inventory.add({ name: 'Goku SSJ', price, quantity });

      await inventory.open();

      await expectMetrics(dashboardPage, quantity, investment);
    });
}
