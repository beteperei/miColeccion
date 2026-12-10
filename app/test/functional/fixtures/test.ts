import { expect, request, test as base, type APIRequestContext } from '@playwright/test';
import { ALLOW_DB_TRUNCATE, API_URL, IS_LOCAL } from '../config';
import { ANA, type User } from '../data/users';
import { DashboardPage } from '../pages/DashboardPage';
import { LoginPage } from '../pages/LoginPage';
import { RegisterPage } from '../pages/RegisterPage';
import { truncateUsers } from './db';

export interface Api {
  createUser(changes?: Partial<User>): Promise<{ id: number; username: string; email: string }>;
  failedLogin(email: string): Promise<number>;
}

/** Antecedente: POST /api/test/reset; mientras no exista (RF-06), vaciado de `users` autorizado. */
async function reset(api: APIRequestContext): Promise<void> {
  if (!IS_LOCAL) throw new Error('No se borran datos en un host no local');
  const response = await api.post('/api/test/reset');
  if (response.status() === 200) return;
  if (response.status() !== 404) throw new Error(`El reset respondio ${response.status()}`);
  if (!ALLOW_DB_TRUNCATE) {
    throw new Error('POST /api/test/reset no existe (RF-06): define ALLOW_DB_TRUNCATE=1');
  }
  truncateUsers();
}

interface Fixtures {
  api: Api;
  registerPage: RegisterPage;
  loginPage: LoginPage;
  dashboardPage: DashboardPage;
}

export const test = base.extend<Fixtures>({
  api: [
    async ({}, use) => {
      const context = await request.newContext({ baseURL: API_URL });
      await reset(context);
      await use({
        async createUser(changes = {}) {
          const response = await context.post('/api/auth/register', { data: { ...ANA, ...changes } });
          expect(response.status(), await response.text()).toBe(201);
          return response.json();
        },
        async failedLogin(email) {
          const response = await context.post('/api/auth/login', {
            data: { email, password: 'Incorrecta' },
          });
          return response.status();
        },
      });
      await context.dispose();
    },
    { auto: true },
  ],
  registerPage: async ({ page }, use) => use(new RegisterPage(page)),
  loginPage: async ({ page }, use) => use(new LoginPage(page)),
  dashboardPage: async ({ page }, use) => use(new DashboardPage(page)),
});

export { expect };
