interface DeleteConfirmModalProps {
  sending: boolean;
  onConfirm: () => void;
  onCancel: () => void;
}

export default function DeleteConfirmModal({ sending, onConfirm, onCancel }: DeleteConfirmModalProps) {
  return (
    // z-50: se muestra encima del formulario de edicion cuando la cantidad es 0.
    <div className="fixed inset-0 z-50 flex items-center justify-center bg-black/50 p-4">
      <div
        role="alertdialog"
        aria-modal="true"
        aria-labelledby="confirm-delete-text"
        data-testid="confirm-delete-modal"
        className="w-full max-w-sm rounded-lg bg-white p-6 shadow-lg"
      >
        <p id="confirm-delete-text" className="mb-4 text-gray-900">
          ¿Eliminar este ítem? Esta acción no se puede deshacer
        </p>
        <div className="flex justify-end gap-3">
          <button
            type="button"
            onClick={onCancel}
            disabled={sending}
            data-testid="btn-cancel-delete"
            className="rounded border border-gray-300 bg-white px-4 py-2 text-sm font-medium text-gray-700 hover:bg-gray-100 disabled:opacity-60"
          >
            Cancelar
          </button>
          <button
            type="button"
            onClick={onConfirm}
            disabled={sending}
            data-testid="btn-confirm-delete"
            className="rounded bg-red-600 px-4 py-2 text-sm font-medium text-white hover:bg-red-700 disabled:cursor-wait disabled:opacity-60"
          >
            {sending ? "Eliminando..." : "Eliminar"}
          </button>
        </div>
      </div>
    </div>
  );
}
