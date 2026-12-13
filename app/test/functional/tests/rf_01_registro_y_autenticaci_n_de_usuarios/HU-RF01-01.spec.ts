import { expectNoHorizontalOverflow, expectNoToken, expectToken, expectTokenContent } from '../../fixtures/asserts';
import { delayApi, FAILURES, trackApiRequests } from '../../fixtures/network';
import { deactivateUser } from '../../fixtures/db';
import { expect, test } from '../../fixtures/test';
import { ANA, emailOfLength, type User } from '../../data/users';
import { readToken } from '../../data/jwt';
import type { RegisterPage } from '../../pages/RegisterPage';

const USERNAME_ERROR = 'Revisa el campo nombre de usuario';
const EMAIL_ERROR = 'Revisa el campo email';
const PASSWORD_ERROR = 'Revisa el campo contraseña';
const USERNAME_TAKEN = 'El nombre de usuario ya está registrado';
const EMAIL_TAKEN = 'El email ya está registrado';
const REGRESION = { tag: ['@regresion'] };

const ana = (changes: Partial<User>): User => ({ ...ANA, ...changes });

async function expectRejected(registerPage: RegisterPage, user: User, message: string) {
  await test.step('Paso: enviar el formulario de registro', async () => {
    await registerPage.goto();
    await registerPage.register(user);
  });
  await test.step(`Resultado: "${message}" sin sesión`, async () => {
    await expect(registerPage.error).toHaveText(message);
    await expect(registerPage.page).toHaveURL('/register');
    await expectNoToken(registerPage.page);
  });
}

async function expectRegistered(registerPage: RegisterPage, user: User) {
  await test.step('Paso: enviar el formulario de registro', async () => {
    await registerPage.goto();
    await registerPage.register(user);
  });
  await test.step('Resultado: se muestra /dashboard', async () => {
    await expect(registerPage.page).toHaveURL('/dashboard');
  });
}

test('TC-RF01-01-001 - Registrar una cuenta con datos que cumplen todas las reglas', { tag: ['@smoke'] },
  async ({ page, registerPage, dashboardPage }) => {
    await expectRegistered(registerPage, ANA);
    await expectToken(page);
    await expect(dashboardPage.logout).toBeVisible();
  });

test('TC-RF01-01-002 - Verificar el contenido y la vigencia del token guardado al registrarse', REGRESION,
  async ({ page, registerPage }) => {
    await registerPage.goto();
    const response = page.waitForResponse('**/api/auth/register');
    const sentAt = Date.now();
    await registerPage.register(ANA);
    const { id } = await (await response).json();
    await expect(page).toHaveURL('/dashboard');
    await expectTokenContent(page, id, ANA.username, sentAt);
  });

for (const [username, name] of [
  ['abc', '3 caracteres'],
  ['abcd', '4 caracteres'],
  ['abcdefghijklmnopqrstuvwxyz123', '29 caracteres'],
  ['abcdefghijklmnopqrstuvwxyz1234', '30 caracteres'],
  ['a_1', 'una sola letra'],
  ['_a_', 'letra entre guiones bajos'],
]) {
  test(`TC-RF01-01-003 - Aceptar un username en los límites y clases válidas: ${name}`, REGRESION,
    async ({ page, registerPage }) => {
      await expectRegistered(registerPage, ana({ username }));
      expect(readToken(await expectToken(page)).payload.username).toBe(username);
    });
}

for (const [username, name] of [
  ['ab', '2 caracteres'],
  ['abcdefghijklmnopqrstuvwxyz12345', '31 caracteres'],
  ['  ab  ', '2 caracteres tras quitar espacios'],
]) {
  test(`TC-RF01-01-004 - Rechazar un username fuera de los límites de longitud: ${name}`, REGRESION,
    async ({ registerPage }) => expectRejected(registerPage, ana({ username }), USERNAME_ERROR));
}

for (const [username, name] of [
  ['123', 'solo dígitos'],
  ['___', 'solo guiones bajos'],
  ['12_34', 'sin ninguna letra'],
  ['ana perez', 'espacio interno'],
  ['ana-perez', 'guion medio'],
  ['ana.perez', 'punto'],
  ['peña', 'letra ñ'],
  ['josé', 'vocal con tilde'],
  ['     ', 'solo espacios'],
]) {
  test(`TC-RF01-01-005 - Rechazar un username con contenido no permitido: ${name}`, REGRESION,
    async ({ registerPage }) => expectRejected(registerPage, ana({ username }), USERNAME_ERROR));
}

