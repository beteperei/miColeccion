import { createItemByApi, expect, expectRejected, expectSaved, test } from '../../fixtures/items';
import { fieldError, item, PLACEHOLDER, type ItemData } from '../../data/items';
import type { ItemModal } from '../../pages/ItemModal';

const REGRESION = { tag: ['@regresion'] };
const SMOKE = { tag: ['@smoke'] };
const a = (length: number) => 'a'.repeat(length);

async function send(itemModal: ItemModal, data: ItemData) {
  await test.step('Precondición: abrir el formulario', () => itemModal.open());
  return test.step('Paso: enviar el formulario', async () => {
    await itemModal.fill(data);
    return itemModal.submit();
  });
}

async function accepted(itemModal: ItemModal, changes: Partial<ItemData>) {
  const response = await send(itemModal, item(changes));
  return test.step('Resultado: 201 e "Ítem guardado"', () => expectSaved(itemModal, response));
}

async function rejected(itemModal: ItemModal, changes: Partial<ItemData>, field: string) {
  const data = item(changes);
  const response = await send(itemModal, data);
  await test.step(`Resultado: 422 y "Revisa el campo ${field}"`, () =>
    expectRejected(itemModal, response, data, 422, fieldError(field)));
}

test('TC-RF02-01-001 - Registrar un ítem público con todos los datos', SMOKE, async ({ itemModal }) => {
  const body = await accepted(itemModal, { description: 'Edición limitada', quantity: '3', isPublic: true });
  expect(body).toMatchObject({
    name: 'Goku SSJ', category: 'Figuras', description: 'Edición limitada', cost_price: 45.5,
    quantity: 3, is_public: true, image_url: PLACEHOLDER,
  });
  expect(typeof body.id).toBe('number');
  expect(body.created_at).toBeTruthy();
});

test('TC-RF02-01-002 - Registrar un ítem solo con los campos obligatorios', SMOKE, async ({ itemModal }) => {
  await itemModal.open();
  await itemModal.name.fill('Goku SSJ');
  await itemModal.category.selectOption('Figuras');
  await itemModal.price.fill('45.50');
  const body = await expectSaved(itemModal, await itemModal.submit());
  expect(body).toMatchObject({ description: null, quantity: 1, is_public: false, image_url: PLACEHOLDER });
});

for (const length of [2, 3, 99, 100]) {
  test(`TC-RF02-01-003 - Aceptar un nombre en los límites de longitud: ${length} caracteres`, REGRESION,
    async ({ itemModal }) => {
      expect((await accepted(itemModal, { name: a(length) })).name).toHaveLength(length);
    });
}

for (const [name, label] of [
  ['', 'vacío'], ['a', '1 carácter'], [a(101), '101 caracteres'],
  ['     ', 'solo espacios'], [' a ', '1 carácter tras recortar'],
]) {
  test(`TC-RF02-01-004 - Rechazar un nombre fuera de los límites: ${label}`, REGRESION,
    async ({ itemModal }) => rejected(itemModal, { name }, 'nombre'));
}

test('TC-RF02-01-005 - Guardar el nombre sin los espacios de los extremos', REGRESION, async ({ itemModal }) => {
  expect((await accepted(itemModal, { name: '  Goku SSJ  ' })).name).toBe('Goku SSJ');
});

for (const [name, label] of [
  ['Pokémon 🎴 ñandú', 'Unicode y emojis'], ['<script>alert(1)</script>', 'código HTML'],
  ["'; DROP TABLE items;--", 'sintaxis SQL'],
]) {
  test(`TC-RF02-01-006 - Guardar como texto literal un nombre con ${label}`, REGRESION,
    async ({ page, itemModal }) => {
      const dialogs: string[] = [];
      page.on('dialog', (dialog) => {
        dialogs.push(dialog.message());
        void dialog.dismiss();
      });
      expect((await accepted(itemModal, { name })).name).toBe(name);
      expect(dialogs).toEqual([]);
    });
}

for (const category of ['Figuras', 'Cómics', 'Cartas', 'Videojuegos', 'Otros']) {
  test(`TC-RF02-01-007 - Registrar un ítem de la categoría ${category}`, REGRESION, async ({ itemModal }) => {
    expect((await accepted(itemModal, { category })).category).toBe(category);
  });
}

test('TC-RF02-01-008 - Rechazar un ítem sin categoría seleccionada', REGRESION,
  async ({ itemModal }) => rejected(itemModal, { category: undefined }, 'categoría'));

