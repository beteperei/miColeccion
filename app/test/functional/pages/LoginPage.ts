import type { Locator, Page } from '@playwright/test';
import { AuthPage } from './AuthPage';

export class LoginPage extends AuthPage {
  readonly registerLink: Locator;

  constructor(page: Page) {
    super(page, '/login');
    this.registerLink = page.getByRole('link', { name: /regístrate/i });
  }

  async fill(email: string, password: string): Promise<void> {
    await this.email.fill(email);
    await this.password.fill(password);
  }

  async login(email: string, password: string): Promise<void> {
    await this.fill(email, password);
    await this.submit.click();
  }
}
