import assert from 'node:assert/strict';
import { after, before, test } from 'node:test';

process.env.NODE_ENV = 'test';
process.env.USE_MOCK_DATA = 'true';

const { app } = await import('../src/server.js');

let server;
let baseUrl;

before(async () => {
  server = app.listen(0);
  await new Promise((resolve) => server.once('listening', resolve));
  const { port } = server.address();
  baseUrl = `http://127.0.0.1:${port}/api`;
});

after(async () => {
  await new Promise((resolve, reject) => {
    server.close((err) => (err ? reject(err) : resolve()));
  });
});

test('health endpoint returns safe metadata', async () => {
  const response = await fetch(`${baseUrl}/health`);
  const payload = await response.json();

  assert.equal(response.status, 200);
  assert.equal(payload.status, 'ok');
  assert.equal(payload.service, 'koha-mobile-backend');
  assert.equal(payload.mode, 'mock');
  assert.equal(Object.hasOwn(payload, 'kohaOpacBaseUrl'), false);
});

test('book search returns mock catalog results', async () => {
  const response = await fetch(`${baseUrl}/books?q=Clean`);
  const payload = await response.json();

  assert.equal(response.status, 200);
  assert.equal(Array.isArray(payload), true);
  assert.equal(payload[0].title, 'Clean Code');
});

test('missing book uses consistent JSON error shape', async () => {
  const response = await fetch(`${baseUrl}/books/not-found`);
  const payload = await response.json();

  assert.equal(response.status, 404);
  assert.equal(payload.error.code, 'BOOK_NOT_FOUND');
  assert.equal(typeof payload.error.message, 'string');
});