for (const [price, stored] of [
  ['0', 0], ['0.00', 0], ['0.01', 0.01], ['45.5', 45.5],
  ['99999999.98', 99999999.98], ['99999999.99', 99999999.99],
] as const) {
  test(`TC-RF02-01-009 - Aceptar un precio en los límites del rango: ${price}`, REGRESION, async ({ itemModal }) => {
    expect((await accepted(itemModal, { price })).cost_price).toBe(stored);
  });
}

for (const price of ['-0.001', '-0.01', '-10', '99999999.991', '100000000.00']) {
  test(`TC-RF02-01-010 - Rechazar un precio fuera del rango: ${price}`, REGRESION,
    async ({ itemModal }) => rejected(itemModal, { price }, 'precio'));
}

for (const [price, label] of [
  ['', 'vacío'], ['   ', 'solo espacios'], ['10,50', 'coma decimal'], ['1e3', 'notación científica'],
  ['NaN', 'no es un número'], ['Infinity', 'infinito'], ['abc', 'texto'],
]) {
  test(`TC-RF02-01-011 - Rechazar un precio con formato inválido: ${label}`, REGRESION,
    async ({ itemModal }) => rejected(itemModal, { price }, 'precio'));
}

for (const [price, stored] of [
  ['10.994', 10.99], ['10.995', 11], ['10.999', 11], ['10.005', 10.01], ['0.004', 0], ['0.005', 0.01],
] as const) {
  test(`TC-RF02-01-012 - Redondear a 2 decimales el precio ${price}`, REGRESION, async ({ itemModal }) => {
    expect((await accepted(itemModal, { price })).cost_price).toBe(stored);
  });
}

for (const quantity of ['1', '2', '9998', '9999']) {
  test(`TC-RF02-01-013 - Aceptar una cantidad en los límites del rango: ${quantity}`, REGRESION,
    async ({ itemModal }) => {
      expect((await accepted(itemModal, { quantity })).quantity).toBe(Number(quantity));
    });
}

for (const [quantity, label] of [
  ['-1', 'negativa'], ['10000', 'sobre el máximo'], ['1.5', 'decimal'], ['abc', 'texto'],
]) {
  test(`TC-RF02-01-014 - Rechazar una cantidad inválida: ${label}`, REGRESION,
    async ({ itemModal }) => rejected(itemModal, { quantity }, 'cantidad'));
}

test('TC-RF02-01-015 - Guardar cantidad 1 cuando el campo queda vacío', REGRESION, async ({ itemModal }) => {
  expect((await accepted(itemModal, { quantity: '' })).quantity).toBe(1);
});

for (const length of [499, 500]) {
  test(`TC-RF02-01-016 - Aceptar una descripción de ${length} caracteres`, REGRESION, async ({ itemModal }) => {
    expect((await accepted(itemModal, { description: a(length) })).description).toHaveLength(length);
  });
}

test('TC-RF02-01-017 - Rechazar una descripción de 501 caracteres', REGRESION,
  async ({ itemModal }) => rejected(itemModal, { description: a(501) }, 'descripción'));

for (const [sent, stored, label] of [
  ['', null, 'vacía'], ['   ', null, 'solo espacios'],
  ['  Edición 2024  ', 'Edición 2024', 'espacios en los extremos'],
] as const) {
  test(`TC-RF02-01-018 - Normalizar la descripción: ${label}`, REGRESION, async ({ itemModal }) => {
    expect((await accepted(itemModal, { description: sent })).description).toBe(stored);
  });
}

test('TC-RF02-01-019 - Registrar un segundo ítem con el mismo nombre', REGRESION,
  async ({ session, itemModal }) => {
    const first = await createItemByApi(session, item());
    expect((await accepted(itemModal, {})).id).not.toBe(first.id);
  });

test('TC-RF02-01-020 - Rechazar la cantidad 0 al crear', REGRESION,
  async ({ itemModal }) => rejected(itemModal, { quantity: '0' }, 'cantidad'));

for (const [price, stored] of [['.5', 0.5], ['5.', 5], [' 45.50 ', 45.5]] as const) {
  test(`TC-RF02-01-021 - Aceptar el precio "${price}" y guardarlo con 2 decimales`, REGRESION,
    async ({ itemModal }) => {
      expect((await accepted(itemModal, { price })).cost_price).toBe(stored);
    });
}

test('TC-RF02-01-022 - Contar cada salto de línea de la descripción como un solo carácter', REGRESION,
  async ({ itemModal }) => {
    const description = `${a(249)}\n${a(250)}`;
    expect((await accepted(itemModal, { description })).description).toBe(description);
  });
