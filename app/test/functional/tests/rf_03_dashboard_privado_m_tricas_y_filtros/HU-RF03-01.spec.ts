import { expectNoToken } from '../../fixtures/asserts';
import { deactivateUser } from '../../fixtures/db';
import { expect, names, test } from '../../fixtures/inventory';
import { signToken } from '../../data/jwt';
import { isInventory } from '../../pages/DashboardPage';

const SMOKE = { tag: ['@smoke'] };
const REGRESION = { tag: ['@regresion'] };

test('TC-RF03-01-001 - Mostrar los ítems públicos y privados del usuario', SMOKE,
  async ({ inventory, dashboardPage }) => {
    await test.step('Precondición: un ítem público y uno privado', async () => {
      await inventory.add({ name: 'Goku SSJ', isPublic: true });
      await inventory.add('Vegeta');
    });
    await test.step('Paso: abrir /dashboard', () => inventory.open());
    await test.step('Resultado: exactamente 2 tarjetas', async () => {
      await expect(dashboardPage.cards).toHaveText(dashboardPage.cardNames(['Goku SSJ', 'Vegeta']));
    });
  });

test('TC-RF03-01-002 - Ocultar los ítems de otro usuario', SMOKE,
  async ({ inventory, dashboardPage, page }) => {
    await test.step('Precondición: ítems de ana y de beto', async () => {
      await inventory.add('Goku SSJ');
      await inventory.add('Vegeta');
      const beto = await inventory.beto();
      await inventory.add({ name: 'Naruto', isPublic: true }, beto);
      await inventory.add('Luffy', beto);
      await inventory.add('Zoro', beto);
    });
    const response = page.waitForResponse(isInventory());
    await test.step('Paso: abrir /dashboard', () => inventory.open());
    await test.step('Resultado: solo los ítems de ana', async () => {
      await expect(dashboardPage.cards).toHaveText(dashboardPage.cardNames(['Goku SSJ', 'Vegeta']));
      const body = await (await response).text();
      for (const name of ['Naruto', 'Luffy', 'Zoro']) expect(body).not.toContain(name);
    });
  });

test('TC-RF03-01-003 - Mostrar el inventario vacío aunque otro usuario tenga ítems', REGRESION,
  async ({ inventory, dashboardPage }) => {
    const beto = await inventory.beto();
    for (const name of ['Naruto', 'Luffy', 'Zoro']) await inventory.add(name, beto);

    await inventory.open();

    await expect(dashboardPage.emptyState).toHaveText('Aún no tienes ítems');
    await expect(dashboardPage.cards).toHaveCount(0);
  });

const future = () => Math.floor(Date.now() / 1000) + 3600;
const ALTERATIONS: [string, (userId: number, token: string) => string][] = [
  ['reemplazado por "abc"', () => 'abc'],
  ['con exp en el pasado', (userId) =>
    signToken({ user_id: userId, username: 'ana_01', exp: Math.floor(Date.now() / 1000) - 60 })],
  ['firmado con otra clave', (userId) =>
    signToken({ user_id: userId, username: 'ana_01', exp: future() }, 'x'.repeat(40))],
  ['de un usuario inactivo', (_userId, token) => {
    deactivateUser('ana_01');
    return token;
  }],
];

for (const [name, alter] of ALTERATIONS) {
  test(`TC-RF03-01-004 - Rechazar el acceso al inventario con un token ${name}`, REGRESION,
    async ({ inventory, session, dashboardPage, page }) => {
      await test.step('Precondición: un ítem y el token alterado', async () => {
        await inventory.add('Goku SSJ');
        await inventory.login(alter(session.userId, session.token));
      });
      await test.step('Paso: abrir /dashboard', () => dashboardPage.goto());
      await test.step('Resultado: vuelve al login sin token ni tarjetas', async () => {
        await expect(page).toHaveURL(/\/login$/);
        await expectNoToken(page);
        await expect(dashboardPage.cards).toHaveCount(0);
      });
    });
}

test('TC-RF03-01-005 - Ordenar las tarjetas sin distinguir mayúsculas ni tildes', REGRESION,
  async ({ inventory, dashboardPage }) => {
    for (const name of ['casa', 'Botón', 'árbol', 'Ñandú', 'Oso', 'Casa']) await inventory.add(name);

    await inventory.open();

    await expect(dashboardPage.cards).toHaveText(
      dashboardPage.cardNames(['árbol', 'Botón', 'casa', 'Casa', 'Ñandú', 'Oso']));
  });

test('TC-RF03-01-006 - Repartir 12 ítems en páginas de 10 por defecto', REGRESION,
  async ({ inventory, dashboardPage, page }) => {
    await test.step('Precondición: 12 ítems y la primera página abierta', async () => {
      await inventory.numbered(12);
      await inventory.open();
      await expect(dashboardPage.cards).toHaveText(dashboardPage.cardNames(names(10)));
    });
    const response = page.waitForResponse(isInventory((params) => params.get('page') === '2'));
    await test.step('Paso: pulsar siguiente', () => dashboardPage.next.click());
    await test.step('Resultado: ítems 11 y 12, con page 2 y limit 10', async () => {
      await expect(dashboardPage.cards).toHaveText(dashboardPage.cardNames(names(2, 'Item', 11)));
      expect(new URL((await response).url()).searchParams.get('limit')).toBe('10');
    });
  });

for (const limit of [5, 10, 25, 50]) {
  test(`TC-RF03-01-007 - Mostrar tantas tarjetas como el tamaño de página elegido: ${limit}`, REGRESION,
    async ({ inventory, dashboardPage, page }) => {
      await test.step('Precondición: 60 ítems y otro tamaño de página', async () => {
        await inventory.numbered(60);
        await inventory.open();
        await expect(dashboardPage.cards).toHaveCount(10);
        if (limit === 10) {
          await dashboardPage.pageSize.selectOption('5');
          await expect(dashboardPage.cards).toHaveCount(5);
        }
      });
      const response = page.waitForResponse(isInventory((params) => params.get('limit') === String(limit)));
      await test.step('Paso: elegir el tamaño', async () => {
        await dashboardPage.pageSize.selectOption(String(limit));
      });
      await test.step('Resultado: tantas tarjetas como el tamaño', async () => {
        await expect(dashboardPage.cards).toHaveText(dashboardPage.cardNames(names(limit)));
        expect((await (await response).json()).limit).toBe(limit);
      });
    });
}
