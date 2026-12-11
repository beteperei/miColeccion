import http from 'k6/http';
import encoding from 'k6/encoding';
import { check, fail, sleep } from 'k6';
import { BASE_URL, checkTarget, options as buildOptions, register, runId } from '../config.js';

// Las iteraciones alternan entre registrar sin y con fotografia; cada una se mide por separado.
const PLAIN = { endpoint: 'items' };
const WITH_IMAGE = { endpoint: 'items_imagen' };
const USERS = 50;
const IMAGE_BYTES = 50 * 1024;

// PNG de 1x1 valido, rellenado tras su bloque final hasta 50 KB.
const PIXEL = new Uint8Array(encoding.b64decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8DwHwAFBQIAX8jx0gAAAABJRU5ErkJggg=='));
const IMAGE = new Uint8Array(IMAGE_BYTES);
IMAGE.set(PIXEL);

const base = buildOptions('items');
export const options = {
  ...base,
  thresholds: { ...base.thresholds, ...buildOptions('items_imagen').thresholds },
};

export function setup() {
  checkTarget();
  const run = runId();
  const users = [];
  for (let i = 0; i < USERS; i++) {
    const username = `i${run}_${i}`;
    const response = register(username, { endpoint: 'setup' });
    if (response.status !== 201) fail(`No se pudo crear ${username}: ${response.status}`);
    users.push(response.json('access_token'));
  }
  return { users };
}

export default function ({ users }) {
  const withImage = __ITER % 2 === 1;
  const tags = withImage ? WITH_IMAGE : PLAIN;
  // Un archivo de 0 bytes cuenta como sin imagen y obliga a enviar multipart/form-data.
  const image = http.file(withImage ? IMAGE.buffer : new ArrayBuffer(0), 'foto.png', 'image/png');
  const response = http.post(
    `${BASE_URL}/api/items`,
    { name: 'Goku SSJ', category: 'Figuras', cost_price: '45.50', image },
    { headers: { Authorization: `Bearer ${users[(__VU - 1) % users.length]}` }, tags },
  );
  check(response, {
    'status 201': (r) => r.status === 201,
    'nombre e imagen': (r) => r.status === 201 && r.json('name') === 'Goku SSJ' &&
      (r.json('image_url') === '/static/placeholder.png') !== withImage,
  }, tags);
  sleep(1);
}
