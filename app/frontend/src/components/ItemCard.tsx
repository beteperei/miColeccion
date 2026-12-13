import type { Item } from "../items/api";
import { formatMoney } from "../items/format";

export default function ItemCard({ item }: { item: Item }) {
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
      </div>
    </li>
  );
}
