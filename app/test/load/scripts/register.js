import { check, sleep } from 'k6';
import { checkTarget, options as buildOptions, register, runId } from '../config.js';

const TAGS = { endpoint: 'register' };

export const options = buildOptions('register');

export function setup() {
  checkTarget();
  return { run: runId() };
}

export default function ({ run }) {
  const username = `r${run}_${__VU}_${__ITER}`;
  const response = register(username, TAGS);
  check(response, {
    'status 201': (r) => r.status === 201,
    'username y token': (r) =>
      r.status === 201 && r.json('username') === username && !!r.json('access_token'),
  }, TAGS);
  sleep(1);
}
