import type { Locator, Page } from '@playwright/test';

export class DashboardPage {
  readonly logout: Locator;

  constructor(readonly page: Page) {
    this.logout = page.getByTestId('btn-logout');
  }

  async goto(): Promise<void> {
    await this.page.goto('/dashboard');
  }
}
