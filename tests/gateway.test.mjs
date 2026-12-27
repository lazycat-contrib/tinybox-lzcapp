// Exercise the actual request hook with mock deployment values. This is not
// a substitute for testing a platform's template renderer and document mount.
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import test from 'node:test';
import vm from 'node:vm';

const manifest = readFileSync(new URL('../lzc-manifest.yml', import.meta.url), 'utf8');
const hook = manifest.split('- src: |\n')[1].split('\next_config:')[0];
const expression = manifest.match(/TINYBOX_GATEWAY_KEY=(\{\{.*?\}\})/)[1];
const source = hook
  .replace(expression, 'gateway-test-key')
  .replace('{{ .S.DeployUID | toString | toJson }}', '"owner"')
  .replace('{{ .S.AppDomain }}', 'box.test');

function login({uid = 'owner', method = 'POST', path = '/api/v1/login', origin = 'https://box.test'}) {
  const headers = new Map([['Authorization', 'Bearer untrusted'], ['X-TinyBox-Gateway', 'untrusted'], ['Origin', origin]]);
  let status;
  const ctx = {
    request: {method, path}, safe_uid: uid,
    headers: {del: k => headers.delete(k), get: k => headers.get(k), set: (k, v) => headers.set(k, v)},
    response: {send: code => {status = code;}}
  };
  vm.runInNewContext(`(function () {${source}\n})()`, {ctx}, {timeout: 1000});
  assert(!headers.has('Authorization'));
  return [status, headers.get('X-TinyBox-Gateway')];
}

test('replace caller credentials only for same-origin owner login', () => {
  assert.deepEqual(login({}), [undefined, 'gateway-test-key']);
  for (const input of [{uid: ''}, {uid: 'visitor'}, {method: 'GET'}, {path: '/api/v1/instances'}, {origin: 'https://other.test'}, {origin: ''}]) {
    assert.deepEqual(login(input), [403, undefined]);
  }
});
