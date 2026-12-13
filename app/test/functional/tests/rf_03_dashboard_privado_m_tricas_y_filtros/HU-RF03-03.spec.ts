import { expect, names, test, type Inventory } from '../../fixtures/inventory';
import { isInventory, type DashboardPage } from '../../pages/DashboardPage';

const SMOKE = { tag: ['@smoke'] };
const REGRESION = { tag: ['@regresion'] };
// En orden alfabetico, como los muestra el dashboard.
const ALL = ['Goku SSJ', 'Gokú Ultra', 'Muñeco', 'Vegeta'];

async function expectCards(dashboard: DashboardPage, expected: string[]) {
  await expect(dashboard.cards).toHaveText(dashboard.cardNames(expected));
}

/** Los cuatro items de los casos, con el dashboard abierto. */
async function openWithBase(inventory: Inventory, dashboard: DashboardPage) {
  await test.step('Precondición: 4 ítems y /dashboard abierto', async () => {
    await inventory.add('Goku SSJ');
    await inventory.add({ name: 'Gokú Ultra', category: 'Cartas' });
    await inventory.add('Vegeta');
    await inventory.add({ name: 'Muñeco', category: 'Otros' });
    await inventory.open();
    await expectCards(dashboard, ALL);
  });
}

const SEARCHES: [string, string[]][] = [
  ['gOkU', ['Goku SSJ', 'Gokú Ultra']],
  ['Gokú', ['Goku SSJ', 'Gokú Ultra']],
  ['ege', ['Vegeta']],
  ['muneco', ['Muñeco']],
  ['MUÑ', ['Muñeco']],
];

for (const [text, expected] of SEARCHES) {
  test(`TC-RF03-03-001 - Encontrar ítems por parte del nombre: ${text}`, SMOKE,
    async ({ inventory, dashboardPage }) => {
      await openWithBase(inventory, dashboardPage);
      await dashboardPage.search(text);
      await expectCards(dashboardPage, expected);
    });
}

const CATEGORIES = ['Figuras', 'Cómics', 'Cartas', 'Videojuegos', 'Otros'];

for (const category of CATEGORIES) {
  test(`TC-RF03-03-002 - Filtrar por la categoría ${category} con coincidencia exacta`, REGRESION,
    async ({ inventory, dashboardPage }) => {
      for (const name of CATEGORIES) await inventory.add({ name, category: name });
      await inventory.open();
      await expect(dashboardPage.cards).toHaveCount(5);

      await dashboardPage.selectCategory(category);

      await expectCards(dashboardPage, [category]);
    });
}

test('TC-RF03-03-003 - Combinar la búsqueda con la categoría', REGRESION,
  async ({ inventory, dashboardPage }) => {
    await openWithBase(inventory, dashboardPage);
    await dashboardPage.selectCategory('Figuras');
    await expectCards(dashboardPage, ['Goku SSJ', 'Vegeta']);

    await dashboardPage.search('gok');

    await expectCards(dashboardPage, ['Goku SSJ']);
  });

test('TC-RF03-03-004 - Conservar las métricas al filtrar por categoría', REGRESION,
  async ({ inventory, dashboardPage }) => {
    await openWithBase(inventory, dashboardPage);
    await expect(dashboardPage.totalItems).toHaveText('4');
    await expect(dashboardPage.totalInvestment).toHaveText('S/ 4.00');

    await dashboardPage.selectCategory('Cartas');

    await expectCards(dashboardPage, ['Gokú Ultra']);
    await expect(dashboardPage.totalItems).toHaveText('4');
    await expect(dashboardPage.totalInvestment).toHaveText('S/ 4.00');
  });

test('TC-RF03-03-005 - Informar que la búsqueda no tiene coincidencias', REGRESION,
  async ({ inventory, dashboardPage }) => {
    await openWithBase(inventory, dashboardPage);

    const response = await dashboardPage.search('zzz');

    expect(response.status()).toBe(200);
    expect((await response.json()).items).toEqual([]);
    await expect(dashboardPage.noResults).toHaveText('No se encontraron ítems');
    await expect(dashboardPage.cards).toHaveCount(0);
  });

test('TC-RF03-03-006 - Ignorar los espacios en los extremos de la búsqueda', REGRESION,
  async ({ inventory, dashboardPage }) => {
    await openWithBase(inventory, dashboardPage);
    await dashboardPage.search('  vege  ');
    await expectCards(dashboardPage, ['Vegeta']);
  });

for (const [label, text] of [['vacío', ''], ['solo espacios', '   ']]) {
  test(`TC-RF03-03-007 - Mostrar todo el inventario con una búsqueda sin texto: ${label}`, REGRESION,
    async ({ inventory, dashboardPage }) => {
      await openWithBase(inventory, dashboardPage);
      await dashboardPage.search('vege');
      await expectCards(dashboardPage, ['Vegeta']);

      await dashboardPage.searchInput.fill(text);

      await expectCards(dashboardPage, ALL);
    });
}

for (const text of ['%', '_', "' OR '1'='1"]) {
  test(`TC-RF03-03-008 - Buscar como texto literal: ${text}`, REGRESION,
    async ({ inventory, dashboardPage }) => {
      await openWithBase(inventory, dashboardPage);

      const response = await dashboardPage.search(text);

      expect(response.status()).toBe(200);
      await expect(dashboardPage.noResults).toBeVisible();
      await expect(dashboardPage.cards).toHaveCount(0);
    });
}

test('TC-RF03-03-009 - Encontrar un nombre que contiene comodines', REGRESION,
  async ({ inventory, dashboardPage }) => {
    await inventory.add('Set 100%_new');
    await inventory.add('Set 1000 new');
    await inventory.open();
    await expect(dashboardPage.cards).toHaveCount(2);

    await dashboardPage.search('100%_');

    await expectCards(dashboardPage, ['Set 100%_new']);
  });

test('TC-RF03-03-010 - Paginar según la cantidad de ítems filtrados', REGRESION,
  async ({ inventory, dashboardPage, page }) => {
    await inventory.numbered(11, { category: 'Cartas' }, 'Carta');
    await inventory.numbered(15, { category: 'Figuras' }, 'Figura');
    await inventory.open();
    await expect(dashboardPage.pageInfo).toHaveText('Página 1 de 3');

    const response = page.waitForResponse(isInventory((params) => params.get('category') === 'Cartas'));
    await dashboardPage.categorySelect.selectOption('Cartas');

    expect((await (await response).json()).total_results).toBe(11);
    await expect(dashboardPage.pageInfo).toHaveText('Página 1 de 2');
    await expectCards(dashboardPage, names(10, 'Carta'));
  });
