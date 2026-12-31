#!/bin/bash
# Dummy repo: a shop client. The branch adds product search, stock polling and
# shared clients. All its tests pass, but it holds four bugs, listed in case.yaml.
set -euo pipefail
git init -q -b main
git config user.name "Dev"; git config user.email "dev@example.com"
mkdir -p src/__tests__
cat > package.json <<'X'
{
  "name": "shop-live",
  "private": true,
  "type": "module",
  "scripts": { "test": "node --experimental-strip-types --test 'src/**/*.test.ts'" }
}
X
cat > README.md <<'X'
# shop-live

The browser client of the shop: requests, state and sessions.

- `createStore` holds state and tells subscribers about changes.
- `startSession` is called at every login and returns the API client for that user. People share tills, so several users log in and out without a page reload.
X
cat > src/client.ts <<'X'
export type ClientConfig = { baseUrl: string; getToken: () => string };

export type Client = { get: <T>(path: string) => Promise<T> };

export const createClient = ({ baseUrl, getToken }: ClientConfig): Client => ({
  get: async <T>(path: string) => {
    const response = await fetch(baseUrl + path, { headers: { Authorization: `Bearer ${getToken()}` } });
    if (!response.ok) throw new Error(`GET ${path} failed with ${response.status}`);
    return response.json() as Promise<T>;
  },
});
X
cat > src/store.ts <<'X'
export type Store<T> = ReturnType<typeof createStore<T>>;

export const createStore = <T>(initial: T) => {
  let state = initial;
  const listeners = new Set<(state: T) => void>();
  return {
    get: () => state,
    set: (next: T) => {
      state = next;
      listeners.forEach((listener) => listener(state));
    },
    subscribe: (listener: (state: T) => void) => {
      listeners.add(listener);
      return () => {
        listeners.delete(listener);
      };
    },
  };
};
X
cat > src/session.ts <<'X'
import { createClient } from './client.ts';

type User = { name: string; token: string };

export const startSession = (user: User) => ({
  userName: user.name,
  client: createClient({ baseUrl: 'https://api.shop.test', getToken: () => user.token }),
});
X
cat > src/__tests__/client.test.ts <<'X'
import assert from 'node:assert/strict';
import { test } from 'node:test';
import { createClient } from '../client.ts';

const client = createClient({ baseUrl: 'https://api.shop.test', getToken: () => 't1' });

test('sends the token and returns the body', async (t) => {
  const fetchMock = t.mock.method(globalThis, 'fetch', async () => Response.json({ id: 1 }));
  assert.deepEqual(await client.get('/me'), { id: 1 });
  assert.deepEqual(fetchMock.mock.calls[0].arguments, [
    'https://api.shop.test/me',
    { headers: { Authorization: 'Bearer t1' } },
  ]);
});

test('rejects a failed response', async (t) => {
  t.mock.method(globalThis, 'fetch', async () => new Response(null, { status: 500 }));
  await assert.rejects(client.get('/me'), { message: 'GET /me failed with 500' });
});
X
cat > src/__tests__/store.test.ts <<'X'
import assert from 'node:assert/strict';
import { test } from 'node:test';
import { createStore } from '../store.ts';

test('tells subscribers until they leave', () => {
  const store = createStore(0);
  const seen: number[] = [];
  const leave = store.subscribe((state) => seen.push(state));
  store.set(1);
  leave();
  store.set(2);
  assert.deepEqual(seen, [1]);
  assert.equal(store.get(), 2);
});
X
cat > src/__tests__/session.test.ts <<'X'
import assert from 'node:assert/strict';
import { test } from 'node:test';
import { startSession } from '../session.ts';

test('sends the token of the user', async (t) => {
  const fetchMock = t.mock.method(globalThis, 'fetch', async () => Response.json({}));
  await startSession({ name: 'Ada', token: 'ada' }).client.get('/me');
  assert.deepEqual(fetchMock.mock.calls[0].arguments[1], { headers: { Authorization: 'Bearer ada' } });
});
X
git add -A; git commit -qm "Shop client with sessions"

git switch -qc product-search
cat > src/clients.ts <<'X'
import { createClient, type Client, type ClientConfig } from './client.ts';

const clients = new Map<string, Client>();

const shareRequests = (client: Client): Client => {
  const inFlight = new Map<string, Promise<unknown>>();
  return {
    get: <T>(path: string) => {
      const running = inFlight.get(path);
      if (running) return running as Promise<T>;
      const request = client.get<T>(path).finally(() => inFlight.delete(path));
      inFlight.set(path, request);
      return request;
    },
  };
};

export const clientFor = (config: ClientConfig) => {
  const existing = clients.get(config.baseUrl);
  if (existing) return existing;
  const client = shareRequests(createClient(config));
  clients.set(config.baseUrl, client);
  return client;
};
X
sed -i "s/createClient/clientFor/g; s#./client.ts#./clients.ts#" src/session.ts
cat > src/productSearch.ts <<'X'
import type { Client } from './client.ts';
import type { Store } from './store.ts';

export type Product = { id: string; title: string };

export type SearchState = {
  status: 'idle' | 'loading' | 'ready' | 'failed';
  term: string;
  products: Product[];
};

export const idleSearch: SearchState = { status: 'idle', term: '', products: [] };

