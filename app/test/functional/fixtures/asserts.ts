import { expect, type Page } from '@playwright/test';
import { readToken } from '../data/jwt';

export const storedToken = (page: Page) => page.evaluate(() => localStorage.getItem('access_token'));

export async function expectNoToken(page: Page): Promise<void> {
  await expect.poll(() => storedToken(page)).toBeNull();
}

export async function expectToken(page: Page): Promise<string> {
  await expect.poll(() => storedToken(page)).toBeTruthy();
  return (await storedToken(page))!;
}

export async function expectTokenContent(page: Page, userId: number, username: string, sentAt: number) {
  const { header, payload, validSignature } = readToken(await expectToken(page));
  expect(header.alg).toBe('HS256');
  expect(validSignature, 'firma verificable con JWT_SECRET').toBe(true);
  expect(payload.username).toBe(username);
  expect(typeof payload.user_id).toBe('number');
  expect(payload.user_id).toBe(userId);
  expect(Math.abs(payload.exp - (sentAt / 1000 + 24 * 3600))).toBeLessThanOrEqual(60);
}

export async function expectNoHorizontalOverflow(page: Page): Promise<void> {
  const size = await page.evaluate(() => ({
    scroll: document.documentElement.scrollWidth,
    visible: document.documentElement.clientWidth,
  }));
  expect(size.scroll).toBeLessThanOrEqual(size.visible);
}
