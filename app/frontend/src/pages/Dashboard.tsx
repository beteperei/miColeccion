import { useEffect, useState } from "react";
import { Link, useNavigate } from "react-router-dom";
import { clearToken, getUsername } from "../auth/session";
import DeleteConfirmModal from "../components/DeleteConfirmModal";
import ItemCard from "../components/ItemCard";
import ItemModal from "../components/ItemModal";
import ShowcaseSettings from "../components/ShowcaseSettings";
import {
  CATEGORIES,
  deleteItem,
  type InventoryQuery,
  type Item,
  PAGE_SIZES,
  SERVER_FAILURE,
} from "../items/api";
import { formatMoney } from "../items/format";
import { useInventory } from "../items/useInventory";

const SEARCH_DELAY_MS = 300;
const SECONDARY_BUTTON =
  "rounded border border-gray-300 bg-white px-4 py-2 text-sm font-medium text-gray-700 hover:bg-gray-100 disabled:opacity-50";
const CONTROL = "mt-1 block w-full rounded border border-gray-300 bg-white px-3 py-2 text-base text-gray-900";
const LABEL = "block text-sm font-medium text-gray-700";
const METRIC = "min-w-0 rounded-lg border border-gray-200 bg-white p-4 shadow-sm";
const METRIC_VALUE = "text-2xl font-bold text-gray-900 [overflow-wrap:anywhere]";

