import { randomBytes } from 'node:crypto';
import { crc32, deflateSync } from 'node:zlib';
import type { Page } from '@playwright/test';

export const MB = 1024 * 1024;
export const MAX_BYTES = 5 * MB;

export interface FilePayload {
  name: string;
  mimeType: string;
  buffer: Buffer;
}

export const file = (name: string, buffer: Buffer, mimeType = 'application/octet-stream'): FilePayload =>
  ({ name, buffer, mimeType });

const uint32 = (value: number, littleEndian = false) => {
  const out = Buffer.alloc(4);
  if (littleEndian) out.writeUInt32LE(value);
  else out.writeUInt32BE(value);
  return out;
};

function pngChunk(kind: string, data: Buffer): Buffer {
  const body = Buffer.concat([Buffer.from(kind, 'ascii'), data]);
  return Buffer.concat([uint32(data.length), body, uint32(crc32(body))]);
}

/** PNG en escala de grises; `noise` evita que se comprima. */
export function png({ width = 32, height = 32, gray = 100, noise = false } = {}): Buffer {
  const raw = Buffer.alloc((width + 1) * height, gray);
  for (let row = 0; row < height; row += 1) {
    const start = row * (width + 1);
    raw[start] = 0; // sin filtro
    if (noise) randomBytes(width).copy(raw, start + 1);
  }
  const header = Buffer.concat([uint32(width), uint32(height), Buffer.from([8, 0, 0, 0, 0])]);
  return Buffer.concat([
    Buffer.from([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a]),
    pngChunk('IHDR', header),
    pngChunk('IDAT', deflateSync(raw)),
    pngChunk('IEND', Buffer.alloc(0)),
  ]);
}

/** PNG valido de ese peso exacto, mediante un bloque auxiliar antes de IEND. */
export function pngOfSize(total: number): Buffer {
  const content = png();
  const chunk = pngChunk('qaPd', randomBytes(total - content.length - 12));
  return Buffer.concat([content.subarray(0, -12), chunk, content.subarray(-12)]);
}

export const truncatedPng = (): Buffer => {
  const content = png({ width: 64, height: 64, noise: true });
  return content.subarray(0, Math.floor(content.length / 2));
};

export const GIF = Buffer.from('R0lGODlhAQABAIAAAP8AAP///yH5BAAAAAAALAAAAAABAAEAAAICRAEAOw==', 'base64');

/** JPEG con coordenadas GPS en sus metadatos EXIF. */
export const JPEG_WITH_GPS = Buffer.from('/9j/4AAQSkZJRgABAQAAAQABAAD/4QCIRXhpZgAATU0AKgAAAAgAAYglAAQAAAABAAAAGgAAAAAABAABAAIAAAACUwAAAAACAAUAAAADAAAAUAADAAIAAAACVwAAAAAEAAUAAAADAAAAaAAAAAAAAAAMAAAAAQAAAAIAAAABAAAALwAAAAEAAABNAAAAAQAAAAEAAAABAAAAKgAAAAH/2wBDAAgGBgcGBQgHBwcJCQgKDBQNDAsLDBkSEw8UHRofHh0aHBwgJC4nICIsIxwcKDcpLDAxNDQ0Hyc5PTgyPC4zNDL/2wBDAQkJCQwLDBgNDRgyIRwhMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjL/wAARCAAgACADASIAAhEBAxEB/8QAHwAAAQUBAQEBAQEAAAAAAAAAAAECAwQFBgcICQoL/8QAtRAAAgEDAwIEAwUFBAQAAAF9AQIDAAQRBRIhMUEGE1FhByJxFDKBkaEII0KxwRVS0fAkM2JyggkKFhcYGRolJicoKSo0NTY3ODk6Q0RFRkdISUpTVFVWV1hZWmNkZWZnaGlqc3R1dnd4eXqDhIWGh4iJipKTlJWWl5iZmqKjpKWmp6ipqrKztLW2t7i5usLDxMXGx8jJytLT1NXW19jZ2uHi4+Tl5ufo6erx8vP09fb3+Pn6/8QAHwEAAwEBAQEBAQEBAQAAAAAAAAECAwQFBgcICQoL/8QAtREAAgECBAQDBAcFBAQAAQJ3AAECAxEEBSExBhJBUQdhcRMiMoEIFEKRobHBCSMzUvAVYnLRChYkNOEl8RcYGRomJygpKjU2Nzg5OkNERUZHSElKU1RVVldYWVpjZGVmZ2hpanN0dXZ3eHl6goOEhYaHiImKkpOUlZaXmJmaoqOkpaanqKmqsrO0tba3uLm6wsPExcbHyMnK0tPU1dbX2Nna4uPk5ebn6Onq8vP09fb3+Pn6/9oADAMBAAIRAxEAPwDkKKKK8U/TAooooAKKKKACiiigD//Z', 'base64');

/** JPEG o WebP real, codificado por el propio navegador. */
export async function encodeInBrowser(page: Page, mimeType: 'image/jpeg' | 'image/webp'): Promise<Buffer> {
  const url = await page.evaluate((type) => {
    const canvas = document.createElement('canvas');
    canvas.width = 32;
    canvas.height = 32;
    const context = canvas.getContext('2d')!;
    context.fillStyle = '#c81e1e';
    context.fillRect(0, 0, 32, 32);
    return canvas.toDataURL(type);
  }, mimeType);
  if (!url.startsWith(`data:${mimeType}`)) throw new Error(`El navegador no codifica ${mimeType}`);
  return Buffer.from(url.split(',')[1], 'base64');
}

/** Rellena un JPEG con segmentos de comentario hasta el peso exacto. */
export function padJpeg(content: Buffer, total: number): Buffer {
  const comments: Buffer[] = [];
  let missing = total - content.length;
  while (missing > 0) {
    let size = Math.min(missing, 65537);
    if (missing - size > 0 && missing - size < 4) size -= 4;
    const segment = Buffer.alloc(size, 'x');
    segment.writeUInt16BE(0xfffe, 0);
    segment.writeUInt16BE(size - 2, 2);
    comments.push(segment);
    missing -= size;
  }
  return Buffer.concat([content.subarray(0, 2), ...comments, content.subarray(2)]);
}

/** Agrega a un WebP un bloque RIFF desconocido hasta el peso exacto. */
export function padWebp(content: Buffer, total: number): Buffer {
  const size = total - content.length - 8;
  const body = Buffer.concat([content.subarray(8), Buffer.from('qaPd'), uint32(size, true), Buffer.alloc(size)]);
  return Buffer.concat([Buffer.from('RIFF'), uint32(body.length, true), body]);
}
