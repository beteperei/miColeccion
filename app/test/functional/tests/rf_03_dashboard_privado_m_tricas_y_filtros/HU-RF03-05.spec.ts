import { expect, names, test } from '../../fixtures/inventory';
import { trackApiRequests } from '../../fixtures/network';
import { item } from '../../data/items';
import { isInventory } from '../../pages/DashboardPage';
import { ItemModal } from '../../pages/ItemModal';

const SMOKE = { tag: ['@smoke'] };
const REGRESION = { tag: ['@regresion'] };

test('TC-RF03-05-001 - Buscar un ítem desde el buscador', SMOKE,
  async ({ inventory, dashboardPage }) => {
    await inventory.add('Goku SSJ');
    await inventory.add('Vegeta');
    await inventory.open();
    await expect(dashboardPage.cards).toHaveCount(2);

    await dashboardPage.search('gok');

    await expect(dashboardPage.cards).toHaveText(dashboardPage.cardNames(['Goku SSJ']));
  });

test('TC-RF03-05-002 - Quitar el filtro de categoría', SMOKE,
  async ({ inventory, dashboardPage }) => {
    await inventory.add('Goku SSJ');
    await inventory.add({ name: 'Gokú Ultra', category: 'Cartas' });
    await inventory.open();
    await dashboardPage.selectCategory('Cartas');
    await expect(dashboardPage.cards).toHaveCount(1);

    await dashboardPage.selectCategory('Todas las categorías');

    await expect(dashboardPage.cards).toHaveCount(2);
  });

test('TC-RF03-05-003 - Distinguir una búsqueda sin resultados de un inventario vacío', REGRESION,
  async ({ inventory, dashboardPage }) => {
    await inventory.add('Vegeta');
    await inventory.open();
    await expect(dashboardPage.cards).toHaveCount(1);

    await dashboardPage.search('zzz');

    await expect(dashboardPage.noResults).toHaveText('No se encontraron ítems');
    await expect(dashboardPage.cards).toHaveCount(0);
    for (const element of [dashboardPage.emptyState, dashboardPage.previous, dashboardPage.next,
      dashboardPage.pageInfo]) {
      await expect(element).toBeHidden();
    }
  });

test('TC-RF03-05-004 - Enviar una sola búsqueda después de dejar de escribir', REGRESION,
  async ({ inventory, dashboardPage, page }) => {
    // Momento (reloj del navegador) de la ultima tecla y de cada solicitud con busqueda.
    await page.addInitScript(() => {
      const log = { lastKey: 0, searches: [] as number[] };
      Object.assign(window, { log });
      document.addEventListener('keydown', () => { log.lastKey = Date.now(); }, true);
      const send = window.fetch.bind(window);
      window.fetch = (input, init) => {
        if (String(input).includes('search=')) log.searches.push(Date.now());
        return send(input, init);
      };
    });
    await inventory.add('Goku SSJ');
    await inventory.open();
    await expect(dashboardPage.cards).toHaveCount(1);
    const requests = trackApiRequests(page);
    const response = page.waitForResponse(isInventory((params) => params.get('search') === 'goku'));

    await dashboardPage.searchInput.pressSequentially('goku', { delay: 100 });
    await response;
    await expect(dashboardPage.loading).toBeHidden();

    expect(requests.map((r) => new URL(r.url()).searchParams.get('search'))).toEqual(['goku']);
    const log = await page.evaluate(
      () => (window as unknown as { log: { lastKey: number; searches: number[] } }).log);
    expect(log.searches).toHaveLength(1);
    // 1 ms de tolerancia por el redondeo del reloj.
    expect(log.searches[0] - log.lastKey).toBeGreaterThanOrEqual(299);
  });

test('TC-RF03-05-005 - Mostrar las opciones del selector de categoría', REGRESION,
  async ({ inventory, dashboardPage }) => {
    await inventory.add('Goku SSJ');

    await inventory.open();

    await expect(dashboardPage.categorySelect.getByRole('option', { selected: true }))
      .toHaveText('Todas las categorías');
    await expect(dashboardPage.categorySelect.getByRole('option')).toHaveText(
      ['Todas las categorías', 'Figuras', 'Cómics', 'Cartas', 'Videojuegos', 'Otros']);
  });

test('TC-RF03-05-006 - Conservar las métricas al buscar en pantalla', REGRESION,
  async ({ inventory, dashboardPage }) => {
    await inventory.add('Goku SSJ');
    await inventory.add('Vegeta');
    await inventory.open();
    await expect(dashboardPage.totalItems).toHaveText('2');
    await expect(dashboardPage.totalInvestment).toHaveText('S/ 2.00');

    await dashboardPage.search('zzz');

    await expect(dashboardPage.noResults).toBeVisible();
    await expect(dashboardPage.totalItems).toHaveText('2');
    await expect(dashboardPage.totalInvestment).toHaveText('S/ 2.00');
  });

for (const [control, value] of [['filter-search-input', 'goku'], ['filter-category-select', 'Figuras']]) {
  test(`TC-RF03-05-007 - Volver a la página 1 al buscar o filtrar: ${control}`, REGRESION,
    async ({ inventory, dashboardPage, page }) => {
      await inventory.numbered(11, {}, 'Goku');
      await inventory.open();
      await dashboardPage.next.click();
      await expect(dashboardPage.pageInfo).toHaveText('Página 2 de 2');
      const key = control === 'filter-search-input' ? 'search' : 'category';
      const response = page.waitForResponse(isInventory((params) => params.get(key) === value));

      if (key === 'search') await dashboardPage.searchInput.fill(value);
      else await dashboardPage.categorySelect.selectOption(value);

      expect(new URL((await response).url()).searchParams.get('page')).toBe('1');
      await expect(dashboardPage.pageInfo).toHaveText('Página 1 de 2');
    });
}

test('TC-RF03-05-008 - Conservar filtro y página al registrar un ítem', REGRESION,
  async ({ inventory, dashboardPage, page }) => {
    const modal = new ItemModal(page);
    await test.step('Precondición: filtro Cartas, página 2 y formulario completado', async () => {
      await inventory.numbered(11, { category: 'Cartas' });
      await inventory.open();
      await dashboardPage.selectCategory('Cartas');
      await dashboardPage.next.click();
      await expect(dashboardPage.pageInfo).toHaveText('Página 2 de 2');
      await modal.open();
      await modal.fill(item({ price: '1.00' }));
    });
    await test.step('Paso: guardar', () => modal.save.click());
    await test.step('Resultado: se conservan el filtro y la página', async () => {
      await expect(dashboardPage.totalItems).toHaveText('12');
      await expect(dashboardPage.categorySelect).toHaveValue('Cartas');
      await expect(dashboardPage.pageInfo).toHaveText('Página 2 de 2');
      await expect(dashboardPage.cards).toHaveText(dashboardPage.cardNames(names(1, 'Item', 11)));
    });
  });

test('TC-RF03-05-009 - Filtrar las tarjetas con el selector de categoría', SMOKE,
  async ({ inventory, dashboardPage }) => {
    await inventory.add('Goku SSJ');
    await inventory.add({ name: 'Gokú Ultra', category: 'Cartas' });
    await inventory.open();
    await expect(dashboardPage.cards).toHaveCount(2);

    await dashboardPage.selectCategory('Cartas');

    await expect(dashboardPage.cards).toHaveText(dashboardPage.cardNames(['Gokú Ultra']));
  });
