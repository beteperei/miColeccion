import { expectNoHorizontalOverflow, expectNoToken, expectToken, expectTokenContent } from '../../fixtures/asserts';
import { delayApi, FAILURES, trackApiRequests } from '../../fixtures/network';
import { deactivateUser } from '../../fixtures/db';
import { expect, test } from '../../fixtures/test';
import { ANA } from '../../data/users';
import { expiredToken } from '../../data/jwt';
import type { LoginPage } from '../../pages/LoginPage';

const EMAIL_ERROR = 'Revisa el campo email';
const PASSWORD_ERROR = 'Revisa el campo contraseña';
const BAD_CREDENTIALS = 'Credenciales incorrectas';
const REGRESION = { tag: ['@regresion'] };

async function expectRejected(loginPage: LoginPage, email: string, password: string, message: string) {
  await test.step('Paso: enviar el formulario de inicio de sesión', async () => {
    await loginPage.goto();
    await loginPage.login(email, password);
  });
  await test.step(`Resultado: "${message}" sin sesión`, async () => {
    await expect(loginPage.error).toHaveText(message);
    await expect(loginPage.page).toHaveURL('/login');
    await expectNoToken(loginPage.page);
  });
}

async function expectLoggedIn(loginPage: LoginPage, email: string, password: string) {
  await test.step('Paso: enviar el formulario de inicio de sesión', async () => {
    await loginPage.goto();
    await loginPage.login(email, password);
  });
  await test.step('Resultado: se muestra /dashboard', async () => {
    await expect(loginPage.page).toHaveURL('/dashboard');
  });
}

test('TC-RF01-02-001 - Iniciar sesión con credenciales correctas', { tag: ['@smoke'] },
  async ({ page, api, loginPage, dashboardPage }) => {
    await api.createUser();
    await expectLoggedIn(loginPage, ANA.email, ANA.password);
    await expectToken(page);
    await expect(dashboardPage.logout).toBeVisible();
  });

test('TC-RF01-02-002 - Verificar el contenido y la vigencia del token guardado al iniciar sesión', REGRESION,
  async ({ page, api, loginPage }) => {
    const { id } = await api.createUser();
    const sentAt = Date.now();
    await expectLoggedIn(loginPage, ANA.email, ANA.password);
    await expectTokenContent(page, id, ANA.username, sentAt);
  });

for (const [email, password, name] of [
  [ANA.email, 'Incorrecta', 'email existe, contraseña errónea'],
  [ANA.email, 'clave123', 'contraseña con otras mayúsculas'],
  [ANA.email, 'Clave123 ', 'contraseña con un espacio final'],
  ['nadie@example.com', 'Clave123', 'email inexistente'],
  ['nadie@example.com', 'Incorrecta', 'ambos erróneos'],
  [ANA.email, "' OR '1'='1", 'inyección SQL en la contraseña'],
]) {
  test(`TC-RF01-02-003 - Rechazar credenciales incorrectas con el mismo mensaje: ${name}`, { tag: ['@smoke'] },
    async ({ api, loginPage }) => {
      await api.createUser();
      await expectRejected(loginPage, email, password, BAD_CREDENTIALS);
    });
}

for (const [email, password, message, name] of [
  ['ana@', 'Clave123', EMAIL_ERROR, 'email mal formado'],
  ['', 'Clave123', EMAIL_ERROR, 'email vacío'],
  [ANA.email, '', PASSWORD_ERROR, 'contraseña vacía'],
  ['', '', EMAIL_ERROR, 'ambos vacíos'],
  ['ana', '', EMAIL_ERROR, 'ambos inválidos'],
]) {
  test(`TC-RF01-02-004 - Indicar el primer campo inválido del inicio de sesión: ${name}`, REGRESION,
    async ({ api, loginPage }) => {
      await api.createUser();
      await expectRejected(loginPage, email, password, message);
    });
}

for (const [password, name] of [
  ['a', '1 carácter'],
  ['abcdefg', '7 caracteres'],
  ['a'.repeat(73), '73 bytes'],
]) {
  test(`TC-RF01-02-005 - Rechazar como credencial incorrecta una contraseña fuera de los límites del registro: ${name}`,
    REGRESION,
    async ({ api, loginPage }) => {
      await api.createUser();
      await expectRejected(loginPage, ANA.email, password, BAD_CREDENTIALS);
    });
}

test('TC-RF01-02-006 - Rechazar una contraseña cuyos primeros 72 bytes coinciden con la real', REGRESION,
  async ({ api, loginPage }) => {
    await api.createUser({ username: 'larga_01', email: 'larga@example.com', password: 'a'.repeat(72) });
    await expectRejected(loginPage, 'larga@example.com', 'a'.repeat(73), BAD_CREDENTIALS);
  });