for (const [username, name] of [
  ['<script>alert(1)</script>', 'XSS'],
  ["ana' OR '1'='1", 'inyección SQL'],
  ['ana😀', 'emoji'],
]) {
  test(`TC-RF01-01-006 - Rechazar un username con contenido malicioso o emojis: ${name}`, REGRESION,
    async ({ page, registerPage }) => {
      const dialogs: string[] = [];
      page.on('dialog', (dialog) => {
        dialogs.push(dialog.message());
        void dialog.dismiss();
      });
      await expectRejected(registerPage, ana({ username }), USERNAME_ERROR);
      expect(dialogs).toEqual([]);
    });
}

test('TC-RF01-01-007 - Guardar el username sin espacios en los extremos y en minúsculas', REGRESION,
  async ({ page, registerPage }) => {
    await expectRegistered(registerPage, ana({ username: '  AnA  ' }));
    expect(readToken(await expectToken(page)).payload.username).toBe('ana');
  });

for (const [password, name] of [
  ['abcdefgh', '8 caracteres'],
  ['abcdefghi', '9 caracteres'],
  ['ab cd ef', '8 caracteres con espacios'],
  ['a'.repeat(71), '71 bytes'],
  ['a'.repeat(72), '72 bytes'],
  ['ñ'.repeat(36), '36 letras ñ, 72 bytes'],
  ['Clave😀12', 'con emoji'],
]) {
  test(`TC-RF01-01-008 - Aceptar una contraseña en los límites válidos: ${name}`, REGRESION,
    async ({ registerPage }) => expectRegistered(registerPage, ana({ password })));
}

for (const [password, name] of [
  ['abcdefg', '7 caracteres'],
  ['a'.repeat(73), '73 bytes'],
  ['ñ'.repeat(37), '37 letras ñ, 74 bytes'],
]) {
  test(`TC-RF01-01-009 - Rechazar una contraseña fuera de los límites: ${name}`, REGRESION,
    async ({ registerPage }) => expectRejected(registerPage, ana({ password }), PASSWORD_ERROR));
}

test('TC-RF01-01-010 - Enviar al backend los datos inválidos sin validación previa del navegador', REGRESION,
  async ({ page, registerPage }) => {
    await registerPage.goto();
    const response = page.waitForResponse('**/api/auth/register');
    await registerPage.register(ana({ email: 'ana' }));
    const received = await response;
    expect(received.request().method()).toBe('POST');
    expect(received.status()).toBe(422);
    await expect(registerPage.error).toHaveText(EMAIL_ERROR);
  });

for (const [email, name] of [
  ['ana', 'sin arroba'],
  ['ana@', 'sin dominio'],
  ['@example.com', 'sin parte local'],
  ['ana example.com', 'espacio en lugar de arroba'],
  ['ana@example', 'sin dominio de nivel superior'],
  ['ana@@example.com', 'dos arrobas'],
  ["' OR '1'='1", 'inyección SQL'],
]) {
  test(`TC-RF01-01-011 - Rechazar un email con formato inválido: ${name}`, REGRESION,
    async ({ registerPage }) => expectRejected(registerPage, ana({ email }), EMAIL_ERROR));
}

for (const length of [253, 254]) {
  test(`TC-RF01-01-012 - Aceptar un email en la longitud máxima: ${length} caracteres`, REGRESION,
    async ({ registerPage }) => expectRegistered(registerPage, ana({ email: emailOfLength(length) })));
}

test('TC-RF01-01-013 - Rechazar un email de 255 caracteres', REGRESION,
  async ({ registerPage }) => expectRejected(registerPage, ana({ email: emailOfLength(255) }), EMAIL_ERROR));

for (const [username, email, password, message, name] of [
  ['', ANA.email, ANA.password, USERNAME_ERROR, 'solo username vacío'],
  [ANA.username, '', ANA.password, EMAIL_ERROR, 'solo email vacío'],
  [ANA.username, ANA.email, '', PASSWORD_ERROR, 'solo contraseña vacía'],
  ['', '', ANA.password, USERNAME_ERROR, 'username y email vacíos'],
  ['', ANA.email, '', USERNAME_ERROR, 'username y contraseña vacíos'],
  [ANA.username, 'ana@', 'abc', EMAIL_ERROR, 'email y contraseña inválidos'],
  ['', '', '', USERNAME_ERROR, 'los tres vacíos'],
]) {
  test(`TC-RF01-01-014 - Indicar el primer campo inválido según el orden del formulario: ${name}`, REGRESION,
    async ({ registerPage }) => expectRejected(registerPage, { username, email, password }, message));
}

