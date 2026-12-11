import { type FormEvent, useRef, useState } from "react";
import { createItem } from "../items/api";

const CATEGORIES = ["Figuras", "Cómics", "Cartas", "Videojuegos", "Otros"];
// Las mismas reglas del backend, aplicadas al elegir el archivo.
const ALLOWED_IMAGE = /\.(jpe?g|png|webp)$/i;
const MAX_IMAGE_BYTES = 5 * 1024 * 1024;
const CONTROL = "mt-1 block w-full rounded border border-gray-300 px-3 py-2 text-base text-gray-900";
const LABEL = "block text-sm font-medium text-gray-700";

interface ItemModalProps {
  onClose: () => void;
  onSaved: () => void;
  onUnauthorized: () => void;
}

export default function ItemModal({ onClose, onSaved, onUnauthorized }: ItemModalProps) {
  const [name, setName] = useState("");
  const [category, setCategory] = useState("");
  const [description, setDescription] = useState("");
  const [price, setPrice] = useState("");
  const [quantity, setQuantity] = useState("1");
  const [isPublic, setIsPublic] = useState(false);
  const [error, setError] = useState("");
  const [sending, setSending] = useState(false);
  const imageInput = useRef<HTMLInputElement>(null);

  /** Descarta al instante un archivo no permitido: el campo queda sin seleccion. */
  function checkImage(input: HTMLInputElement) {
    const file = input.files?.[0];
    let message = "";
    if (file && !ALLOWED_IMAGE.test(file.name)) message = "Formato de imagen no soportado";
    else if (file && file.size > MAX_IMAGE_BYTES) message = "La imagen supera el máximo de 5 MB";
    if (message) input.value = "";
    setError(message);
  }

  async function handleSubmit(event: FormEvent) {
    event.preventDefault();
    setError("");
    setSending(true);

    const data = new FormData();
    data.append("name", name);
    data.append("category", category);
    data.append("description", description);
    data.append("cost_price", price);
    data.append("quantity", quantity);
    data.append("is_public", String(isPublic));
    const image = imageInput.current?.files?.[0];
    if (image) data.append("image", image);

    const result = await createItem(data);
    if (result.status === "saved") return onSaved();
    if (result.status === "unauthorized") return onUnauthorized();
    setError(result.message);
    setSending(false);
  }

  return (
    <div className="fixed inset-0 overflow-y-auto bg-black/50">
      <div className="flex min-h-full items-center justify-center p-4">
        <div
          role="dialog"
          aria-modal="true"
          aria-labelledby="item-modal-title"
          className="w-full max-w-md rounded-lg bg-white p-6 shadow-lg"
        >
          <h2 id="item-modal-title" className="mb-4 text-xl font-bold text-gray-900">
            Nuevo ítem
          </h2>
          {/* noValidate y campos de texto para numeros: solo valida el backend. */}
          <form noValidate onSubmit={handleSubmit} className="space-y-4">
            <label className={LABEL}>
              Nombre
              <input
                type="text"
                data-testid="item-name-input"
                value={name}
                onChange={(event) => setName(event.target.value)}
                className={CONTROL}
              />
            </label>
            <label className={LABEL}>
              Categoría
              <select
                data-testid="item-category-select"
                value={category}
                onChange={(event) => setCategory(event.target.value)}
                className={`${CONTROL} bg-white`}
              >
                <option value="" disabled>
                  Selecciona una categoría
                </option>
                {CATEGORIES.map((option) => (
                  <option key={option} value={option}>
                    {option}
                  </option>
                ))}
              </select>
            </label>
            <label className={LABEL}>
              Descripción (opcional)
              <textarea
                rows={3}
                data-testid="item-desc-input"
                value={description}
                onChange={(event) => setDescription(event.target.value)}
                className={CONTROL}
              />
            </label>
            <label className={LABEL}>
              Precio de costo por unidad
              <input
                type="text"
                inputMode="decimal"
                data-testid="item-price-input"
                value={price}
                onChange={(event) => setPrice(event.target.value)}
                className={CONTROL}
              />
            </label>
            <label className={LABEL}>
              Cantidad
              <input
                type="text"
                inputMode="numeric"
                data-testid="item-quantity-input"
                value={quantity}
                onChange={(event) => setQuantity(event.target.value)}
                className={CONTROL}
              />
            </label>
            <label className="flex items-center gap-2 text-sm font-medium text-gray-700">
              <input
                type="checkbox"
                data-testid="item-public-toggle"
                checked={isPublic}
                onChange={(event) => setIsPublic(event.target.checked)}
                className="h-4 w-4"
              />
              Mostrar en mi vitrina pública
            </label>
            <label className={LABEL}>
              Fotografía (opcional, JPG, PNG o WebP de hasta 5 MB)
              <input
                ref={imageInput}
                type="file"
                accept=".jpg,.jpeg,.png,.webp"
                onChange={(event) => checkImage(event.target)}
                data-testid="item-image-input"
                className="mt-1 block w-full text-sm text-gray-700"
              />
            </label>
            {error && (
              <p role="alert" data-testid="item-error-msg" className="text-sm text-red-700">
                {error}
              </p>
            )}
            <div className="flex justify-end gap-3">
              <button
                type="button"
                onClick={onClose}
                disabled={sending}
                data-testid="item-cancel-btn"
                className="rounded border border-gray-300 bg-white px-4 py-2 text-sm font-medium text-gray-700 hover:bg-gray-100 disabled:opacity-60"
              >
                Cancelar
              </button>
              <button
                type="submit"
                disabled={sending}
                data-testid="item-save-btn"
                className="rounded bg-indigo-600 px-4 py-2 text-sm font-medium text-white hover:bg-indigo-700 disabled:cursor-wait disabled:opacity-60"
              >
                {sending ? "Guardando..." : "Guardar"}
              </button>
            </div>
          </form>
        </div>
      </div>
    </div>
  );
}
