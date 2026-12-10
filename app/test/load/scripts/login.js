import http from 'k6/http';
import { check, fail, sleep } from 'k6';
import { BASE_URL, checkTarget, JSON_HEADERS, options as buildOptions, PASSWORD, register, runId } from '../config.js';

const TAGS = { endpoint: 'login' };
const USERS = 50;

export const options = buildOptions('login');

export function setup() {
  checkTarget();
  const run = runId();
  const users = [];
  for (let i = 0; i < USERS; i++) {
    const username = `l${run}_${i}`;
    const response = register(username, { endpoint: 'setup' });
    if (response.status !== 201) fail(`No se pudo crear ${username}: ${response.status}`);
    users.push(username);
  }
  return { users };
}

export default function ({ users }) {
  const username = users[(__VU - 1) % users.length];
  const response = http.post(
    `${BASE_URL}/api/auth/login`,
    JSON.stringify({ email: `${username}@example.com`, password: PASSWORD }),
    { headers: JSON_HEADERS, tags: TAGS },
  );
  check(response, {
    'status 200': (r) => r.status === 200,
    'username y token': (r) =>
      r.status === 200 && r.json('username') === username && !!r.json('access_token'),
  }, TAGS);
  sleep(1);
}
