import type { Locator, Page } from '@playwright/test';
import type { User } from '../data/users';
import { AuthPage } from './AuthPage';

export class RegisterPage extends AuthPage {
  readonly username: Locator;
  readonly loginLink: Locator;

  constructor(page: Page) {
    super(page, '/register');
    this.username = page.getByTestId('auth-username-input');
    this.loginLink = page.getByRole('link', { name: /inicia sesión/i });
  }

  async fill({ username, email, password }: User): Promise<void> {
    await this.username.fill(username);
    await this.email.fill(email);
    await this.password.fill(password);
  }

  async register(user: User): Promise<void> {
    await this.fill(user);
    await this.submit.click();
  }
}
