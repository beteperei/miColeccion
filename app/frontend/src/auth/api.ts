// Llamadas a /api/auth y traduccion de sus errores a los mensajes de la interfaz.
export type Field = "username" | "email" | "password";

const FIELD_NAMES: Record<Field, string> = {
  username: "nombre de usuario",
  email: "email",
  password: "contraseña",
};

const SERVER_FAILURE = "No se pudo completar la solicitud. Inténtalo de nuevo";

export type AuthResult = { ok: true; token: string } | { ok: false; message: string };

/** `values` va en el orden del formulario: con varios campos invalidos se informa el primero. */
export async function sendAuth(
  endpoint: "register" | "login",
  values: Partial<Record<Field, string>>,
): Promise<AuthResult> {
  try {
    const response = await fetch(`/api/auth/${endpoint}`, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify(values),
    });
    const body = await response.json();

    if (response.ok && typeof body.access_token === "string") {
      return { ok: true, token: body.access_token };
    }
    if ((response.status === 400 || response.status === 401) && typeof body.detail === "string") {
      return { ok: false, message: body.detail };
    }
    if (response.status === 422) {
      const invalid = (body.detail as { loc: unknown[] }[]).map((error) => error.loc.at(-1));
      const field = (Object.keys(values) as Field[]).find((name) => invalid.includes(name));
      if (field) return { ok: false, message: `Revisa el campo ${FIELD_NAMES[field]}` };
    }
  } catch {
    // Sin conexion o respuesta que no es JSON.
  }
  return { ok: false, message: SERVER_FAILURE };
}
