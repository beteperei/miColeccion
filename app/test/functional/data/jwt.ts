import { createHmac } from 'node:crypto';
import { JWT_SECRET } from '../config';

const encode = (value: object) => Buffer.from(JSON.stringify(value)).toString('base64url');
const decode = (part: string) => JSON.parse(Buffer.from(part, 'base64url').toString('utf8'));
const sign = (data: string) => createHmac('sha256', JWT_SECRET).update(data).digest('base64url');

export function readToken(token: string) {
  const [header, payload, signature] = token.split('.');
  return {
    header: decode(header),
    payload: decode(payload),
    validSignature: signature === sign(`${header}.${payload}`),
  };
}

/** Token bien firmado cuyo `exp` quedo 1 minuto en el pasado. */
export function expiredToken(): string {
  const data = `${encode({ alg: 'HS256', typ: 'JWT' })}.${encode({
    user_id: 1,
    username: 'ana_01',
    exp: Math.floor(Date.now() / 1000) - 60,
  })}`;
  return `${data}.${sign(data)}`;
}

/** Token HS256 con el contenido y la clave indicados. */
export function signToken(payload: object, secret = JWT_SECRET): string {
  const data = `${encode({ alg: 'HS256', typ: 'JWT' })}.${encode(payload)}`;
  return `${data}.${createHmac('sha256', secret).update(data).digest('base64url')}`;
}
