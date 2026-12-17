import { expectNoToken } from '../../fixtures/asserts';
import { expect, test } from '../../fixtures/inventory';
import { desktopTags, uiLogin, uiLogout } from '../../fixtures/regresion';
import { expiredToken } from '../../data/jwt';
import { ANA } from '../../data/users';

// FLU-07: sesión y acceso a rutas privadas (RF-01, RF-03, RF-05)
const TAGS = (risk: 'alto' | 'medio', extra: string[] = ['@RF-01', '@RF-03']) => desktopTags('FLU-07', risk, extra);

const STATES: [string, string | null][] = [
  ['sin la clave access_token', null],
  ['con un token vencido', expiredToken()],
  ['con un valor que no es un JWT', 'esto-no-es-un-jwt'],
];

for (const [label, value] of STATES) {
  test(`TC-REG-FLU07-001 - Acceder a /dashboard sin sesión válida redirige a /login (${label})`,
    { tag: TAGS('alto') },
    async ({ page, api }) => {
      await api.createUser();
      await test.step('Preparar el estado de localStorage', async () => {
        await page.goto('/login');
        if (value !== null) await page.evaluate((token) => localStorage.setItem('access_token', token), value);
      });
      await test.step('Abrir /dashboard', async () => {
        await page.goto('/dashboard');
        await expect(page).toHaveURL(/\/login$/);
        await expectNoToken(page);
      });
    });
}

test('TC-REG-FLU07-002 - Tras cerrar sesión no se accede al dashboard y un nuevo inicio de sesión recupera los datos',
  { tag: TAGS('alto') },
  async ({ page, inventory, dashboardPage }) => {
    const goku = await inventory.add({ name: 'Goku', price: '10.00' });
    await inventory.open();

    await test.step('Cerrar sesión', async () => {
      await uiLogout(page);
      await expectNoToken(page);
    });
    await test.step('Intentar abrir /dashboard', async () => {
      await page.goto('/dashboard');
      await expect(page).toHaveURL(/\/login$/);
    });
    await test.step('Iniciar sesión de nuevo', async () => {
      await uiLogin(page, ANA);
      await expect(dashboardPage.card(goku.id)).toContainText('Goku');
      await expect(dashboardPage.totalItems).toHaveText('1');
    });
  });

for (const route of ['/login', '/register']) {
  test(`TC-REG-FLU07-003 - Un usuario con sesión es redirigido al dashboard desde ${route}`,
    { tag: TAGS('medio') },
    async ({ page, inventory }) => {
      await inventory.login();
      await page.goto(route);
      await expect(page).toHaveURL(/\/dashboard$/);
    });
}

test('TC-REG-FLU07-004 - Si la API rechaza con 401 el token guardado se cierra la sesión',
  { tag: TAGS('alto') },
  async ({ page, inventory }) => {
    await inventory.login();
    await page.route((url) => url.pathname === '/api/items', (route) =>
      route.fulfill({ status: 401, contentType: 'application/json', body: JSON.stringify({ detail: 'No autenticado' }) }));

    await page.goto('/dashboard');

    await expect(page).toHaveURL(/\/login$/);
    await expectNoToken(page);
  });

test('TC-REG-FLU07-005 - La vitrina es pública pero el dashboard es privado para el mismo visitante sin sesión',
  { tag: TAGS('medio', ['@RF-01', '@RF-03', '@RF-05']) },
  async ({ page, inventory }) => {
    await inventory.add({ name: 'Goku', price: '10.00', isPublic: true });

    await test.step('Abrir la vitrina sin sesión', async () => {
      await page.goto('/showcase/ana_01');
      await expect(page).toHaveURL(/\/showcase\/ana_01$/);
      await expect(page.getByTestId('showcase-header-username')).toHaveText('ana_01');
    });
    await test.step('Abrir /dashboard sin sesión', async () => {
      await page.goto('/dashboard');
      await expect(page).toHaveURL(/\/login$/);
    });
  });
