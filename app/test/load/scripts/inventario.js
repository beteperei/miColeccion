import http from 'k6/http';
import { check, fail, sleep } from 'k6';
import { BASE_URL, checkTarget, options as buildOptions, register, runId } from '../config.js';

// GET /api/items. Las iteraciones alternan entre listado y filtros; cada grupo se mide por separado.
const LISTING = { endpoint: 'inventario_listado' };
const FILTERS = { endpoint: 'inventario_filtros' };
const USERS = 10;
const ITEMS = 100;
const BATCH = 20;
const CATEGORIES = ['Figuras', 'Cómics', 'Cartas', 'Videojuegos', 'Otros'];

// [consulta, items de la pagina, total_results]
const LISTING_QUERIES = [['', 10, 100], ['?page=2&limit=50', 50, 100]];
const FILTER_QUERIES = [
  ['?search=goku', 10, 30],
  ['?category=Figuras', 10, 20],
  ['?search=goku&category=Figuras', 6, 6],
];

const base = buildOptions(LISTING.endpoint);
export const options = {
  ...base,
  thresholds: { ...base.thresholds, ...buildOptions(FILTERS.endpoint).thresholds },
};

const auth = (token) => ({ Authorization: `Bearer ${token}` });

function createItems(token) {
  const requests = [];
  for (let i = 0; i < ITEMS; i++) {
    const name = `${i < 30 ? 'Goku' : 'Item'} ${String(i + 1).padStart(3, '0')}`;
    requests.push(['POST', `${BASE_URL}/api/items`,
      { name, category: CATEGORIES[i % CATEGORIES.length], cost_price: '10.50' },
      { headers: auth(token), tags: { endpoint: 'setup' } }]);
  }
  for (let i = 0; i < requests.length; i += BATCH) {
    for (const response of http.batch(requests.slice(i, i + BATCH))) {
      if (response.status !== 201) fail(`No se pudo crear un item: ${response.status}`);
    }
  }
}

export function setup() {
  checkTarget();
  const run = runId();
  const users = [];
  for (let i = 0; i < USERS; i++) {
    const username = `d${run}_${i}`;
    const response = register(username, { endpoint: 'setup' });
    if (response.status !== 201) fail(`No se pudo crear ${username}: ${response.status}`);
    const token = response.json('access_token');
    createItems(token);
    // No se mide si el inventario no tiene el volumen esperado.
    const inventory = http.get(`${BASE_URL}/api/items`, { headers: auth(token), tags: { endpoint: 'setup' } });
    if (inventory.status !== 200 || inventory.json('total_results') !== ITEMS) {
      fail(`${username} no tiene ${ITEMS} items: ${inventory.status}`);
    }
    users.push(token);
  }
  return { users };
}

export default function ({ users }) {
  const filtering = __ITER % 2 === 1;
  const tags = filtering ? FILTERS : LISTING;
  const queries = filtering ? FILTER_QUERIES : LISTING_QUERIES;
  const [query, size, total] = queries[Math.floor(__ITER / 2) % queries.length];
  const response = http.get(`${BASE_URL}/api/items${query}`, {
    headers: auth(users[(__VU - 1) % users.length]),
    tags,
  });
  check(response, {
    'status 200': (r) => r.status === 200,
    'items y total_results': (r) =>
      r.status === 200 && r.json('items').length === size && r.json('total_results') === total,
    'metricas de todo el inventario': (r) => r.status === 200 &&
      r.json('metrics.total_items') === ITEMS && r.json('metrics.total_investment') === 1050,
  }, tags);
  sleep(1);
}
