// Llamadas a /api/showcase y /api/me/showcase-settings.
import { getToken } from "../auth/session";

export const SHOWCASE_PAGE_SIZE = 50;

export interface ShowcaseItem {
  id: number;
  name: string;
  category: string;
  description: string | null;
  image_url: string;
  // Ausente cuando el dueno oculta la cantidad.
  quantity?: number;
}

export interface Showcase {
  username: string;
  total_public_items: number;
  items: ShowcaseItem[];
}

export type ShowcaseResult =
  | { status: "ok"; showcase: Showcase }
  | { status: "not-found" }
  | { status: "error" };

export async function getShowcase(
  username: string,
  page: number,
  signal: AbortSignal,
): Promise<ShowcaseResult> {
  const params = new URLSearchParams({ page: String(page), limit: String(SHOWCASE_PAGE_SIZE) });
  try {
    const response = await fetch(`/api/showcase/${encodeURIComponent(username)}?${params}`, {
      signal,
    });
    if (response.status === 200) return { status: "ok", showcase: await response.json() };
    if (response.status === 404) return { status: "not-found" };
  } catch {
    // Sin conexion, solicitud cancelada o respuesta que no es JSON.
  }
  return { status: "error" };
}

export type SettingsResult =
  | { status: "ok"; showQuantity: boolean }
  | { status: "unauthorized" }
  | { status: "error" };

async function sendSettings(method: "GET" | "PUT", showQuantity?: boolean): Promise<SettingsResult> {
  const headers: Record<string, string> = { Authorization: `Bearer ${getToken() ?? ""}` };
  if (method === "PUT") headers["Content-Type"] = "application/json";
  try {
    const response = await fetch("/api/me/showcase-settings", {
      method,
      headers,
      body: method === "PUT" ? JSON.stringify({ show_quantity: showQuantity }) : undefined,
    });
    if (response.status === 401) return { status: "unauthorized" };
    if (response.status === 200) {
      const body = await response.json();
      if (typeof body.show_quantity === "boolean") {
        return { status: "ok", showQuantity: body.show_quantity };
      }
    }
  } catch {
    // Sin conexion o respuesta que no es JSON.
  }
  return { status: "error" };
}

export const getSettings = () => sendSettings("GET");
export const saveSettings = (showQuantity: boolean) => sendSettings("PUT", showQuantity);
