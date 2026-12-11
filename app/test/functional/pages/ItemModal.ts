import type { Locator, Page, Response } from '@playwright/test';
import type { ItemData } from '../data/items';

export class ItemModal {
  readonly openButton: Locator;
  readonly dialog: Locator;
  readonly name: Locator;
  readonly category: Locator;
  readonly description: Locator;
  readonly price: Locator;
  readonly quantity: Locator;
  readonly publicToggle: Locator;
  readonly image: Locator;
  readonly save: Locator;
  readonly cancel: Locator;
  readonly success: Locator;
  readonly error: Locator;

  constructor(readonly page: Page) {
    this.openButton = page.getByTestId('btn-open-create-modal');
    this.dialog = page.getByRole('dialog');
    this.name = page.getByTestId('item-name-input');
    this.category = page.getByTestId('item-category-select');
    this.description = page.getByTestId('item-desc-input');
    this.price = page.getByTestId('item-price-input');
    this.quantity = page.getByTestId('item-quantity-input');
    this.publicToggle = page.getByTestId('item-public-toggle');
    this.image = page.getByTestId('item-image-input');
    this.save = page.getByTestId('item-save-btn');
    this.cancel = page.getByTestId('item-cancel-btn');
    this.success = page.getByTestId('item-success-msg');
    this.error = page.getByTestId('item-error-msg');
  }

  async open(): Promise<void> {
    await this.openButton.click();
    await this.name.waitFor();
  }

  async fill(data: ItemData): Promise<void> {
    await this.name.fill(data.name);
    if (data.category !== undefined) await this.category.selectOption(data.category);
    await this.description.fill(data.description);
    await this.price.fill(data.price);
    await this.quantity.fill(data.quantity);
    await this.publicToggle.setChecked(data.isPublic);
    if (data.image) await this.image.setInputFiles(data.image);
  }

  /** Pulsa guardar y devuelve la respuesta de POST /api/items. */
  async submit(): Promise<Response> {
    const response = this.page.waitForResponse(
      (r) => new URL(r.url()).pathname === '/api/items' && r.request().method() === 'POST',
    );
    await this.save.click();
    return response;
  }

  selectedFiles(): Promise<number> {
    return this.image.evaluate((input: HTMLInputElement) => input.files?.length ?? 0);
  }

  selectedCategoryText(): Promise<string> {
    return this.category.evaluate((select: HTMLSelectElement) => select.options[select.selectedIndex].text);
  }
}
