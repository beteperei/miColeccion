import http from 'k6/http';
import { check, fail, sleep } from 'k6';
import { BASE_URL, checkTarget, options as buildOptions, register, runId } from '../config.js';

// PUT y DELETE /api/items/{id} (RF-04). Cada iteracion crea un item (preparacion, no se mide),
// lo edita (medido como "edicion") y lo elimina (medido como "eliminacion").
const EDIT = { endpoint: 'edicion' };
const REMOVE = { endpoint: 'eliminacion' };
const USERS = 10;

const base = buildOptions(EDIT.endpoint);
const extra = buildOptions(REMOVE.endpoint);
// Umbrales propuestos por QA, pendientes de aprobacion: p99 < 2000 ms ademas del p95 y la tasa de error de config.js.
const p99 = (tag) => ({ [`http_req_duration{endpoint:${tag}}`]: ['p(95)<1000', 'p(99)<2000'] });
export const options = {
  ...base,
  summaryTrendStats: ['avg', 'min', 'med', 'p(95)', 'p(99)', 'max'],
  thresholds: { ...base.thresholds, ...extra.thresholds, ...p99('edicion'), ...p99('eliminacion') },
};

const auth = (token) => ({ Authorization: `Bearer ${token}` });

export function setup() {
  checkTarget();
  const run = runId();
  const users = [];
  for (let i = 0; i < USERS; i++) {
    const username = `e${run}_${i}`;
    const response = register(username, { endpoint: 'setup' });
    if (response.status !== 201) fail(`No se pudo crear ${username}: ${response.status}`);
    users.push(response.json('access_token'));
  }
  return { users };
}

export default function ({ users }) {
  const token = users[(__VU - 1) % users.length];
  const created = http.post(`${BASE_URL}/api/items`,
    { name: `Goku ${__VU}-${__ITER}`, category: 'Figuras', cost_price: '10.50', quantity: '2' },
    { headers: auth(token), tags: { endpoint: 'setup' } });
  if (created.status !== 201) fail(`No se pudo crear el item de la iteracion: ${created.status}`);
  const id = created.json('id');

  const edited = http.put(`${BASE_URL}/api/items/${id}`,
    { name: 'Goku SSJ', description: 'Edición 2', cost_price: '60.50', quantity: '3', is_public: 'true' },
    { headers: auth(token), tags: EDIT });
  check(edited, {
    'status 200': (r) => r.status === 200,
    'valores nuevos': (r) => r.status === 200 && r.json('id') === id && r.json('name') === 'Goku SSJ'
      && r.json('cost_price') === 60.5 && r.json('quantity') === 3 && r.json('is_public') === true,
  }, EDIT);

  const removed = http.del(`${BASE_URL}/api/items/${id}`, null, { headers: auth(token), tags: REMOVE });
  check(removed, {
    'status 204': (r) => r.status === 204,
    'sin cuerpo': (r) => r.body === null || r.body === '',
  }, REMOVE);
  sleep(1);
}
