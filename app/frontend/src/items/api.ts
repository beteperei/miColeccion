// Llamada a POST /api/items y traduccion de sus errores a los mensajes de la interfaz.
import { getToken } from "../auth/session";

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

const SERVER_FAILURE = "No se pudo completar la solicitud. Inténtalo de nuevo";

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
