import path from 'node:path';

export const BASE_URL = process.env.BASE_URL ?? 'http://localhost:5173';
export const API_URL = process.env.API_URL ?? 'http://localhost:8000';
export const JWT_SECRET = process.env.JWT_SECRET ?? 'dev-only-jwt-secret-no-usar-en-produccion';
export const POSTGRES_USER = process.env.POSTGRES_USER ?? 'micoleccion';
export const POSTGRES_DB = process.env.POSTGRES_DB ?? 'micoleccion';
export const ALLOW_DB_TRUNCATE = process.env.ALLOW_DB_TRUNCATE === '1';
export const COMPOSE_FILE = path.resolve(__dirname, '../../docker-compose.yml');

const LOCAL_HOSTS = ['localhost', '127.0.0.1', '[::1]'];
export const IS_LOCAL = [BASE_URL, API_URL].every((url) => LOCAL_HOSTS.includes(new URL(url).hostname));
