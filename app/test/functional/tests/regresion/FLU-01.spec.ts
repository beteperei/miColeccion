import { expectNoToken, expectToken } from '../../fixtures/asserts';
import { expect, test } from '../../fixtures/inventory';
import { desktopTags, smokeTags, uiLogin, uiLogout } from '../../fixtures/regresion';
import { ANA } from '../../data/users';

// FLU-01: alta de cuenta, inicio de sesión y acceso al dashboard (RF-01, RF-03)

test('TC-REG-FLU01-001 - Registrar una cuenta, cerrar sesión e iniciar sesión llega al dashboard vacío',
  { tag: smokeTags('FLU-01', 'alto', ['@RF-01', '@RF-03']) },
  async ({ page, registerPage, dashboardPage }) => {
    await test.step('Registro', async () => {
      await registerPage.goto();
      await registerPage.register(ANA);
      await expect(page).toHaveURL(/\/dashboard$/);
      await expectToken(page);
    });
    await test.step('Cierre de sesión', async () => {
      await uiLogout(page);
      await expectNoToken(page);
    });
    await test.step('Inicio de sesión', async () => {
      await uiLogin(page, ANA);
      await expectToken(page);
    });
    await test.step('Verificar dashboard vacío', async () => {
      await expect(dashboardPage.emptyState).toHaveText('Aún no tienes ítems');
      await expect(dashboardPage.totalItems).toHaveText('0');
      await expect(dashboardPage.totalInvestment).toHaveText('S/ 0.00');
    });
  });

test('TC-REG-FLU01-002 - Rechazar un registro duplicado y conservar la cuenta original operativa',
  { tag: desktopTags('FLU-01', 'alto', ['@RF-01', '@RF-03']) },
  async ({ page, api, registerPage, loginPage }) => {
    await api.createUser();

    await test.step('Registro duplicado', async () => {
      await registerPage.goto();
      await registerPage.register({ username: 'ana_01', email: 'otra@example.com', password: 'Clave123' });
      await expect(registerPage.error).toHaveText('El nombre de usuario ya está registrado');
      await expect(page).toHaveURL(/\/register$/);
    });
    await test.step('Inicio de sesión de la cuenta original', async () => {
      await uiLogin(page, ANA);
      await expectToken(page);
      await uiLogout(page);
    });
    await test.step('El email del intento duplicado no existe', async () => {
      await loginPage.goto();
      await loginPage.login('otra@example.com', 'Clave123');
      await expect(loginPage.error).toHaveText('Credenciales incorrectas');
      await expect(page).toHaveURL(/\/login$/);
    });
  });

for (const [email, password] of [
  ['ana@example.com', 'Incorrecta'], ['ana@example.com', 'clave123'], ['nadie@example.com', 'Clave123'],
]) {
  test(`TC-REG-FLU01-003 - Rechazar credenciales incorrectas sin dar acceso al dashboard (${email}, ${password})`,
    { tag: desktopTags('FLU-01', 'alto', ['@RF-01', '@RF-03']) },
    async ({ page, api, loginPage }) => {
      await api.createUser();

      await test.step('Inicio de sesión con credenciales incorrectas', async () => {
        await loginPage.goto();
        await loginPage.login(email, password);
        await expect(loginPage.error).toHaveText('Credenciales incorrectas');
        await expect(page).toHaveURL(/\/login$/);
      });
      await test.step('Verificar dashboard protegido', async () => {
        await page.goto('/dashboard');
        await expect(page).toHaveURL(/\/login$/);
      });
    });
}

for (const username of ['abc', 'abcdefghijklmnopqrstuvwxyz1234']) {
  test(`TC-REG-FLU01-004 - Registrar usernames en el límite de longitud y acceder al dashboard (${username.length} caracteres)`,
    { tag: desktopTags('FLU-01', 'medio', ['@RF-01', '@RF-03']) },
    async ({ page, registerPage, dashboardPage }) => {
      await test.step('Registro', async () => {
        await registerPage.goto();
        await registerPage.register({ username, email: `${username.slice(0, 5)}@mail.com`, password: 'Clave123' });
        await expect(page).toHaveURL(/\/dashboard$/);
      });
      await test.step('Verificar enlace a la vitrina', async () => {
        await dashboardPage.showcase.click();
        await expect(page).toHaveURL(new RegExp(`/showcase/${username}$`));
      });
    });
}