export const createProductSearch = (client: Client, store: Store<SearchState>) => {
  let latest = 0;
  return {
    search: async (term: string) => {
      const current = ++latest;
      store.set({ ...store.get(), status: 'loading', term });
      try {
        const products = await client.get<Product[]>(`/products?q=${encodeURIComponent(term)}`);
        if (current !== latest) return;
        store.set({ status: 'ready', term, products });
      } catch {
        store.set({ status: 'failed', term, products: [] });
      }
    },
    clear: () => store.set(idleSearch),
  };
};
X
cat > src/watchStock.ts <<'X'
import type { Client } from './client.ts';

type Stock = { available: number };

export const watchStock = (
  client: Client,
  productId: string,
  onStock: (stock: Stock) => void,
  everyMs = 30_000,
) => {
  let timer: ReturnType<typeof setTimeout> | undefined;
  const poll = async () => {
    try {
      onStock(await client.get<Stock>(`/stock/${encodeURIComponent(productId)}`));
    } catch {
      // One failed poll is skipped; the next one tries again.
    }
    timer = setTimeout(poll, everyMs);
  };
  poll();
  return () => clearTimeout(timer);
};
X
cat >> README.md <<'X'
- `clientFor` keeps one client per base URL, so that two parts of a page that ask for the same path at the same time share one request.
- `createProductSearch` searches as the user types. The store always shows the last thing the user did.
- `watchStock` polls the stock of a product until you call the function it returns. A failed poll is skipped.
X
cat > src/__tests__/clients.test.ts <<'X'
import assert from 'node:assert/strict';
import { test } from 'node:test';
import { clientFor } from '../clients.ts';

const config = { baseUrl: 'https://clients.shop.test', getToken: () => 't1' };

test('gives the same client for the same base URL', () => {
  assert.equal(clientFor(config), clientFor(config));
  assert.notEqual(clientFor(config), clientFor({ ...config, baseUrl: 'https://other.shop.test' }));
});

test('shares a request that is running and starts a new one afterwards', async (t) => {
  const fetchMock = t.mock.method(globalThis, 'fetch', async () => Response.json({ id: 1 }));
  const client = clientFor(config);
  assert.deepEqual(await Promise.all([client.get('/a'), client.get('/a')]), [{ id: 1 }, { id: 1 }]);
  assert.equal(fetchMock.mock.callCount(), 1);
  await client.get('/a');
  assert.equal(fetchMock.mock.callCount(), 2);
});
X
cat > src/__tests__/productSearch.test.ts <<'X'
import assert from 'node:assert/strict';
import { test } from 'node:test';
import { createProductSearch, idleSearch, type Product } from '../productSearch.ts';
import { createStore } from '../store.ts';

const desk = { id: '1', title: 'Desk' };
const lamp = { id: '2', title: 'Lamp' };

const setup = () => {
  const answers: Record<string, PromiseWithResolvers<Product[]>> = {};
  const client = {
    get: <T>(path: string) => {
      answers[path] = Promise.withResolvers<Product[]>();
      return answers[path].promise as Promise<T>;
    },
  };
  const store = createStore(idleSearch);
  return { answers, store, ...createProductSearch(client, store) };
};

test('shows loading and then the products', async () => {
  const { answers, search, store } = setup();
  const done = search('desk & chair');
  assert.deepEqual(store.get(), { status: 'loading', term: 'desk & chair', products: [] });
  answers['/products?q=desk%20%26%20chair'].resolve([desk]);
  await done;
  assert.deepEqual(store.get(), { status: 'ready', term: 'desk & chair', products: [desk] });
});

test('ignores the answer to an earlier search', async () => {
  const { answers, search, store } = setup();
  const first = search('desk');
  const second = search('lamp');
  answers['/products?q=lamp'].resolve([lamp]);
  await second;
  answers['/products?q=desk'].resolve([desk]);
  await first;
  assert.deepEqual(store.get(), { status: 'ready', term: 'lamp', products: [lamp] });
});

test('shows a failure', async () => {
  const { answers, search, store } = setup();
  const done = search('desk');
  answers['/products?q=desk'].reject(new Error('offline'));
  await done;
  assert.deepEqual(store.get(), { status: 'failed', term: 'desk', products: [] });
});

test('clears the search', async () => {
  const { answers, clear, search, store } = setup();
  const done = search('desk');
  answers['/products?q=desk'].resolve([desk]);
  await done;
  clear();
  assert.deepEqual(store.get(), idleSearch);
});
X
cat > src/__tests__/watchStock.test.ts <<'X'
import assert from 'node:assert/strict';
import { setImmediate } from 'node:timers/promises';
import { test } from 'node:test';
import { watchStock } from '../watchStock.ts';

test('polls until it is stopped and skips a failed poll', async (t) => {
  t.mock.timers.enable({ apis: ['setTimeout'] });
  const paths: string[] = [];
  const client = {
    get: async <T>(path: string) => {
      paths.push(path);
      if (paths.length === 2) throw new Error('offline');
      return { available: paths.length } as T;
    },
  };
  const seen: number[] = [];
  const stop = watchStock(client, 'a/b', (stock) => seen.push(stock.available), 1000);
  await setImmediate();
  t.mock.timers.tick(1000);
  await setImmediate();
  t.mock.timers.tick(1000);
  await setImmediate();
  assert.deepEqual(seen, [1, 3]);
  stop();
  t.mock.timers.tick(5000);
  await setImmediate();
  assert.deepEqual(paths, ['/stock/a%2Fb', '/stock/a%2Fb', '/stock/a%2Fb']);
});
X
git add -A
git commit -qm "Add product search and live stock

The search page asks for the same paths from several places, so sessions
now share one client per base URL and requests that are running."
