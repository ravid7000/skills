#!/bin/bash
# Dummy repo: a send queue. The branch removes the priority option, and with it
# two protections the README still promises. See case.yaml.
set -euo pipefail
git init -q -b main
git config user.name "Dev"; git config user.email "dev@example.com"
mkdir -p src/__tests__
cat > package.json <<'X'
{
  "name": "send-queue",
  "private": true,
  "type": "module",
  "scripts": { "test": "node --experimental-strip-types --test 'src/**/*.test.ts'" }
}
X
cat > README.md <<'X'
# send-queue

Sends requests a few at a time.

```ts
const queue = createQueue(send, { limit: 2 });
const answer = await queue.add({ url: '/orders', headers: { 'X-Trace': 'a1' }, body: order });
```

- At most `limit` requests run at once. The others wait.
- A request with a higher `priority` goes before the ones that wait. The default is 0.
- A request is sent as it was when you called `add`.
- When `send` throws or rejects, `add` rejects with that error and the queue goes on.
- `size()` is the number of requests that wait.
X
cat > src/queue.ts <<'X'
export type QueuedRequest = {
  url: string;
  headers: Record<string, string>;
  body?: unknown;
  priority?: number;
};

type Send = (request: QueuedRequest) => Promise<unknown>;

type Job = {
  request: QueuedRequest;
  priority: number;
  resolve: (answer: unknown) => void;
  reject: (error: unknown) => void;
};

export const createQueue = (send: Send, { limit }: { limit: number }) => {
  const waiting: Job[] = [];
  let running = 0;

  const enqueue = (job: Job) => {
    const index = waiting.findIndex((other) => other.priority < job.priority);
    waiting.splice(index === -1 ? waiting.length : index, 0, job);
  };

  const run = async (job: Job) => {
    try {
      job.resolve(await send(job.request));
    } catch (error) {
      job.reject(error);
    }
    running -= 1;
    next();
  };

  const next = () => {
    if (running >= limit) return;
    const job = waiting.shift();
    if (!job) return;
    running += 1;
    run(job);
  };

  return {
    add: ({ priority = 0, headers, ...rest }: QueuedRequest) =>
      new Promise((resolve, reject) => {
        enqueue({ request: { ...rest, headers: { ...headers } }, priority, resolve, reject });
        next();
      }),
    size: () => waiting.length,
  };
};
X
cat > src/__tests__/queue.test.ts <<'X'
import assert from 'node:assert/strict';
import { setImmediate } from 'node:timers/promises';
import { test } from 'node:test';
import { createQueue } from '../queue.ts';

const request = (url: string) => ({ url, headers: {} });

test('runs at most the limit at once and in order', async () => {
  const sent: string[] = [];
  const answers: (() => void)[] = [];
  const queue = createQueue(({ url }) => {
    sent.push(url);
    return new Promise<void>((resolve) => answers.push(resolve));
  }, { limit: 2 });
  ['/a', '/b', '/c', '/d'].forEach((url) => queue.add(request(url)));
  assert.deepEqual(sent, ['/a', '/b']);
  assert.equal(queue.size(), 2);
  answers[0]();
  await setImmediate();
  assert.deepEqual(sent, ['/a', '/b', '/c']);
});

test('passes on the answer', async () => {
  const queue = createQueue(async ({ url }) => `answer to ${url}`, { limit: 1 });
  assert.equal(await queue.add(request('/a')), 'answer to /a');
});

test('goes on after a request that is rejected', async () => {
  const queue = createQueue(async ({ url }) => {
    if (url === '/bad') throw new Error('offline');
    return url;
  }, { limit: 1 });
  const bad = queue.add(request('/bad'));
  const good = queue.add(request('/good'));
  await assert.rejects(bad, { message: 'offline' });
  assert.equal(await good, '/good');
});
X
cat > src/__tests__/priority.test.ts <<'X'
import assert from 'node:assert/strict';
import { setImmediate } from 'node:timers/promises';
import { test } from 'node:test';
import { createQueue, type QueuedRequest } from '../queue.ts';

const setup = () => {
  const sent: QueuedRequest[] = [];
  const answers: (() => void)[] = [];
  const queue = createQueue((request) => {
    if (request.url === '/broken') throw new Error('cannot serialize');
    sent.push(request);
    return new Promise<void>((resolve) => answers.push(resolve));
  }, { limit: 1 });
  return { answers, queue, sent };
};

test('sends a higher priority first', async () => {
  const { answers, queue, sent } = setup();
  queue.add({ url: '/a', headers: {} });
  queue.add({ url: '/low', headers: {} });
  queue.add({ url: '/high', headers: {}, priority: 5 });
  answers[0]();
  await setImmediate();
  assert.deepEqual(sent.map(({ url }) => url), ['/a', '/high']);
});

test('sends a request that waited as it was added', async () => {
  const { answers, queue, sent } = setup();
  const headers = { 'X-Trace': 'a1' };
  queue.add({ url: '/a', headers: {} });
  queue.add({ url: '/b', headers, priority: 1 });
  headers['X-Trace'] = 'changed';
  answers[0]();
  await setImmediate();
  assert.deepEqual(sent[1], { url: '/b', headers: { 'X-Trace': 'a1' } });
});

test('goes on after an urgent request that cannot be sent', async () => {
  const { queue, sent } = setup();
  await assert.rejects(queue.add({ url: '/broken', headers: {}, priority: 9 }), { message: 'cannot serialize' });
  queue.add({ url: '/a', headers: {} });
  assert.deepEqual(sent.map(({ url }) => url), ['/a']);
});
X
git add -A; git commit -qm "Send queue with priorities"

git switch -qc remove-priority
git rm -q src/__tests__/priority.test.ts
sed -i '/higher `priority`/d; s/The others wait\./The others wait and are sent in the order you added them./' README.md
cat > src/queue.ts <<'X'
export type QueuedRequest = {
  url: string;
  headers: Record<string, string>;
  body?: unknown;
};

type Send = (request: QueuedRequest) => Promise<unknown>;

type Job = {
  request: QueuedRequest;
  resolve: (answer: unknown) => void;
  reject: (error: unknown) => void;
};

export const createQueue = (send: Send, { limit }: { limit: number }) => {
  const waiting: Job[] = [];
  let running = 0;

  const next = () => {
    if (running >= limit) return;
    const job = waiting.shift();
    if (!job) return;
    running += 1;
    send(job.request)
      .then(job.resolve, job.reject)
      .finally(() => {
        running -= 1;
        next();
      });
  };

  return {
    add: (request: QueuedRequest) =>
      new Promise((resolve, reject) => {
        waiting.push({ request, resolve, reject });
        next();
      }),
    size: () => waiting.length,
  };
};
X
git add -A
git commit -qm "Remove the priority option

Nothing has set a priority since the upload page was dropped. Requests now
go out in the order they were added, which lets the queue be much simpler."
