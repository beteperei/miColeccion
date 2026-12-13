const AMOUNT = new Intl.NumberFormat("en-US", {
  minimumFractionDigits: 2,
  maximumFractionDigits: 2,
});

/** `S/ 1,234.50`: coma de miles, punto y 2 decimales. */
export function formatMoney(amount: number): string {
  return `S/ ${AMOUNT.format(amount)}`;
}
