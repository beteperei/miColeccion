import { expectNoToken } from '../../fixtures/asserts';
import { expectNoItems } from '../../fixtures/items';
import { expect, test } from '../../fixtures/inventory';
import { createItemUi, desktopTags, smokeTags, uiLogin } from '../../fixtures/regresion';
import { expiredToken } from '../../data/jwt';
import { BAD_FORMAT, PLACEHOLDER, TOO_BIG, fieldError, item } from '../../data/items';
import { file, GIF, MAX_BYTES, png, pngOfSize } from '../../data/images';
import { ANA } from '../../data/users';

// FLU-02: crear un ítem con imagen y verlo en el dashboard con métricas y filtros (RF-01, RF-02, RF-03)

test('TC-REG-FLU02-001 - Crear dos ítems con imagen y ver tarjetas, métricas y filtros actualizados',
  { tag: smokeTags('FLU-02', 'alto', ['@RF-02', '@RF-03']) },
  async ({ itemModal, page, dashboardPage }) => {
    let goku!: { id: number };
    let vegeta!: { id: number };
    await test.step('Crear ítem Goku SSJ con imagen', async () => {
      goku = await createItemUi(page, {
        name: 'Goku SSJ', category: 'Figuras', description: 'Edición limitada', price: '1234.50', quantity: '3',
        image: file('foto.png', png(), 'image/png'),
      });
    });
    await test.step('Crear ítem Vegeta sin imagen', async () => {
      vegeta = await createItemUi(page, { name: 'Vegeta', category: 'Cartas', price: '10.00', quantity: '1' });
    });
    await test.step('Verificar dashboard', async () => {
      const card = dashboardPage.card(goku.id);
      await expect(card).toContainText('Goku SSJ');
      await expect(card).toContainText('Figuras');
      await expect(card).toContainText('3');
      await expect(card).toContainText('S/ 1,234.50');
      await expect(card).toContainText('Privado');
      await expect(card).not.toContainText('Edición limitada');
      await expect(card.getByRole('img')).toBeVisible();
      await expect(dashboardPage.totalItems).toHaveText('4');
      await expect(dashboardPage.totalInvestment).toHaveText('S/ 3,713.50');
    });
    await test.step('Filtrar por nombre', async () => {
      await dashboardPage.search('gok');
      await expect(dashboardPage.cards).toHaveCount(1);
      await expect(dashboardPage.card(goku.id)).toBeVisible();
      await dashboardPage.search('');
    });
    await test.step('Filtrar por categoría', async () => {
      await dashboardPage.selectCategory('Cartas');
      await expect(dashboardPage.cards).toHaveCount(1);
      await expect(dashboardPage.card(vegeta.id)).toBeVisible();
      await expect(dashboardPage.totalItems).toHaveText('4');
      await expect(dashboardPage.totalInvestment).toHaveText('S/ 3,713.50');
    });
    void itemModal;
  });

for (const bytes of [MAX_BYTES, MAX_BYTES + 1]) {
  test(`TC-REG-FLU02-002 - Aceptar o descartar imágenes en el límite de 5 MB (${bytes} bytes)`,
    { tag: desktopTags('FLU-02', 'alto', ['@RF-02', '@RF-03']) },
    async ({ itemModal, page, dashboardPage }) => {
      const accepted = bytes === MAX_BYTES;
      await test.step('Abrir el formulario y elegir la imagen', async () => {
        await itemModal.open();
        await itemModal.fill(item({ price: '10.00' }));
        await itemModal.image.setInputFiles(file('foto.png', pngOfSize(bytes), 'image/png'));
        if (accepted) expect(await itemModal.selectedFiles()).toBe(1);
        else {
          await expect(itemModal.error).toHaveText(TOO_BIG);
          expect(await itemModal.selectedFiles()).toBe(0);
        }
      });
      await test.step('Guardar el ítem', async () => {
        const response = await itemModal.submit();
        expect(response.status(), await response.text()).toBe(201);
        const saved = await response.json();
        if (accepted) expect(saved.image_url).not.toBe(PLACEHOLDER);
        else expect(saved.image_url).toBe(PLACEHOLDER);
        await expect(dashboardPage.card(saved.id)).toBeVisible();
        await expect(dashboardPage.card(saved.id).getByRole('img')).toBeVisible();
      });
      await test.step('Verificar métricas', async () => {
        await expect(dashboardPage.totalItems).toHaveText('1');
      });
      void page;
    });
}