export default function Dashboard() {
  const navigate = useNavigate();
  const [creating, setCreating] = useState(false);
  const [editing, setEditing] = useState<Item | null>(null);
  // `fromEdit`: el borrado se pidio guardando la edicion con cantidad 0.
  const [deleting, setDeleting] = useState<{ item: Item; fromEdit: boolean } | null>(null);
  const [deleteSending, setDeleteSending] = useState(false);
  const [success, setSuccess] = useState("");
  const [actionError, setActionError] = useState("");
  const [searchText, setSearchText] = useState("");
  const [query, setQuery] = useState<InventoryQuery>({
    search: "",
    category: "",
    page: 1,
    limit: 10,
  });
  const [version, setVersion] = useState(0);
  const { inventory, loading, failed } = useInventory(query, version, logout);

  // La busqueda se aplica al dejar de escribir, y solo si el texto util cambio.
  useEffect(() => {
    const search = searchText.trim();
    const timer = setTimeout(() => {
      setQuery((current) =>
        current.search === search ? current : { ...current, search, page: 1 },
      );
    }, SEARCH_DELAY_MS);
    return () => clearTimeout(timer);
  }, [searchText]);

  // Si la pagina pedida quedo vacia (se borro su ultimo item), se muestra la ultima que exista.
  useEffect(() => {
    if (!inventory || loading || inventory.page !== query.page) return;
    if (inventory.items.length === 0 && inventory.total_results > 0 && inventory.page > 1) {
      goToPage(Math.ceil(inventory.total_results / inventory.limit));
    }
  }, [inventory, loading, query.page]);

  function logout() {
    clearToken();
    navigate("/login", { replace: true });
  }

  function openCreate() {
    setSuccess("");
    setActionError("");
    setCreating(true);
  }

  function openEdit(item: Item) {
    setSuccess("");
    setActionError("");
    setEditing(item);
  }

  function askDelete(item: Item, fromEdit: boolean) {
    setSuccess("");
    setActionError("");
    setDeleting({ item, fromEdit });
  }

  async function confirmDelete() {
    if (!deleting) return;
    setDeleteSending(true);
    const result = await deleteItem(deleting.item.id);
    setDeleteSending(false);
    if (result.status === "unauthorized") return logout();
    if (result.status === "error") setActionError(result.message);
    // Tambien tras un error: el item puede haber cambiado en otra sesion.
    if (deleting.fromEdit) setEditing(null);
    setDeleting(null);
    setVersion((current) => current + 1);
  }

  function goToPage(page: number) {
    setQuery((current) => ({ ...current, page }));
  }

  const totalPages = inventory ? Math.ceil(inventory.total_results / inventory.limit) : 0;

  return (
    <main className="min-h-screen bg-gray-50 p-4">
      <header className="mx-auto flex max-w-5xl flex-wrap items-center justify-between gap-3">
        <h1 className="text-2xl font-bold text-gray-900">Mi colección</h1>
        <div className="flex flex-wrap gap-3">
          <Link
            to={`/showcase/${getUsername()}`}
            data-testid="btn-view-showcase"
            className={SECONDARY_BUTTON}
          >
            Ver mi vitrina
          </Link>
          <button type="button" onClick={logout} data-testid="btn-logout" className={SECONDARY_BUTTON}>
            Cerrar sesión
          </button>
        </div>
      </header>
      <ShowcaseSettings onUnauthorized={logout} />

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

        <div className="grid gap-3 sm:grid-cols-3">
          <label className={LABEL}>
            Buscar por nombre
            <input
              type="search"
              data-testid="filter-search-input"
              value={searchText}
              onChange={(event) => setSearchText(event.target.value)}
              className={CONTROL}
            />
          </label>
          <label className={LABEL}>
            Categoría
            <select
              data-testid="filter-category-select"
              value={query.category}
              onChange={(event) =>
                setQuery((current) => ({ ...current, category: event.target.value, page: 1 }))
              }
              className={CONTROL}
            >
              <option value="">Todas las categorías</option>
              {CATEGORIES.map((option) => (
                <option key={option} value={option}>
                  {option}
                </option>
              ))}
            </select>
          </label>
          <label className={LABEL}>
            Ítems por página
            <select
              data-testid="page-size-select"
              value={query.limit}
              onChange={(event) =>
                setQuery((current) => ({ ...current, limit: Number(event.target.value), page: 1 }))
              }
              className={CONTROL}
            >
              {PAGE_SIZES.map((size) => (
                <option key={size} value={size}>
                  {size}
                </option>
              ))}
            </select>
          </label>
        </div>

        {loading && (
          <p role="status" className="text-sm text-gray-600">
            Cargando...
          </p>
        )}
        {(failed || actionError) && (
          <p role="alert" data-testid="dashboard-error-msg" className="text-sm text-red-700">
            {actionError || SERVER_FAILURE}
          </p>
        )}

        {inventory && (
          <>
            <dl className="grid gap-3 sm:grid-cols-2">
              <div className={METRIC}>
                <dt className="text-sm text-gray-600">Total de ítems</dt>
                <dd data-testid="metric-total-items" className={METRIC_VALUE}>
                  {inventory.metrics.total_items}
                </dd>
              </div>
              <div className={METRIC}>
                <dt className="text-sm text-gray-600">Inversión total</dt>
                <dd data-testid="metric-total-investment" className={METRIC_VALUE}>
                  {formatMoney(inventory.metrics.total_investment)}
                </dd>
              </div>
            </dl>

            {inventory.metrics.total_items === 0 ? (
              <p data-testid="dashboard-empty-state" className="text-gray-600">
                Aún no tienes ítems
              </p>
            ) : inventory.total_results === 0 ? (
              <p data-testid="dashboard-no-results" className="text-gray-600">
                No se encontraron ítems
              </p>
            ) : (
              <ul className="grid grid-cols-1 gap-4 sm:grid-cols-2 md:grid-cols-3 lg:grid-cols-4">
                {inventory.items.map((item) => (
                  <ItemCard
                    key={item.id}
                    item={item}
                    onEdit={() => openEdit(item)}
                    onDelete={() => askDelete(item, false)}
                  />
                ))}
              </ul>
            )}

            {totalPages > 1 && (
              <nav aria-label="Paginación" className="flex flex-wrap items-center justify-center gap-3">
                <button
                  type="button"
                  onClick={() => goToPage(inventory.page - 1)}
                  disabled={loading || inventory.page <= 1}
                  data-testid="btn-prev-page"
                  className={SECONDARY_BUTTON}
                >
                  Anterior
                </button>
                <span data-testid="pagination-info" className="text-sm text-gray-700">
                  Página {inventory.page} de {totalPages}
                </span>
                <button
                  type="button"
                  onClick={() => goToPage(inventory.page + 1)}
                  disabled={loading || inventory.page >= totalPages}
                  data-testid="btn-next-page"
                  className={SECONDARY_BUTTON}
                >
                  Siguiente
                </button>
              </nav>
            )}
          </>
        )}
      </section>

      {/* Se monta al abrir: cada apertura empieza con el formulario vacio. */}
      {creating && (
        <ItemModal
          onClose={() => setCreating(false)}
          onSaved={() => {
            setCreating(false);
            setSuccess("Ítem guardado");
            // Recarga metricas y lista con la misma busqueda, categoria, tamano y pagina.
            setVersion((current) => current + 1);
          }}
          onUnauthorized={logout}
        />
      )}
      {editing && (
        <ItemModal
          item={editing}
          onClose={() => setEditing(null)}
          onSaved={() => {
            setEditing(null);
            setSuccess("Ítem guardado");
            setVersion((current) => current + 1);
          }}
          onUnauthorized={logout}
          onZeroQuantity={() => askDelete(editing, true)}
          onStale={() => setVersion((current) => current + 1)}
        />
      )}
      {deleting && (
        <DeleteConfirmModal
          sending={deleteSending}
          onConfirm={() => void confirmDelete()}
          onCancel={() => setDeleting(null)}
        />
      )}
    </main>
  );
}
