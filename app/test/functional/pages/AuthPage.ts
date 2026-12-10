import type { Locator, Page } from '@playwright/test';

export class AuthPage {
  readonly email: Locator;
  readonly password: Locator;
  readonly submit: Locator;
  readonly error: Locator;

  constructor(readonly page: Page, readonly path: string) {
    this.email = page.getByTestId('auth-email-input');
    this.password = page.getByTestId('auth-password-input');
    this.submit = page.getByTestId('auth-submit-btn');
    this.error = page.getByTestId('auth-error-msg');
  }

  async goto(): Promise<void> {
    await this.page.goto(this.path);
  }
}
