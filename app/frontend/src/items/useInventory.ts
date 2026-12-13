import { useEffect, useRef, useState } from "react";
import { type Inventory, type InventoryQuery, listItems } from "./api";

/**
 * Carga la pagina pedida del inventario. Mientras llega la respuesta se conserva la anterior;
 * una respuesta atrasada se descarta. Con `version` se vuelve a pedir la misma consulta.
 */
export function useInventory(
  query: InventoryQuery,
  version: number,
  onUnauthorized: () => void,
) {
  const [inventory, setInventory] = useState<Inventory | null>(null);
  const [loading, setLoading] = useState(true);
  const [failed, setFailed] = useState(false);
  // En una referencia: cambiar la funcion no debe repetir la solicitud.
  const unauthorized = useRef(onUnauthorized);
  unauthorized.current = onUnauthorized;

  useEffect(() => {
    const controller = new AbortController();
    setLoading(true);
    setFailed(false);
    void listItems(query, controller.signal).then((result) => {
      if (controller.signal.aborted) return;
      if (result.status === "unauthorized") return unauthorized.current();
      setInventory(result.status === "ok" ? result.inventory : null);
      setFailed(result.status === "error");
      setLoading(false);
    });
    return () => controller.abort();
  }, [query, version]);

  return { inventory, loading, failed };
}
