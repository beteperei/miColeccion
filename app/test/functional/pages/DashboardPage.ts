import type { Locator, Page, Response } from '@playwright/test';

export const CARD_ID = /^private-item-card-\d+$/;

/** Respuesta de GET /api/items cuya URL cumple la condicion. */
export const isInventory = (matches: (params: URLSearchParams) => boolean = () => true) =>
  (response: Response) => {
    const url = new URL(response.url());
    return url.pathname === '/api/items' && response.request().method() === 'GET'
      && matches(url.searchParams);
  };

const escape = (text: string) => text.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');

export class DashboardPage {
  readonly logout: Locator;
  readonly totalItems: Locator;
  readonly totalInvestment: Locator;
  readonly searchInput: Locator;
  readonly categorySelect: Locator;
  readonly showcase: Locator;
  readonly cards: Locator;
  readonly pageSize: Locator;
  readonly previous: Locator;
  readonly next: Locator;
  readonly pageInfo: Locator;
  readonly emptyState: Locator;
  readonly noResults: Locator;
  readonly errorMessage: Locator;
  readonly loading: Locator;

  constructor(readonly page: Page) {
    this.logout = page.getByTestId('btn-logout');
    this.totalItems = page.getByTestId('metric-total-items');
    this.totalInvestment = page.getByTestId('metric-total-investment');
    this.searchInput = page.getByTestId('filter-search-input');
    this.categorySelect = page.getByTestId('filter-category-select');
    this.showcase = page.getByTestId('btn-view-showcase');
    this.cards = page.getByTestId(CARD_ID);
    this.pageSize = page.getByTestId('page-size-select');
    this.previous = page.getByTestId('btn-prev-page');
    this.next = page.getByTestId('btn-next-page');
    this.pageInfo = page.getByTestId('pagination-info');
    this.emptyState = page.getByTestId('dashboard-empty-state');
    this.noResults = page.getByTestId('dashboard-no-results');
    this.errorMessage = page.getByTestId('dashboard-error-msg');
    this.loading = page.getByText('Cargando...');
  }

  async goto(): Promise<void> {
    await this.page.goto('/dashboard');
  }

  card(id: number): Locator {
    return this.page.getByTestId(`private-item-card-${id}`);
  }

  /** Exactamente una tarjeta por nombre, en ese orden. */
  cardNames(names: string[]): RegExp[] {
    return names.map((name) => new RegExp(escape(name)));
  }

  /** Escribe en el buscador y devuelve la respuesta de la busqueda de ese texto. */
  async search(text: string): Promise<Response> {
    const response = this.page.waitForResponse(
      isInventory((params) => (params.get('search') ?? '').trim() === text.trim()),
    );
    await this.searchInput.fill(text);
    return response;
  }

  async selectCategory(label: string): Promise<Response> {
    const value = label === 'Todas las categorías' ? null : label;
    const response = this.page.waitForResponse(isInventory((params) => params.get('category') === value));
    await this.categorySelect.selectOption({ label });
    return response;
  }
}
