import { useEffect, useState } from "react";
import { useParams } from "react-router-dom";
import { SERVER_FAILURE } from "../items/api";
import { getShowcase, SHOWCASE_PAGE_SIZE, type Showcase as ShowcaseData } from "../showcase/api";

const NAV_BUTTON =
  "rounded border border-gray-300 bg-white px-4 py-2 text-sm font-medium text-gray-700 hover:bg-gray-100 disabled:opacity-50";

type State =
  | { status: "loading" }
  | { status: "ok"; showcase: ShowcaseData }
  | { status: "not-found" }
  | { status: "error" };

/** Pagina publica: no usa el token ni redirige a /login. */
export default function Showcase() {
  const { username = "" } = useParams();
  const [page, setPage] = useState(1);
  const [state, setState] = useState<State>({ status: "loading" });

  // Otro usuario en la URL vuelve a la primera pagina.
  useEffect(() => setPage(1), [username]);

  useEffect(() => {
    const controller = new AbortController();
    setState({ status: "loading" });
    void getShowcase(username, page, controller.signal).then((result) => {
      if (controller.signal.aborted) return;
      setState(result.status === "ok" ? { status: "ok", showcase: result.showcase } : result);
    });
    return () => controller.abort();
  }, [username, page]);

  const showcase = state.status === "ok" ? state.showcase : null;
  const totalPages = showcase ? Math.ceil(showcase.total_public_items / SHOWCASE_PAGE_SIZE) : 0;

  return (
    <main className="min-h-screen bg-gray-50 p-4">
      <div className="mx-auto max-w-6xl space-y-4">
        {showcase && (
          <h1 className="text-2xl font-bold text-gray-900 [overflow-wrap:anywhere]">
            Vitrina de{" "}
            <span data-testid="showcase-header-username">{showcase.username}</span>
          </h1>
        )}
        {state.status === "loading" && (
          <p role="status" className="text-sm text-gray-600">
            Cargando...
          </p>
        )}
        {state.status === "error" && (
          <p role="alert" data-testid="showcase-error-msg" className="text-sm text-red-700">
            {SERVER_FAILURE}
          </p>
        )}
        {state.status === "not-found" && (
          <p data-testid="showcase-not-found" className="text-gray-700">
            Vitrina no encontrada
          </p>
        )}
        {showcase && showcase.total_public_items === 0 && (
          <p data-testid="showcase-empty-state" className="text-gray-600">
            Este coleccionista aún no tiene ítems públicos
          </p>
        )}
        {showcase && showcase.items.length > 0 && (
          <ul className="grid grid-cols-1 gap-4 sm:grid-cols-2 md:grid-cols-3 lg:grid-cols-4">
            {showcase.items.map((item) => (
              <li
                key={item.id}
                data-testid={`showcase-item-card-${item.id}`}
                className="flex min-w-0 flex-col overflow-hidden rounded-lg border border-gray-200 bg-white shadow-sm"
              >
                <img
                  src={item.image_url}
                  alt={item.name}
                  data-testid={`showcase-item-image-${item.id}`}
                  className="aspect-square w-full bg-gray-100 object-contain"
                />
                {/* overflow-wrap: un texto sin espacios no ensancha la tarjeta. */}
                <div className="space-y-1 p-3 text-sm text-gray-600 [overflow-wrap:anywhere]">
                  <h2
                    data-testid={`showcase-item-name-${item.id}`}
                    className="text-base font-semibold text-gray-900"
                  >
                    {item.name}
                  </h2>
                  <p data-testid={`showcase-item-category-${item.id}`}>{item.category}</p>
                  {item.description !== null && (
                    <p
                      data-testid={`showcase-item-description-${item.id}`}
                      className="whitespace-pre-line"
                    >
                      {item.description}
                    </p>
                  )}
                  {item.quantity !== undefined && (
                    <p data-testid={`showcase-item-quantity-${item.id}`}>
                      Cantidad: {item.quantity}
                    </p>
                  )}
                </div>
              </li>
            ))}
          </ul>
        )}
        {showcase && totalPages > 1 && (
          <nav aria-label="Paginación" className="flex flex-wrap items-center justify-center gap-3">
            <button
              type="button"
              onClick={() => setPage(page - 1)}
              disabled={page <= 1}
              data-testid="showcase-prev-page"
              className={NAV_BUTTON}
            >
              Anterior
            </button>
            <span data-testid="showcase-pagination-info" className="text-sm text-gray-700">
              Página {page} de {totalPages}
            </span>
            <button
              type="button"
              onClick={() => setPage(page + 1)}
              disabled={page >= totalPages}
              data-testid="showcase-next-page"
              className={NAV_BUTTON}
            >
              Siguiente
            </button>
          </nav>
        )}
      </div>
    </main>
  );
}
