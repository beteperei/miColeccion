// Sesion: hay sesion si el token guardado es un JWT legible y su `exp` no ha pasado.
// La firma solo la puede comprobar el backend.
const TOKEN_KEY = "access_token";

export function saveToken(token: string): void {
  localStorage.setItem(TOKEN_KEY, token);
}

export function getToken(): string | null {
  return localStorage.getItem(TOKEN_KEY);
}

export function clearToken(): void {
  localStorage.removeItem(TOKEN_KEY);
}

/** Un token vencido o ilegible se borra y cuenta como sin sesion. */
export function hasSession(): boolean {
  const token = localStorage.getItem(TOKEN_KEY);
  if (token === null) return false;
  if (isCurrent(token)) return true;
  clearToken();
  return false;
}

/** Nombre del usuario segun el token; vacio si no hay uno legible. */
export function getUsername(): string {
  try {
    const { username } = decodePart(getToken()?.split(".")[1] ?? "");
    return typeof username === "string" ? username : "";
  } catch {
    return "";
  }
}

function isCurrent(token: string): boolean {
  const parts = token.split(".");
  if (parts.length !== 3) return false;
  try {
    decodePart(parts[0]);
    const { exp } = decodePart(parts[1]);
    return typeof exp === "number" && exp * 1000 > Date.now();
  } catch {
    return false;
  }
}

function decodePart(part: string): Record<string, unknown> {
  const decoded: unknown = JSON.parse(atob(part.replace(/-/g, "+").replace(/_/g, "/")));
  if (typeof decoded !== "object" || decoded === null) throw new Error("Parte de JWT invalida");
  return decoded as Record<string, unknown>;
}
