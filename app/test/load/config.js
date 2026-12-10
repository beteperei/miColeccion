import http from 'k6/http';
import { fail } from 'k6';

export const BASE_URL = __ENV.BASE_URL || 'http://localhost:8000';
export const PASSWORD = 'Clave123';
export const JSON_HEADERS = { 'Content-Type': 'application/json' };

const SCENARIOS = {
  smoke: { executor: 'constant-vus', vus: 1, duration: '30s' },
  load: {
    executor: 'ramping-vus',
    startVUs: 0,
    stages: [
      { duration: '30s', target: 50 },
      { duration: '2m', target: 50 },
      { duration: '10s', target: 0 },
    ],
  },
};

export function options(endpoint) {
  const name = __ENV.SCENARIO || 'smoke';
  if (!SCENARIOS[name]) throw new Error(`SCENARIO desconocido: ${name}`);
  const tag = `{endpoint:${endpoint}}`;
  return {
    scenarios: { [name]: SCENARIOS[name] },
    setupTimeout: '3m',
    summaryTrendStats: ['avg', 'min', 'med', 'p(95)', 'max'],
    // Solo cuentan las peticiones del escenario, no las de preparacion.
    thresholds: {
      [`http_req_duration${tag}`]: ['p(95)<1000'],
      [`http_req_failed${tag}`]: ['rate<0.01'],
      [`checks${tag}`]: ['rate>0.99'],
      [`http_reqs${tag}`]: ['count>0'],
    },
  };
}

/** Solo entornos locales; host.docker.internal es el equipo visto desde el contenedor de k6. */
export function checkTarget() {
  if (!/^https?:\/\/(localhost|127\.0\.0\.1|host\.docker\.internal)(:\d+)?$/.test(BASE_URL)) {
    fail(`Solo se permite un entorno local: ${BASE_URL}`);
  }
  // GET /api/health llega con RF-06.
  if (http.get(`${BASE_URL}/openapi.json`).status !== 200) fail(`La API no responde en ${BASE_URL}`);
}

/** Prefijo distinto en cada ejecucion para no chocar con usuarios anteriores. */
export const runId = () => Date.now().toString(36);

export function register(username, tags) {
  return http.post(
    `${BASE_URL}/api/auth/register`,
    JSON.stringify({ username, email: `${username}@example.com`, password: PASSWORD }),
    { headers: JSON_HEADERS, tags },
  );
}
