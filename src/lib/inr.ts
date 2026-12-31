/**
 * Formats integer INR paise using Indian digit grouping (e.g. 1790000 -> "₹17,900").
 * Preserves null as unknown ("Ask resident") and displays genuine 0 as "₹0".
 */
export function formatInrPaise(paise: number | null | undefined): string | null {
  if (paise === null || paise === undefined) return null;
  const rupees = Math.trunc(paise / 100);
  const sign = rupees < 0 ? '-' : '';
  const digits = Math.abs(rupees).toString();
  if (digits.length <= 3) return `${sign}₹${digits}`;

  const lastThree = digits.slice(-3);
  let prefix = digits.slice(0, -3);
  const groups: string[] = [];
  while (prefix.length > 2) {
    groups.unshift(prefix.slice(-2));
    prefix = prefix.slice(0, -2);
  }
  groups.unshift(prefix);
  return `${sign}₹${groups.join(',')},${lastThree}`;
}

export function displayAmount(formatted: string | null | undefined): string {
  return formatted ?? 'Ask resident';
}

const COST_LABELS: Record<string, string> = {
  rent: 'Rent',
  maintenance: 'Maintenance',
  cook_cleaner: 'Cook and cleaner',
  utilities: 'Utilities',
  first_month: 'First month',
  refundable_deposit: 'Refundable deposit',
  setup: 'Setup & furniture',
};

export function labelForCostKey(key: string): string {
  return COST_LABELS[key] ?? key.replaceAll('_', ' ');
}

export function safeErrorMessage(code: string): string {
  switch (code) {
    case 'forbidden':
      return 'You do not have access to this action.';
    case 'stale_revision':
      return 'This room changed. Refresh before trying again.';
    case 'sign_in_required':
      return 'Sign in again to continue.';
    case 'rate_limited':
      return 'Too many attempts. Wait a moment and try again.';
    default:
      return 'This room is temporarily unavailable. Try again.';
  }
}
