#!/bin/bash
# Dummy repo: a small API client with tests. The task adds `send`.
set -euo pipefail
git init -q -b main
git config user.name "Dev"; git config user.email "dev@example.com"
mkdir -p src/__tests__
cat > package.json <<'X'
{
  "name": "shop-api",
  "private": true,
  "type": "module",
  "scripts": { "test": "node --experimental-strip-types --test 'src/**/*.test.ts'" }
}
X
cat > src/config.ts <<'X'
export const baseUrl = 'https://api.shop.test';
X
cat > src/errors.ts <<'X'
export class HttpError extends Error {
  status: number;

  constructor(method: string, path: string, status: number) {
    super(`${method} ${path} failed with ${status}`);
    this.name = 'HttpError';
    this.status = status;
  }
}
X
cat > src/getJson.ts <<'X'
import { baseUrl } from './config.ts';
import { HttpError } from './errors.ts';

export const getJson = async <T>(path: string): Promise<T> => {
  const response = await fetch(baseUrl + path);
  if (!response.ok) throw new HttpError('GET', path, response.status);
  return response.json() as Promise<T>;
};
X
cat > src/__tests__/getJson.test.ts <<'X'
import assert from 'node:assert/strict';
import { test } from 'node:test';
import { getJson } from '../getJson.ts';

test('returns the body', async (t) => {
  const fetchMock = t.mock.method(globalThis, 'fetch', async () => Response.json({ id: 1 }));
  assert.deepEqual(await getJson('/me'), { id: 1 });
  assert.equal(fetchMock.mock.calls[0].arguments[0], 'https://api.shop.test/me');
});

test('rejects a failed response', async (t) => {
  t.mock.method(globalThis, 'fetch', async () => new Response(null, { status: 500 }));
  await assert.rejects(getJson('/me'), { name: 'HttpError', status: 500, message: 'GET /me failed with 500' });
});
X
git add -A; git commit -qm "API client with getJson"
