import http from 'k6/http';
import { check, fail, sleep } from 'k6';
import { BASE_URL, checkTarget, options as buildOptions, PASSWORD, JSON_HEADERS } from '../config.js';

// GET /api/showcase/qa_collector?page=1&limit=100 (RF-05 seccion 5). Umbrales del requerimiento.
const TAG = { endpoint: 'showcase' };
const SETUP = { endpoint: 'setup' };
const USERNAME = 'qa_collector';
const ITEMS = 100;
const BATCH = 20;

const base = buildOptions(TAG.endpoint);
export const options = {
  ...base,
  thresholds: {
    ...base.thresholds,
    [`http_req_duration{endpoint:${TAG.endpoint}}`]: ['p(95)<300'],
  },
};

const total = () => {
  const response = http.get(`${BASE_URL}/api/showcase/${USERNAME}?page=1&limit=1`, { tags: SETUP });
  return response.status === 200 ? response.json('total_public_items') : 0;
};

/** Sin RF-06: registra a qa_collector (o inicia sesion si ya existe) y completa hasta 100 items publicos. No borra nada. */
export function setup() {
  checkTarget();
  const body = { username: USERNAME, email: `${USERNAME}@example.com`, password: PASSWORD };
  let response = http.post(`${BASE_URL}/api/auth/register`, JSON.stringify(body), { headers: JSON_HEADERS, tags: SETUP });
  if (response.status !== 201) { // ya registrado (400): se inicia sesion
    response = http.post(`${BASE_URL}/api/auth/login`,
      JSON.stringify({ email: body.email, password: PASSWORD }), { headers: JSON_HEADERS, tags: SETUP });
  }
  if (response.status !== 201 && response.status !== 200) fail(`No se pudo preparar ${USERNAME}: ${response.status}`);
  const token = response.json('access_token');
  const existing = total();
  if (existing > ITEMS) fail(`${USERNAME} ya tiene ${existing} items publicos (se esperaban ${ITEMS})`);
  const requests = [];
  for (let i = existing; i < ITEMS; i++) {
    requests.push(['POST', `${BASE_URL}/api/items`,
      { name: `Pieza ${String(i + 1).padStart(3, '0')}`, category: 'Figuras', cost_price: '10.50', quantity: '1', is_public: 'true' },
      { headers: { Authorization: `Bearer ${token}` }, tags: SETUP }]);
  }
  for (let i = 0; i < requests.length; i += BATCH) {
    for (const r of http.batch(requests.slice(i, i + BATCH))) {
      if (r.status !== 201) fail(`No se pudo crear un item: ${r.status}`);
    }
  }
  if (total() !== ITEMS) fail(`${USERNAME} no tiene ${ITEMS} items publicos`);
}

export default function () {
  const response = http.get(`${BASE_URL}/api/showcase/${USERNAME}?page=1&limit=100`, { tags: TAG });
  check(response, {
    'status 200': (r) => r.status === 200,
    'total e items': (r) => r.status === 200 && r.json('total_public_items') === ITEMS && r.json('items').length === ITEMS,
    'sin cost_price': (r) => r.status === 200 && !r.body.includes('cost_price'),
  }, TAG);
  sleep(1);
}
