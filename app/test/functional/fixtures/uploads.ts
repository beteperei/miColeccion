import { execFileSync } from 'node:child_process';
import { COMPOSE_FILE, IS_LOCAL } from '../config';

const compose = (...args: string[]) =>
  execFileSync('docker', ['compose', '-f', COMPOSE_FILE, 'exec', '-T', 'backend', ...args], {
    stdio: 'pipe', timeout: 60_000, encoding: 'utf8',
  });

/** Nombres de los archivos guardados en /uploads. */
export const listUploads = (): string[] => compose('ls', '-1A', '/uploads').split('\n').filter(Boolean).sort();

/** Borra solo los archivos indicados (los creados por una prueba). */
export function deleteUploads(names: string[]): void {
  if (!IS_LOCAL) throw new Error('No se borran archivos en un host no local');
  const paths = names.filter((name) => name !== 'placeholder.png').map((name) => `/uploads/${name}`);
  if (paths.length) compose('rm', '-f', '--', ...paths);
}
