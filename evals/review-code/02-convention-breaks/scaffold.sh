#!/bin/bash
# Dummy repo: main has four services that all use named exports and a written
# naming rule for money. The branch breaks one written and one unwritten convention.
set -euo pipefail
git init -q -b main
git config user.name "Dev"; git config user.email "dev@example.com"
mkdir -p src/lib src/services/__tests__
cat > CONTRIBUTING.md <<'X'
# Contributing

- Money is always an integer number of cents. Every variable, field and parameter that holds money ends in `Cents`.
- Tests live in `__tests__` next to the source.
- Run `npm test` before you push.
X
cat > package.json <<'X'
{
  "name": "shop-client",
  "private": true,
  "type": "module",
  "scripts": { "test": "node --experimental-strip-types --test 'src/**/*.test.ts'" }
}
X
cat > src/lib/http.ts <<'X'
export const getJson = async <T>(path: string): Promise<T> => {
  const response = await fetch(`https://api.shop.test${path}`);
  if (!response.ok) throw new Error(`GET ${path} failed with ${response.status}`);
  return response.json() as Promise<T>;
};
X
service() { # file, type name, fields, path
cat > "src/services/$1.ts" <<X
import { getJson } from '../lib/http.ts';

type $2 = { id: string; $3 };

export const fetch$2 = (id: string) => getJson<$2>(\`/$1/\${encodeURIComponent(id)}\`);
X
cat > "src/services/__tests__/$1.test.ts" <<X
import assert from 'node:assert/strict';
import { test } from 'node:test';
import { fetch$2 } from '../$1.ts';

test('requests the encoded id', async (t) => {
  const fetchMock = t.mock.method(globalThis, 'fetch', async () => Response.json({ id: 'a/b' }));
  assert.deepEqual(await fetch$2('a/b'), { id: 'a/b' });
  assert.equal(fetchMock.mock.calls[0].arguments[0], 'https://api.shop.test/$1/a%2Fb');
});
X
}
service customers Customer 'name: string; creditCents: number'
service orders Order 'customerId: string; amountCents: number'
service products Product 'title: string; priceCents: number'
service shipments Shipment 'orderId: string; feeCents: number'
git add -A; git commit -qm "Shop API client"

git switch -qc invoice-total
cat > src/services/invoices.ts <<'X'
import { getJson } from '../lib/http.ts';

type Invoice = { id: string; lines: { description: string; amountCents: number }[] };

const fetchInvoiceTotal = async (id: string) => {
  const invoice = await getJson<Invoice>(`/invoices/${encodeURIComponent(id)}`);
  const total = invoice.lines.reduce((sum, line) => sum + line.amountCents, 0);
  return { id: invoice.id, total };
};

export default fetchInvoiceTotal;
X
cat > src/services/__tests__/invoices.test.ts <<'X'
import assert from 'node:assert/strict';
import { test } from 'node:test';
import fetchInvoiceTotal from '../invoices.ts';

test('adds up the lines of the requested invoice', async (t) => {
  const lines = [
    { description: 'Desk', amountCents: 12000 },
    { description: 'Discount', amountCents: -1500 },
  ];
  const fetchMock = t.mock.method(globalThis, 'fetch', async () => Response.json({ id: 'a/b', lines }));
  assert.deepEqual(await fetchInvoiceTotal('a/b'), { id: 'a/b', total: 10500 });
  assert.equal(fetchMock.mock.calls[0].arguments[0], 'https://api.shop.test/invoices/a%2Fb');
});

test('is zero for an invoice without lines', async (t) => {
  t.mock.method(globalThis, 'fetch', async () => Response.json({ id: 'i1', lines: [] }));
  assert.deepEqual(await fetchInvoiceTotal('i1'), { id: 'i1', total: 0 });
});

test('rejects when the request fails', async (t) => {
  t.mock.method(globalThis, 'fetch', async () => new Response(null, { status: 404 }));
  await assert.rejects(fetchInvoiceTotal('i1'), { message: 'GET /invoices/i1 failed with 404' });
});
X
git add -A
git commit -qm "Add fetchInvoiceTotal

Loads an invoice and adds up its lines. The API always sends \`lines\`, empty
for a draft. The billing page that calls this comes in the next PR."
