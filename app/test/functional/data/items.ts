import type { FilePayload } from './images';

export interface ItemData {
  name: string;
  /** Sin valor: no se elige ninguna categoria. */
  category?: string;
  description: string;
  price: string;
  quantity: string;
  isPublic: boolean;
  image?: FilePayload;
}

export const BASE_ITEM: ItemData = {
  name: 'Goku SSJ', category: 'Figuras', description: '', price: '45.50', quantity: '1', isPublic: false,
};

export const item = (changes: Partial<ItemData> = {}): ItemData => ({ ...BASE_ITEM, ...changes });

export const PLACEHOLDER = '/static/placeholder.png';
export const SAVED = 'Ítem guardado';
export const BAD_FORMAT = 'Formato de imagen no soportado';
export const TOO_BIG = 'La imagen supera el máximo de 5 MB';
export const SERVER_FAILURE = 'No se pudo completar la solicitud. Inténtalo de nuevo';
export const fieldError = (field: string) => `Revisa el campo ${field}`;
