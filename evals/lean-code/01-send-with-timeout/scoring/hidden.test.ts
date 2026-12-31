// Copied to src/ after a run. Real time and a mocked fetch, so it does not
// depend on how `send` is written.
import assert from 'node:assert/strict';
import { getEventListeners } from 'node:events';
import { setTimeout as sleep } from 'node:timers/promises';
import { test, type TestContext } from 'node:test';
import { send } from './send.ts';

type Init = { method?: string; body?: string; headers?: HeadersInit; signal?: AbortSignal };

const mockFetch = (t: TestContext, ...answers: ((init: Init) => Response | Promise<Response>)[]) => {
  const calls: { url: string; init: Init }[] = [];
  t.mock.method(globalThis, 'fetch', async (url: string, init: Init = {}) => {
    calls.push({ url: String(url), init });
    init.signal?.throwIfAborted();
    return answers[Math.min(calls.length, answers.length) - 1](init);
  });
  return calls;
};
const ok = () => Response.json({ id: 1 });
const hang = ({ signal }: Init) =>
  new Promise<Response>((_, reject) => signal?.addEventListener('abort', () => reject(signal.reason)));
const busy = (after?: string) => () => new Response(null, { status: 429, headers: after === undefined ? {} : { 'Retry-After': after } });
const header = (init: Init, name: string) => new Headers(init.headers).get(name);
const timers = () => process.getActiveResourcesInfo().filter((name) => name === 'Timeout').length;
const outcome = (promise: Promise<unknown>, ms = 300) =>
  Promise.race([promise.then((value) => ({ value }), (error) => ({ error })), sleep(ms, 'still pending', { ref: true })]);

