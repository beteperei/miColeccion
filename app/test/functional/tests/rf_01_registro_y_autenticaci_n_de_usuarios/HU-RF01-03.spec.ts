import type { Page } from '@playwright/test';
import { expectNoHorizontalOverflow, expectNoToken } from '../../fixtures/asserts';
import { expect, test, type Api } from '../../fixtures/test';
import { ANA } from '../../data/users';
import { expiredToken } from '../../data/jwt';
import type { LoginPage } from '../../pages/LoginPage';

const REGRESION = { tag: ['@regresion'] };

async function startSession(page: Page, api: Api, loginPage: LoginPage) {
  await test.step('Precondición: ana_01 inició sesión y está en /dashboard', async () => {
    await api.createUser();
    await loginPage.goto();
    await loginPage.login(ANA.email, ANA.password);
    await expect(page).toHaveURL('/dashboard');
  });
}

test('TC-RF01-03-001 - Cerrar la sesión desde el dashboard', { tag: ['@smoke'] },
  async ({ page, api, loginPage, dashboardPage }) => {
    await startSession(page, api, loginPage);
    await dashboardPage.logout.click();
    await expect(page).toHaveURL('/login');
    await expectNoToken(page);
  });

for (const [name, action] of [
  ['entra a "/dashboard"', async (page: Page) => { await page.goto('/dashboard'); }],
  ['pulsa el botón Atrás del navegador', async (page: Page) => { await page.goBack(); }],
] as const) {
  test(`TC-RF01-03-002 - Impedir el regreso al dashboard después de cerrar sesión: ${name}`, REGRESION,
    async ({ page, api, loginPage, dashboardPage }) => {
      await startSession(page, api, loginPage);
      // Segunda entrada del dashboard en el historial: asi "Atras" apunta a una pagina protegida.
      await page.goto('/dashboard?visita=2');
      await dashboardPage.logout.click();
      await expect(page).toHaveURL('/login');
      await action(page);
      await expect(page).toHaveURL('/login');
      await expectNoToken(page);
    });
}

for (const [name, value] of [
  ['sin token', () => null],
  ['vencido', expiredToken],
  ['ilegible', () => 'no-es-un-jwt'],
] as const) {
  test(`TC-RF01-03-003 - Redirigir al inicio de sesión al entrar al dashboard sin sesión válida: ${name}`, REGRESION,
    async ({ page, dashboardPage }) => {
      await page.goto('/');
      const token = value();
      if (token) await page.evaluate((stored) => localStorage.setItem('access_token', stored), token);
      await dashboardPage.goto();
      await expect(page).toHaveURL('/login');
      await expectNoToken(page);
    });
}

for (const [width, height, name] of [[1920, 1080, 'desktop'], [375, 812, 'móvil']] as const) {
  test(`TC-RF01-03-004 - Mostrar el dashboard provisional en ${name} sin desbordamiento horizontal`,
    { tag: ['@regresion', '@viewport'] },
    async ({ page, api, loginPage, dashboardPage }) => {
      await startSession(page, api, loginPage);
      await page.setViewportSize({ width, height });
      await dashboardPage.goto();
      await expect(dashboardPage.logout).toBeVisible();
      await expectNoHorizontalOverflow(page);
    });
}
