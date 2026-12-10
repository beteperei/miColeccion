import { type FormEvent, useState } from "react";
import { Link, useNavigate } from "react-router-dom";
import { type Field, sendAuth } from "../auth/api";
import { saveToken } from "../auth/session";

const INPUTS: Record<Field, { label: string; type: string; inputMode?: "email"; autoComplete: string }> = {
  username: { label: "Nombre de usuario", type: "text", autoComplete: "username" },
  // type="text": con type="email" el navegador puede transformar lo escrito antes de enviarlo.
  email: { label: "Email", type: "text", inputMode: "email", autoComplete: "email" },
  password: { label: "Contraseña", type: "password", autoComplete: "current-password" },
};

interface AuthFormProps {
  endpoint: "register" | "login";
  fields: Field[];
  title: string;
  submitLabel: string;
  link: { to: string; label: string };
}

export default function AuthForm({ endpoint, fields, title, submitLabel, link }: AuthFormProps) {
  const navigate = useNavigate();
  const [values, setValues] = useState<Record<Field, string>>({
    username: "",
    email: "",
    password: "",
  });
  const [error, setError] = useState("");
  const [sending, setSending] = useState(false);

  async function handleSubmit(event: FormEvent) {
    event.preventDefault();
    setError("");
    setSending(true);
    const result = await sendAuth(
      endpoint,
      Object.fromEntries(fields.map((field) => [field, values[field]])),
    );
    if (result.ok) {
      saveToken(result.token);
      navigate("/dashboard", { replace: true });
      return;
    }
    setError(result.message);
    setSending(false);
  }

  return (
    <main className="flex min-h-screen items-center justify-center bg-gray-50 p-4">
      <div className="w-full max-w-sm rounded-lg bg-white p-6 shadow">
        <h1 className="mb-6 text-2xl font-bold text-gray-900">{title}</h1>
        {/* noValidate: solo valida el backend. */}
        <form noValidate onSubmit={handleSubmit} className="space-y-4">
          {fields.map((field) => {
            const { label, ...input } = INPUTS[field];
            return (
              <label key={field} className="block text-sm font-medium text-gray-700">
                {label}
                <input
                  {...input}
                  {...(field === "password" && endpoint === "register"
                    ? { autoComplete: "new-password" }
                    : {})}
                  name={field}
                  autoCapitalize="none"
                  spellCheck={false}
                  data-testid={`auth-${field}-input`}
                  value={values[field]}
                  onChange={(event) => setValues({ ...values, [field]: event.target.value })}
                  className="mt-1 block w-full rounded border border-gray-300 px-3 py-2 text-base text-gray-900"
                />
              </label>
            );
          })}
          {error && (
            <p role="alert" data-testid="auth-error-msg" className="text-sm text-red-700">
              {error}
            </p>
          )}
          <button
            type="submit"
            disabled={sending}
            data-testid="auth-submit-btn"
            className="w-full rounded bg-indigo-600 px-4 py-2 font-medium text-white hover:bg-indigo-700 disabled:cursor-wait disabled:opacity-60"
          >
            {sending ? "Enviando..." : submitLabel}
          </button>
        </form>
        <Link to={link.to} className="mt-4 inline-block text-sm text-indigo-700 underline">
          {link.label}
        </Link>
      </div>
    </main>
  );
}
