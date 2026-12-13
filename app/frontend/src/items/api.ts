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

export type CreateItemResult =
  | { status: "saved" }
  | { status: "unauthorized" }
  | { status: "error"; message: string };

export async function createItem(data: FormData): Promise<CreateItemResult> {
  try {
    const response = await fetch("/api/items", {
      method: "POST",
      headers: { Authorization: `Bearer ${getToken() ?? ""}` },
      body: data,
    });
    if (response.status === 201) return { status: "saved" };
    if (response.status === 401) return { status: "unauthorized" };

    const body = await response.json();
    if (response.status === 400 && typeof body.detail === "string") {
      return { status: "error", message: body.detail };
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

export interface Item {
  id: number;
  name: string;
  category: string;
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
