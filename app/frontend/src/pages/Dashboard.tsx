import { useNavigate } from "react-router-dom";
import { clearToken } from "../auth/session";

// Pagina provisional hasta RF-03.
export default function Dashboard() {
  const navigate = useNavigate();

  function logout() {
    clearToken();
    navigate("/login", { replace: true });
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
      <p className="mx-auto mt-6 max-w-5xl text-gray-600">Tu inventario estará disponible pronto.</p>
    </main>
  );
}
