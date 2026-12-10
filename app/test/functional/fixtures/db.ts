import { execFileSync } from 'node:child_process';
import { COMPOSE_FILE, POSTGRES_DB, POSTGRES_USER } from '../config';

export function truncateUsers(): void {
  execFileSync('docker', [
    'compose', '-f', COMPOSE_FILE, 'exec', '-T', 'db',
    'psql', '-U', POSTGRES_USER, '-d', POSTGRES_DB, '-v', 'ON_ERROR_STOP=1',
    '-c', 'truncate table users restart identity cascade',
  ], { stdio: 'pipe', timeout: 60_000 });
}
