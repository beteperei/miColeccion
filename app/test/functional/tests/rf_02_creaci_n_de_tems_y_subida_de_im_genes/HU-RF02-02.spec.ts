import {
  createItemByApi, expect, expectNoItems, expectRejected, expectSaved, expectStoredImage, listUploads, test,
} from '../../fixtures/items';
import {
  encodeInBrowser, file, JPEG_WITH_GPS, MB, padJpeg, padWebp, png, pngOfSize, truncatedPng, GIF,
} from '../../data/images';
import { BAD_FORMAT, fieldError, item, PLACEHOLDER, SAVED, type ItemData } from '../../data/items';
import type { ItemModal } from '../../pages/ItemModal';
import type { Page } from '@playwright/test';

const REGRESION = { tag: ['@regresion'] };
const SMOKE = { tag: ['@smoke'] };
const UUID = '[0-9a-f]{8}-?[0-9a-f]{4}-?[0-9a-f]{4}-?[0-9a-f]{4}-?[0-9a-f]{12}';
const text = () => file('foto.png', Buffer.from('esto no es una imagen'), 'image/png');

async function send(itemModal: ItemModal, data: ItemData) {
  await test.step('Precondición: abrir el formulario', () => itemModal.open());
  return test.step('Paso: enviar el formulario', async () => {
    await itemModal.fill(data);
    return itemModal.submit();
  });
}

const jpeg = async (page: Page) => padJpeg(await encodeInBrowser(page, 'image/jpeg'), MB);
const webp = async (page: Page) => padWebp(await encodeInBrowser(page, 'image/webp'), MB);
const png1mb = async () => pngOfSize(MB);

for (const [name, make] of [
  ['foto.jpg', jpeg], ['foto.jpeg', jpeg], ['foto.png', png1mb], ['foto.webp', webp],
  ['FOTO.JPG', jpeg], ['foto.Png', png1mb], ['mi foto ñ 🎴.png', png1mb],
] as const) {
  test(`TC-RF02-02-001 - Adjuntar una imagen en formato permitido: ${name}`, SMOKE,
    async ({ page, itemModal }) => {
      const content = await make(page);
      const response = await send(itemModal, item({ image: file(name, content) }));
      const body = await expectSaved(itemModal, response);
      const extension = name.split('.').pop()!;
      expect(body.image_url).toMatch(new RegExp(`^/static/${UUID}\\.${extension}$`, 'i'));
      await expectStoredImage(itemModal, body.image_url, content);
    });
}

test('TC-RF02-02-002 - Generar nombres distintos para dos archivos con el mismo nombre', REGRESION,
  async ({ session, itemModal }) => {
    const firstContent = png({ gray: 10 });
    const secondContent = png({ gray: 200 });
    const first = await createItemByApi(session, item({ image: file('foto.png', firstContent, 'image/png') }));
    const response = await send(itemModal, item({ image: file('foto.png', secondContent, 'image/png') }));
    const second = await expectSaved(itemModal, response);
    expect(second.image_url).not.toBe(first.image_url);
    await expectStoredImage(itemModal, first.image_url, firstContent);
    await expectStoredImage(itemModal, second.image_url, secondContent);
  });

test('TC-RF02-02-003 - Asignar el placeholder a un ítem sin imagen', REGRESION, async ({ page, itemModal }) => {
  const body = await expectSaved(itemModal, await send(itemModal, item()));
  expect(body.image_url).toBe(PLACEHOLDER);
  expect((await page.request.get(body.image_url)).status()).toBe(200);
});

for (const bytes of [5_242_879, 5_242_880]) {
  test(`TC-RF02-02-005 - Aceptar una imagen de ${bytes} bytes`, REGRESION, async ({ itemModal }) => {
    const response = await send(itemModal, item({ image: file('foto.png', pngOfSize(bytes), 'image/png') }));
    expect((await expectSaved(itemModal, response)).image_url).not.toBe(PLACEHOLDER);
  });
}

for (const [name, label, make] of [
  ['foto.png', 'texto plano', () => Buffer.from('esto no es una imagen')],
  ['foto.jpg', 'PNG', () => png()],
  ['foto.webp', 'GIF', () => GIF],
  ['foto.jpeg', 'HTML', () => Buffer.from('<!DOCTYPE html><html><script>alert(1)</script></html>')],
  ['foto.png', 'PNG truncado', truncatedPng],
] as const) {
  test(`TC-RF02-02-007 - Rechazar un archivo cuyo contenido no corresponde a la extensión: ${name} con ${label}`,
    REGRESION, async ({ itemModal }) => {
      const before = listUploads();
      const data = item({ image: file(name, make()) });
      await expectRejected(itemModal, await send(itemModal, data), data, 400, BAD_FORMAT);
      expect(listUploads()).toEqual(before);
    });
}

test('TC-RF02-02-008 - Tratar como sin imagen un archivo de 0 bytes: foto.png', REGRESION,
  async ({ itemModal }) => {
    const before = listUploads();
    const response = await send(itemModal, item({ image: file('foto.png', Buffer.alloc(0), 'image/png') }));
    expect((await expectSaved(itemModal, response)).image_url).toBe(PLACEHOLDER);
    expect(listUploads()).toEqual(before);
  });

for (const [price, label, image, status, message] of [
  ['45.50', 'un foto.png con texto', text, 400, BAD_FORMAT],
  ['-1', 'un PNG de 1 MB', () => file('foto.png', pngOfSize(MB), 'image/png'), 422, fieldError('precio')],
  ['-1', 'un foto.png con texto', text, 422, fieldError('precio')],
] as const) {
  test(`TC-RF02-02-009 - Precedencia entre errores de campos y de imagen: precio ${price} y ${label}`, REGRESION,
    async ({ itemModal }) => {
      const before = listUploads();
      const response = await send(itemModal, item({ price, image: image() }));
      expect(response.status()).toBe(status);
      await expect(itemModal.error).toHaveText(message);
      expect(listUploads()).toEqual(before);
      expectNoItems();
    });
}

test('TC-RF02-02-010 - Conservar los metadatos EXIF de la fotografía', REGRESION, async ({ itemModal }) => {
  const response = await send(itemModal, item({ image: file('foto.jpg', JPEG_WITH_GPS, 'image/jpeg') }));
  const body = await expectSaved(itemModal, response);
  await expectStoredImage(itemModal, body.image_url, JPEG_WITH_GPS);
});

test('TC-RF02-02-011 - Acceder sin sesión a la imagen de un ítem privado por su URL', REGRESION,
  async ({ session, browser, baseURL }) => {
    const created = await createItemByApi(session, item({ image: file('foto.png', png(), 'image/png') }));
    const context = await browser.newContext({ baseURL });
    const visitor = await context.newPage();
    const response = await visitor.goto(created.image_url);
    expect(response!.status()).toBe(200);
    expect(response!.headers()['content-type']).toBe('image/png');
    await context.close();
  });

for (const [width, status, message] of [[5000, 201, SAVED], [5001, 400, BAD_FORMAT]] as const) {
  test(`TC-RF02-02-012 - Validar el límite de dimensiones de la imagen: ${width} x 5000`, REGRESION,
    async ({ itemModal }) => {
      const content = png({ width, height: 5000 });
      expect(content.length).toBeLessThan(5 * MB);
      const response = await send(itemModal, item({ image: file('foto.png', content, 'image/png') }));
      expect(response.status()).toBe(status);
      await expect(status === 201 ? itemModal.success : itemModal.error).toHaveText(message);
      if (status !== 201) expectNoItems();
    });
}
