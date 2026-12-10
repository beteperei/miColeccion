export interface User {
  username: string;
  email: string;
  password: string;
}

export const ANA: User = { username: 'ana_01', email: 'ana@example.com', password: 'Clave123' };

/** Email de formato valido: parte local de 64 y etiquetas de dominio de hasta 63. */
export function emailOfLength(length: number): string {
  const email = `${'a'.repeat(64)}@${'b'.repeat(63)}.${'c'.repeat(63)}.${'d'.repeat(length - 197)}.com`;
  if (email.length !== length) throw new Error(`Longitud inesperada: ${email.length}`);
  return email;
}