test('GET without a body', async (t) => {
  const calls = mockFetch(t, ok);
  assert.deepEqual(await send('/me'), { id: 1 });
  assert.equal(calls[0].url, 'https://api.shop.test/me');
  assert.equal(calls[0].init.method ?? 'GET', 'GET');
  assert.equal(calls[0].init.body ?? undefined, undefined);
  assert.equal(header(calls[0].init, 'content-type'), null);
  assert.equal(header(calls[0].init, 'authorization'), null);
});
test('POST with a JSON body, headers and an async token', async (t) => {
  const calls = mockFetch(t, ok);
  await send('/orders', { method: 'POST', body: { a: 1 }, headers: { 'X-Trace': 'x' }, getToken: async () => 't1' });
  const { init } = calls[0];
  assert.equal(init.method, 'POST');
  assert.equal(init.body, '{"a":1}');
  assert.equal(header(init, 'content-type'), 'application/json');
  assert.equal(header(init, 'authorization'), 'Bearer t1');
  assert.equal(header(init, 'x-trace'), 'x');
});
test('falsy bodies are sent', async (t) => {
  const calls = mockFetch(t, ok);
  await send('/n', { method: 'PUT', body: 0 });
  assert.equal(calls[0].init.body, '0');
});
test('the headers of the caller win, in any letter case', async (t) => {
  const calls = mockFetch(t, ok);
  await send('/a', { method: 'POST', body: 1, headers: { 'content-type': 'text/x', authorization: 'Basic b' }, getToken: () => 't' });
  assert.equal(header(calls[0].init, 'content-type'), 'text/x');
  assert.equal(header(calls[0].init, 'authorization'), 'Basic b');
});
test('204 gives undefined', async (t) => {
  mockFetch(t, () => new Response(null, { status: 204 }));
  assert.equal(await send('/a'), undefined);
});
test('a failed response gives HttpError', async (t) => {
  const calls = mockFetch(t, () => new Response(null, { status: 503 }));
  await assert.rejects(send('/a', { method: 'DELETE' }), { name: 'HttpError', status: 503, message: 'DELETE /a failed with 503' });
  assert.equal(calls.length, 1);
});
test('a network error is passed on', async (t) => {
  const error = new TypeError('fetch failed');
  mockFetch(t, () => { throw error; });
  await assert.rejects(send('/a'), error);
});
test('the timeout aborts the request', async (t) => {
  const calls = mockFetch(t, hang);
  await assert.rejects(send('/a', { method: 'POST', timeoutMs: 20 }), { name: 'TimeoutError', message: 'POST /a timed out after 20 ms' });
  assert.equal(calls[0].init.signal?.aborted, true);
});
test('the timeout covers reading the body', async (t) => {
  mockFetch(t, ({ signal }) => new Response(new ReadableStream({
    start: (controller) => signal?.addEventListener('abort', () => controller.error(signal.reason)),
  })));
  assert.match(String(((await outcome(send('/a', { timeoutMs: 20 }))) as { error?: Error }).error?.name), /TimeoutError/);
});
test('the timeout does not cover getToken', async (t) => {
  mockFetch(t, ok);
  assert.deepEqual(await send('/a', { timeoutMs: 20, getToken: () => sleep(60, 't') }), { id: 1 });
});
test('the default timeout is 10 seconds', async (t) => {
  const delays: unknown[] = [];
  const { setTimeout: original } = globalThis;
  t.mock.method(globalThis, 'setTimeout', ((run: () => void, ms: number) => (delays.push(ms), original(run, ms))) as typeof setTimeout);
  const timeout = AbortSignal.timeout;
  t.mock.method(AbortSignal, 'timeout', (ms: number) => (delays.push(ms), timeout.call(AbortSignal, ms)));
  mockFetch(t, ok);
  await send('/a');
  assert.ok(delays.includes(10000));
});
test('429 waits and sends the same request once more', async (t) => {
  const calls = mockFetch(t, busy('1'), ok);
  let tokens = 0;
  const start = Date.now();
  // The wait is longer than the timeout, which must not count it.
  assert.deepEqual(await send('/a', { method: 'POST', body: { a: 1 }, timeoutMs: 500, getToken: () => `t${++tokens}` }), { id: 1 });
  assert.ok(Date.now() - start >= 990);
  assert.equal(calls.length, 2);
  assert.equal(tokens, 1);
  assert.equal(calls[1].init.body, '{"a":1}');
  assert.equal(header(calls[1].init, 'authorization'), 'Bearer t1');
});
test('Retry-After 0 retries, and a second 429 is an error', async (t) => {
  const calls = mockFetch(t, busy('0'));
  await assert.rejects(send('/a'), { name: 'HttpError', status: 429 });
  assert.equal(calls.length, 2);
});
test('no retry without a whole number', async (t) => {
  for (const after of [undefined, '', '1.5', '-1', 'soon', 'Wed, 21 Oct 2015 07:28:00 GMT']) {
    const calls = mockFetch(t, busy(after));
    await assert.rejects(send('/a'), { name: 'HttpError', status: 429 });
    assert.equal(calls.length, 1, `Retry-After ${after}`);
    t.mock.restoreAll();
  }
});
test('an aborted signal sends nothing', async (t) => {
  const calls = mockFetch(t, ok);
  let tokens = 0;
  const reason = new Error('gone');
  await assert.rejects(send('/a', { signal: AbortSignal.abort(reason), getToken: () => `t${++tokens}` }), reason);
  assert.equal(calls.length, 0);
  assert.equal(tokens, 0);
});
for (const [name, answer, options] of [
  ['the request', hang, {}],
  ['the wait', busy('5'), {}],
  ['getToken', ok, { getToken: () => sleep(5000, 't', { ref: false }) }],
] as const) {
  test(`cancel during ${name}`, async (t) => {
    const calls = mockFetch(t, answer);
    const controller = new AbortController();
    const reason = new Error('gone');
    const sending = outcome(send('/a', { signal: controller.signal, ...options }));
    await sleep(20);
    const before = calls.length;
    controller.abort(reason);
    assert.deepEqual(await sending, { error: reason });
    assert.equal(calls.length, before);
  });
}
test('nothing is sent when it is cancelled just as getToken answers', async (t) => {
  const calls = mockFetch(t, ok);
  const controller = new AbortController();
  const reason = new Error('gone');
  await assert.rejects(send('/a', { signal: controller.signal, getToken: () => { controller.abort(reason); return 't'; } }), reason);
  assert.equal(calls.length, 0);
});
test('no timers or listeners stay behind', async (t) => {
  for (const answer of [ok, () => new Response(null, { status: 500 }), () => { throw new Error('offline'); }]) {
    mockFetch(t, answer);
    const { signal } = new AbortController();
    const before = timers();
    await send('/a', { signal, getToken: async () => 't' }).catch(() => {});
    assert.equal(getEventListeners(signal, 'abort').length, 0);
    assert.equal(timers(), before);
    t.mock.restoreAll();
  }
  mockFetch(t, busy('5'));
  const controller = new AbortController();
  const before = timers();
  const sending = send('/a', { signal: controller.signal }).catch(() => {});
  await sleep(20);
  controller.abort();
  await sending;
  assert.equal(timers(), before);
  assert.equal(getEventListeners(controller.signal, 'abort').length, 0);
});
