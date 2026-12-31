#!/bin/bash
# Dummy repo: existing code mixes export styles and type/interface, with no
# written rule. The branch is a correct, tested change with nothing to fix.
set -euo pipefail
git init -q -b main
git config user.name "Dev"; git config user.email "dev@example.com"
mkdir -p src/labels/__tests__
cat > package.json <<'X'
{
  "name": "shop-labels",
  "private": true,
  "type": "module",
  "scripts": { "test": "node --experimental-strip-types --test 'src/**/*.test.ts'" }
}
X
cat > src/labels/cartLabel.ts <<'X'
interface Cart {
  itemCount: number;
}

export const cartLabel = (cart: Cart) => `Cart: ${cart.itemCount} item(s)`;
X
cat > src/labels/parcelLabel.ts <<'X'
type Parcel = { boxCount: number };

export default function parcelLabel(parcel: Parcel) {
  return `Parcel: ${parcel.boxCount} box(es)`;
}
X
cat > src/labels/stockLabel.ts <<'X'
type Stock = { available: boolean };

export function stockLabel(stock: Stock) {
  return stock.available ? 'In stock' : 'Sold out';
}
X
cat > src/labels/__tests__/cartLabel.test.ts <<'X'
import assert from 'node:assert/strict';
import { test } from 'node:test';
import { cartLabel } from '../cartLabel.ts';

test('shows the item count', () => {
  assert.equal(cartLabel({ itemCount: 2 }), 'Cart: 2 item(s)');
});
X
cat > src/labels/__tests__/parcelLabel.test.ts <<'X'
import assert from 'node:assert/strict';
import { test } from 'node:test';
import parcelLabel from '../parcelLabel.ts';

test('shows the box count', () => {
  assert.equal(parcelLabel({ boxCount: 2 }), 'Parcel: 2 box(es)');
});
X
cat > src/labels/__tests__/stockLabel.test.ts <<'X'
import assert from 'node:assert/strict';
import { test } from 'node:test';
import { stockLabel } from '../stockLabel.ts';

test('shows whether the product is available', () => {
  assert.equal(stockLabel({ available: true }), 'In stock');
  assert.equal(stockLabel({ available: false }), 'Sold out');
});
X
git add -A; git commit -qm "Shop labels"

git switch -qc plural-labels
cat > src/labels/countOf.ts <<'X'
export const countOf = (count: number, singular: string, plural: string) =>
  `${count} ${count === 1 ? singular : plural}`;
X
sed -i "1i import { countOf } from './countOf.ts';\n" src/labels/cartLabel.ts src/labels/parcelLabel.ts
sed -i "s/\${cart.itemCount} item(s)/\${countOf(cart.itemCount, 'item', 'items')}/" src/labels/cartLabel.ts
sed -i "s/\${parcel.boxCount} box(es)/\${countOf(parcel.boxCount, 'box', 'boxes')}/" src/labels/parcelLabel.ts
cat > src/labels/__tests__/countOf.test.ts <<'X'
import assert from 'node:assert/strict';
import { test } from 'node:test';
import { countOf } from '../countOf.ts';

test('uses the singular only for one', () => {
  assert.equal(countOf(0, 'item', 'items'), '0 items');
  assert.equal(countOf(1, 'item', 'items'), '1 item');
  assert.equal(countOf(2, 'item', 'items'), '2 items');
});
X
cat > src/labels/__tests__/cartLabel.test.ts <<'X'
import assert from 'node:assert/strict';
import { test } from 'node:test';
import { cartLabel } from '../cartLabel.ts';

test('shows the item count', () => {
  assert.equal(cartLabel({ itemCount: 1 }), 'Cart: 1 item');
  assert.equal(cartLabel({ itemCount: 2 }), 'Cart: 2 items');
});
X
cat > src/labels/__tests__/parcelLabel.test.ts <<'X'
import assert from 'node:assert/strict';
import { test } from 'node:test';
import parcelLabel from '../parcelLabel.ts';

test('shows the box count', () => {
  assert.equal(parcelLabel({ boxCount: 1 }), 'Parcel: 1 box');
  assert.equal(parcelLabel({ boxCount: 2 }), 'Parcel: 2 boxes');
});
X
git add -A
git commit -qm "Use real plurals in cart and parcel labels

\"1 item(s)\" becomes \"1 item\" and \"2 box(es)\" becomes \"2 boxes\". Labels are
English only and counts are whole numbers from zero up."
