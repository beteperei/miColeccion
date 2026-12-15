// Llamadas a /api/items y traduccion de sus errores a los mensajes de la interfaz.
import { getToken } from "../auth/session";

export const CATEGORIES = ["Figuras", "Cómics", "Cartas", "Videojuegos", "Otros"];
export const PAGE_SIZES = [5, 10, 25, 50];

// En el orden del formulario: con varios campos invalidos se informa el primero.
const FIELD_NAMES = {
  name: "nombre",
  category: "categoría",
  description: "descripción",
  cost_price: "precio",
  quantity: "cantidad",
  is_public: "visibilidad",
  image: "imagen",
};

export const SERVER_FAILURE = "No se pudo completar la solicitud. Inténtalo de nuevo";

export type SaveItemResult =
  | { status: "saved" }
  | { status: "unauthorized" }
  // `stale`: el item ya no existe o no es del usuario; la lista debe recargarse.
  | { status: "error"; message: string; stale?: boolean };

/** Crea un item (POST) o, con `id`, lo actualiza (PUT). */
export async function saveItem(data: FormData, id?: number): Promise<SaveItemResult> {
  try {
    const response = await fetch(id === undefined ? "/api/items" : `/api/items/${id}`, {
      method: id === undefined ? "POST" : "PUT",
      headers: { Authorization: `Bearer ${getToken() ?? ""}` },
      body: data,
    });
    if (response.status === (id === undefined ? 201 : 200)) return { status: "saved" };
    if (response.status === 401) return { status: "unauthorized" };

    const body = await response.json();
    if (response.status === 400 && typeof body.detail === "string") {
      return { status: "error", message: body.detail };
    }
    if ((response.status === 403 || response.status === 404) && typeof body.detail === "string") {
      return { status: "error", message: body.detail, stale: true };
    }
    if (response.status === 422) {
      const invalid = (body.detail as { loc: unknown[] }[]).map((error) => error.loc.at(-1));
      const field = Object.entries(FIELD_NAMES).find(([name]) => invalid.includes(name));
      if (field) return { status: "error", message: `Revisa el campo ${field[1]}` };
    }
  } catch {
    // Sin conexion o respuesta que no es JSON.
  }
  return { status: "error", message: SERVER_FAILURE };
}

export type DeleteItemResult =
  | { status: "deleted" }
  | { status: "unauthorized" }
  | { status: "error"; message: string };

export async function deleteItem(id: number): Promise<DeleteItemResult> {
  try {
    const response = await fetch(`/api/items/${id}`, {
      method: "DELETE",
      headers: { Authorization: `Bearer ${getToken() ?? ""}` },
    });
    if (response.status === 204) return { status: "deleted" };
    if (response.status === 401) return { status: "unauthorized" };
    if (response.status === 403 || response.status === 404) {
      const body = await response.json();
      if (typeof body.detail === "string") return { status: "error", message: body.detail };
    }
  } catch {
    // Sin conexion o respuesta que no es JSON.
  }
  return { status: "error", message: SERVER_FAILURE };
}

export interface Item {
  id: number;
  name: string;
  category: string;
  description: string | null;
  cost_price: number;
  quantity: number;
  is_public: boolean;
  image_url: string;
}

export interface Inventory {
  metrics: { total_items: number; total_investment: number };
  items: Item[];
  total_results: number;
  page: number;
  limit: number;
}

export interface InventoryQuery {
  search: string;
  category: string;
  page: number;
  limit: number;
}

export type ListItemsResult =
  | { status: "ok"; inventory: Inventory }
  | { status: "unauthorized" }
  | { status: "error" };

export async function listItems(
  query: InventoryQuery,
  signal: AbortSignal,
): Promise<ListItemsResult> {
  const params = new URLSearchParams({ page: String(query.page), limit: String(query.limit) });
  if (query.search) params.set("search", query.search);
  if (query.category) params.set("category", query.category);
  try {
    const response = await fetch(`/api/items?${params}`, {
      headers: { Authorization: `Bearer ${getToken() ?? ""}` },
      signal,
    });
    if (response.status === 200) return { status: "ok", inventory: await response.json() };
    if (response.status === 401) return { status: "unauthorized" };
  } catch {
    // Sin conexion, solicitud cancelada o respuesta que no es JSON.
  }
  return { status: "error" };
}
