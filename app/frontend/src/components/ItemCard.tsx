import type { Item } from "../items/api";
import { formatMoney } from "../items/format";

interface ItemCardProps {
  item: Item;
  onEdit: () => void;
  onDelete: () => void;
}

const ACTION = "rounded border px-3 py-1 text-sm font-medium";

export default function ItemCard({ item, onEdit, onDelete }: ItemCardProps) {
  return (
    <li
      data-testid={`private-item-card-${item.id}`}
      className="flex min-w-0 flex-col overflow-hidden rounded-lg border border-gray-200 bg-white shadow-sm"
    >
      <img src={item.image_url} alt={item.name} className="aspect-square w-full bg-gray-100 object-contain" />
      {/* overflow-wrap: un nombre sin espacios no ensancha la tarjeta. */}
      <div className="space-y-1 p-3 text-sm text-gray-600 [overflow-wrap:anywhere]">
        <h2 className="text-base font-semibold text-gray-900">{item.name}</h2>
        <p>{item.category}</p>
        <p>Cantidad: {item.quantity}</p>
        <p>Precio por unidad: {formatMoney(item.cost_price)}</p>
        <span
          className={`inline-block rounded-full px-2 py-0.5 text-xs font-medium ${
            item.is_public ? "bg-green-100 text-green-800" : "bg-gray-200 text-gray-700"
          }`}
        >
          {item.is_public ? "Público" : "Privado"}
        </span>
        <div className="flex gap-2 pt-2">
          <button
            type="button"
            onClick={onEdit}
            data-testid={`btn-edit-item-${item.id}`}
            className={`${ACTION} border-gray-300 bg-white text-gray-700 hover:bg-gray-100`}
          >
            Editar
          </button>
          <button
            type="button"
            onClick={onDelete}
            data-testid={`btn-delete-item-${item.id}`}
            className={`${ACTION} border-red-300 bg-white text-red-700 hover:bg-red-50`}
          >
            Eliminar
          </button>
        </div>
      </div>
    </li>
  );
}