test('TC-REG-FLU02-003 - Rechazar un precio negativo sin crear el ítem y guardar tras corregirlo',
  { tag: desktopTags('FLU-02', 'alto', ['@RF-02', '@RF-03']) },
  async ({ itemModal, dashboardPage }) => {
    await test.step('Guardar con precio -1', async () => {
      await itemModal.open();
      await itemModal.fill(item({ name: 'Goku', category: 'Figuras', price: '-1' }));
      const response = await itemModal.submit();
      expect(response.status()).toBe(422);
      await expect(itemModal.error).toHaveText(fieldError('precio'));
      await expect(itemModal.dialog).toBeVisible();
      await expect(itemModal.name).toHaveValue('Goku');
      await expect(dashboardPage.emptyState).toHaveText('Aún no tienes ítems');
      expectNoItems();
    });
    await test.step('Corregir el precio y guardar', async () => {
      await itemModal.price.fill('50.00');
      const response = await itemModal.submit();
      expect(response.status()).toBe(201);
      await expect(itemModal.dialog).toBeHidden();
    });
    await test.step('Verificar dashboard', async () => {
      await expect(dashboardPage.totalItems).toHaveText('1');
      await expect(dashboardPage.totalInvestment).toHaveText('S/ 50.00');
    });
  });

for (const [label, upload] of [
  ['un GIF', file('imagen.gif', GIF, 'image/gif')],
  ['un PDF', file('doc.pdf', Buffer.from('%PDF-1.4\n%%EOF'), 'application/pdf')],
] as const) {
  test(`TC-REG-FLU02-004 - Descartar un archivo no permitido y guardar el ítem con la imagen por defecto (${label})`,
    { tag: desktopTags('FLU-02', 'medio', ['@RF-02', '@RF-03']) },
    async ({ itemModal, dashboardPage }) => {
      await test.step('Elegir el archivo no permitido', async () => {
        await itemModal.open();
        await itemModal.fill(item({ price: '10.00' }));
        await itemModal.image.setInputFiles(upload);
        await expect(itemModal.error).toHaveText(BAD_FORMAT);
        expect(await itemModal.selectedFiles()).toBe(0);
      });
      await test.step('Guardar y verificar tarjeta', async () => {
        const response = await itemModal.submit();
        expect(response.status(), await response.text()).toBe(201);
        const saved = await response.json();
        expect(saved.image_url).toBe(PLACEHOLDER);
        await expect(dashboardPage.card(saved.id)).toBeVisible();
      });
    });
}

test('TC-REG-FLU02-005 - Una sesión vencida con el formulario abierto redirige a /login sin crear el ítem',
  { tag: desktopTags('FLU-02', 'alto', ['@RF-01', '@RF-02', '@RF-03']) },
  async ({ itemModal, page, dashboardPage }) => {
    await test.step('Abrir y completar el formulario', async () => {
      await itemModal.open();
      await itemModal.fill(item({ price: '10.00' }));
    });
    await test.step('Vencer la sesión y guardar', async () => {
      await page.evaluate((token) => localStorage.setItem('access_token', token), expiredToken());
      await itemModal.save.click();
      await expect(page).toHaveURL(/\/login$/);
      await expectNoToken(page);
      expectNoItems();
    });
    await test.step('Volver a iniciar sesión y verificar dashboard', async () => {
      await uiLogin(page, ANA);
      await expect(dashboardPage.emptyState).toHaveText('Aún no tienes ítems');
    });
  });
