import { useState } from "react";
import { useNavigate } from "react-router-dom";
import { clearToken } from "../auth/session";
import ItemModal from "../components/ItemModal";

// Pagina provisional hasta RF-03.
export default function Dashboard() {
  const navigate = useNavigate();
  const [creating, setCreating] = useState(false);
  const [success, setSuccess] = useState("");

  function logout() {
    clearToken();
    navigate("/login", { replace: true });
  }

  function openCreate() {
    setSuccess("");
    setCreating(true);
  }

  return (
    <main className="min-h-screen bg-gray-50 p-4">
      <header className="mx-auto flex max-w-5xl flex-wrap items-center justify-between gap-3">
        <h1 className="text-2xl font-bold text-gray-900">Mi colección</h1>
        <button
          type="button"
          onClick={logout}
          data-testid="btn-logout"
          className="rounded border border-gray-300 bg-white px-4 py-2 text-sm font-medium text-gray-700 hover:bg-gray-100"
        >
          Cerrar sesión
        </button>
      </header>
      <section className="mx-auto mt-6 max-w-5xl space-y-4">
        <button
          type="button"
          onClick={openCreate}
          data-testid="btn-open-create-modal"
          className="rounded bg-indigo-600 px-4 py-2 font-medium text-white hover:bg-indigo-700"
        >
          Agregar ítem
        </button>
        {success && (
          <p role="status" data-testid="item-success-msg" className="text-sm text-green-700">
            {success}
          </p>
        )}
        <p className="text-gray-600">Tu inventario estará disponible pronto.</p>
      </section>
      {/* Se monta al abrir: cada apertura empieza con el formulario vacio. */}
      {creating && (
        <ItemModal
          onClose={() => setCreating(false)}
          onSaved={() => {
            setCreating(false);
            setSuccess("Ítem guardado");
          }}
          onUnauthorized={logout}
        />
      )}
    </main>
  );
}