for (const [username, email, message, name] of [
  ['ana_01', 'otra@example.com', USERNAME_TAKEN, 'username repetido'],
  ['ANA_01', 'otra@example.com', USERNAME_TAKEN, 'username repetido en mayúsculas'],
  ['  ana_01  ', 'otra@example.com', USERNAME_TAKEN, 'username repetido con espacios'],
  ['otra_01', 'ana@example.com', EMAIL_TAKEN, 'email repetido'],
  ['otra_01', 'ANA@Example.com', EMAIL_TAKEN, 'email repetido en mayúsculas'],
  ['otra_01', '  ana@example.com  ', EMAIL_TAKEN, 'email repetido con espacios'],
  ['ana_01', 'ana@example.com', USERNAME_TAKEN, 'ambos repetidos'],
]) {
  test(`TC-RF01-01-015 - Rechazar el registro con datos ya usados: ${name}`, REGRESION,
    async ({ api, registerPage }) => {
      await test.step('Precondición: existe ana_01', async () => {
        await api.createUser();
      });
      await expectRejected(registerPage, ana({ username, email }), message);
    });
}

test('TC-RF01-01-016 - Iniciar sesión en minúsculas con una cuenta registrada con mayúsculas en el email', REGRESION,
  async ({ page, api, loginPage }) => {
    await api.createUser({ email: 'Ana@Example.COM' });
    await loginPage.goto();
    await loginPage.login('ana@example.com', ANA.password);
    await expect(page).toHaveURL('/dashboard');
  });

test('TC-RF01-01-017 - Registrar un email con espacios en los extremos', REGRESION,
  async ({ registerPage }) => expectRegistered(registerPage, ana({ email: '  ana@example.com  ' })));

test('TC-RF01-01-018 - Navegar del registro al inicio de sesión', REGRESION,
  async ({ page, registerPage }) => {
    await registerPage.goto();
    await registerPage.loginLink.click();
    await expect(page).toHaveURL('/login');
  });

test('TC-RF01-01-019 - Enviar una sola solicitud al pulsar dos veces el botón de registro', REGRESION,
  async ({ page, registerPage }) => {
    await delayApi(page, 2000);
    await registerPage.goto();
    await registerPage.fill(ANA);
    const requests = trackApiRequests(page);
    await registerPage.submit.dblclick();
    await expect(registerPage.submit).toBeDisabled();
    await expect(registerPage.error).toBeHidden();
    await expect(page).toHaveURL('/dashboard');
    expect(requests.filter((request) => request.method() === 'POST')).toHaveLength(1);
  });

for (const failure of FAILURES) {
  test(`TC-RF01-01-020 - Informar un fallo al registrarse: ${failure.name}`, REGRESION,
    async ({ page, registerPage }) => {
      await failure.apply(page);
      await expectRejected(registerPage, ANA, 'No se pudo completar la solicitud. Inténtalo de nuevo');
      await expect(registerPage.username).toHaveValue(ANA.username);
      await expect(registerPage.email).toHaveValue(ANA.email);
      await expect(registerPage.password).toHaveValue(ANA.password);
      await expect(registerPage.submit).toBeEnabled();
    });
}

for (const [email, name] of [
  ['ñandú@example.com', 'parte local'],
  ['ana@dominió.com', 'dominio'],
]) {
  test(`TC-RF01-01-021 - Rechazar un email con caracteres no ASCII: ${name}`, REGRESION,
    async ({ registerPage }) => expectRejected(registerPage, ana({ email }), EMAIL_ERROR));
}

for (const [width, height, name] of [[1920, 1080, 'desktop'], [375, 812, 'móvil']] as const) {
  test(`TC-RF01-01-022 - Mostrar el registro en ${name} sin desbordamiento horizontal`,
    { tag: ['@regresion', '@viewport'] },
    async ({ page, registerPage }) => {
      await page.setViewportSize({ width, height });
      await registerPage.goto();
      await expect(registerPage.submit).toBeVisible();
      await expectNoHorizontalOverflow(page);
    });
}

for (const [username, email, message, name] of [
  ['ana_01', 'otra@example.com', USERNAME_TAKEN, 'username'],
  ['otra_01', 'ana@example.com', EMAIL_TAKEN, 'email'],
]) {
  test(`TC-RF01-01-023 - Rechazar el registro con datos de un usuario inactivo: ${name}`, REGRESION,
    async ({ api, registerPage }) => {
      await test.step('Precondición: ana_01 existe y está inactivo', async () => {
        await api.createUser();
        deactivateUser(ANA.username);
      });
      await expectRejected(registerPage, ana({ username, email }), message);
    });
}