for (const [email, name] of [
  ['ANA@Example.com', 'con mayúsculas'],
  ['  ana@example.com  ', 'con espacios en los extremos'],
]) {
  test(`TC-RF01-02-007 - Iniciar sesión con variantes del email registrado: ${name}`, REGRESION,
    async ({ api, loginPage }) => {
      await api.createUser();
      await expectLoggedIn(loginPage, email, ANA.password);
    });
}

test('TC-RF01-02-008 - Permitir el acceso tras varios intentos fallidos', REGRESION,
  async ({ api, loginPage }) => {
    await api.createUser();
    for (let attempt = 0; attempt < 10; attempt++) {
      expect(await api.failedLogin(ANA.email)).toBe(401);
    }
    await expectLoggedIn(loginPage, ANA.email, ANA.password);
  });

for (const route of ['/login', '/register']) {
  test(`TC-RF01-02-009 - Redirigir al dashboard a un usuario con sesión que entra a ${route}`, REGRESION,
    async ({ page, api, loginPage }) => {
      await api.createUser();
      await expectLoggedIn(loginPage, ANA.email, ANA.password);
      await page.goto(route);
      await expect(page).toHaveURL('/dashboard');
    });
}

for (const route of ['/login', '/register']) {
  for (const [name, value] of [['vencido', expiredToken], ['ilegible', () => 'no-es-un-jwt']] as const) {
    test(`TC-RF01-02-010 - Tratar como sin sesión un token no válido al entrar a ${route}: ${name}`, REGRESION,
      async ({ page }) => {
        await page.goto('/');
        await page.evaluate((token) => localStorage.setItem('access_token', token), value());
        await page.goto(route);
        // El elemento confirma que la pantalla ya se mostro antes de comprobar la ruta.
        await expect(page.getByTestId('auth-submit-btn')).toBeVisible();
        await expect(page).toHaveURL(route);
        await expectNoToken(page);
      });
  }
}

test('TC-RF01-02-011 - Navegar del inicio de sesión al registro', REGRESION,
  async ({ page, loginPage }) => {
    await loginPage.goto();
    await loginPage.registerLink.click();
    await expect(page).toHaveURL('/register');
  });

for (const failure of FAILURES) {
  test(`TC-RF01-02-012 - Informar un fallo al iniciar sesión: ${failure.name}`, REGRESION,
    async ({ page, loginPage }) => {
      await failure.apply(page);
      await expectRejected(loginPage, ANA.email, ANA.password, 'No se pudo completar la solicitud. Inténtalo de nuevo');
      await expect(loginPage.email).toHaveValue(ANA.email);
      await expect(loginPage.password).toHaveValue(ANA.password);
      await expect(loginPage.submit).toBeEnabled();
    });
}

test('TC-RF01-02-013 - Enviar una sola solicitud al pulsar dos veces el botón de inicio de sesión', REGRESION,
  async ({ page, api, loginPage }) => {
    await api.createUser();
    await delayApi(page, 2000);
    await loginPage.goto();
    await loginPage.fill(ANA.email, ANA.password);
    const requests = trackApiRequests(page);
    await loginPage.submit.dblclick();
    await expect(loginPage.submit).toBeDisabled();
    await expect(loginPage.error).toBeHidden();
    await expect(page).toHaveURL('/dashboard');
    expect(requests.filter((request) => request.method() === 'POST')).toHaveLength(1);
  });

for (const [email, name] of [
  ['ñandú@example.com', 'parte local'],
  ['ana@dominió.com', 'dominio'],
]) {
  test(`TC-RF01-02-014 - Rechazar en el inicio de sesión un email con caracteres no ASCII: ${name}`, REGRESION,
    async ({ loginPage }) => expectRejected(loginPage, email, ANA.password, EMAIL_ERROR));
}

for (const [width, height, name] of [[1920, 1080, 'desktop'], [375, 812, 'móvil']] as const) {
  test(`TC-RF01-02-015 - Mostrar el inicio de sesión en ${name} sin desbordamiento horizontal`,
    { tag: ['@regresion', '@viewport'] },
    async ({ page, loginPage }) => {
      await page.setViewportSize({ width, height });
      await loginPage.goto();
      await expect(loginPage.submit).toBeVisible();
      await expectNoHorizontalOverflow(page);
    });
}

test('TC-RF01-02-016 - Impedir el inicio de sesión de un usuario inactivo', REGRESION,
  async ({ api, loginPage }) => {
    await test.step('Precondición: ana_01 existe y está inactivo', async () => {
      await api.createUser();
      deactivateUser(ANA.username);
    });
    await expectRejected(loginPage, ANA.email, ANA.password, BAD_CREDENTIALS);
  });
