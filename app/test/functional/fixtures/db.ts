import { execFileSync } from 'node:child_process';
import { COMPOSE_FILE, IS_LOCAL, POSTGRES_DB, POSTGRES_USER } from '../config';

export function truncateUsers(): void {
  execFileSync('docker', [
    'compose', '-f', COMPOSE_FILE, 'exec', '-T', 'db',
    'psql', '-U', POSTGRES_USER, '-d', POSTGRES_DB, '-v', 'ON_ERROR_STOP=1',
    '-c', 'truncate table users restart identity cascade',
  ], { stdio: 'pipe', timeout: 60_000 });
}

/** Baja logica: no hay endpoint para desactivar usuarios (RF-01 seccion 2). */
export function deactivateUser(username: string): void {
  if (!IS_LOCAL) throw new Error('No se modifican datos en un host no local');
  const name = username.replace(/'/g, "''");
  const output = execFileSync('docker', [
    'compose', '-f', COMPOSE_FILE, 'exec', '-T', 'db',
    'psql', '-U', POSTGRES_USER, '-d', POSTGRES_DB, '-v', 'ON_ERROR_STOP=1',
    '-Atc', `update users set is_active = false where username = '${name}' returning id`,
  ], { stdio: 'pipe', timeout: 60_000, encoding: 'utf8' });
  if (!/^\d+$/m.test(output)) throw new Error(`No existe el usuario a desactivar: ${username}`);
}

/** Filas de `items`: tras un rechazo no debe haber ninguna (cada prueba empieza sin datos). */
export function countItems(): number {
  const output = execFileSync('docker', [
    'compose', '-f', COMPOSE_FILE, 'exec', '-T', 'db',
    'psql', '-U', POSTGRES_USER, '-d', POSTGRES_DB, '-v', 'ON_ERROR_STOP=1',
    '-Atc', 'select count(*) from items',
  ], { stdio: 'pipe', timeout: 60_000, encoding: 'utf8' });
  return Number(output.trim());
}
