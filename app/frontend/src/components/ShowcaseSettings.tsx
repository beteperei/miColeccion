import { useEffect, useRef, useState } from "react";
import { SERVER_FAILURE } from "../items/api";
import { getSettings, saveSettings } from "../showcase/api";

/** Interruptor `show_quantity`: aplica a todos los items de la vitrina del usuario. */
export default function ShowcaseSettings({ onUnauthorized }: { onUnauthorized: () => void }) {
  // null: aun no se conoce el valor guardado.
  const [showQuantity, setShowQuantity] = useState<boolean | null>(null);
  const [saving, setSaving] = useState(false);
  const [message, setMessage] = useState("");
  const [error, setError] = useState("");
  const unauthorized = useRef(onUnauthorized);
  unauthorized.current = onUnauthorized;

  useEffect(() => {
    let active = true;
    void getSettings().then((result) => {
      if (!active) return;
      if (result.status === "unauthorized") return unauthorized.current();
      if (result.status === "ok") setShowQuantity(result.showQuantity);
      else setError(SERVER_FAILURE);
    });
    return () => {
      active = false;
    };
  }, []);

  async function change(next: boolean) {
    const previous = showQuantity;
    setMessage("");
    setError("");
    setSaving(true);
    setShowQuantity(next);
    const result = await saveSettings(next);
    setSaving(false);
    if (result.status === "unauthorized") return unauthorized.current();
    if (result.status === "ok") {
      setShowQuantity(result.showQuantity);
      setMessage("Configuración guardada");
    } else {
      // El interruptor vuelve a su valor anterior.
      setShowQuantity(previous);
      setError(SERVER_FAILURE);
    }
  }

  return (
    <section aria-label="Configuración de la vitrina" className="mx-auto mt-4 max-w-5xl">
      <label className="inline-flex items-center gap-2 text-sm font-medium text-gray-700">
        <input
          type="checkbox"
          data-testid="showcase-quantity-toggle"
          checked={showQuantity ?? true}
          disabled={showQuantity === null || saving}
          onChange={(event) => void change(event.target.checked)}
        />
        Mostrar la cantidad en mi vitrina
      </label>
      {message && (
        <p role="status" data-testid="showcase-settings-msg" className="text-sm text-green-700">
          {message}
        </p>
      )}
      {error && (
        <p role="alert" data-testid="showcase-settings-error-msg" className="text-sm text-red-700">
          {error}
        </p>
      )}
    </section>
  );
}
