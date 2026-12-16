import assert from 'node:assert/strict';
import test from 'node:test';
import {
  memof1_call_by as memo,
  memof1_call as singleton,
  memof1_call_unary as unary,
  begin_memof1_frame_$x_ as begin,
  clear_memof1_function_$x_ as clearFunction,
  finish_memof1_frame_$x_ as finish,
  reset_memof1_caches_$x_ as reset,
} from '../js-out/memof.once.mjs';

const args = (...xs) => xs;

test('typed unary calls share the single-slot cache and preserve result identity', () => {
  reset();
  let calls = 0;
  const f = x => { calls++; return { x }; };
  const first = unary(f, 1);
  assert.equal(unary(f, 1), first);
  assert.equal(singleton(f, args(1)), first);
  const second = unary(f, 2);
  assert.notEqual(second, first);
  assert.equal(singleton(f, args(2)), second);
  assert.equal(calls, 2);
  clearFunction(f);
  assert.notEqual(unary(f, 2), second);
  assert.equal(calls, 3);
  reset();
  unary(f, 2);
  assert.equal(calls, 4);
});

test('matching key/function/arguments reuse the cached result', () => {
  reset();
  let calls = 0;
  const f = xs => { calls++; return { x: xs[0] }; };
  const a = memo('a', f, args(1));
  assert.equal(memo('a', f, args(1)), a);
  assert.notEqual(memo('b', f, args(1)), a);
  assert.notEqual(memo('a', f, args(2)), a);
  assert.equal(calls, 3);
});

test('unit keys bypass caching while falsey results remain cached', () => {
  for (const result of [null, false, 0, '']) {
    reset();
    let calls = 0;
    const f = () => { calls++; return result; };
    assert.equal(memo('key', f, args()), result);
    assert.equal(memo('key', f, args()), result);
    memo(undefined, f, args());
    memo(undefined, f, args());
    assert.equal(calls, 3);
  }
});

test('function identity is part of the cache key', () => {
  reset();
  const a = () => 'a';
  const b = () => 'b';
  assert.equal(memo('same', a, args()), 'a');
  assert.equal(memo('same', b, args()), 'b');
  assert.equal(memo('same', a, args()), 'a');
});

test('one function cache can be cleared without invalidating another', () => {
  reset();
  let aCalls = 0;
  let bCalls = 0;
  const a = () => { aCalls++; return 'a'; };
  const b = () => { bCalls++; return 'b'; };
  memo('same', a, args());
  memo('same', b, args());
  clearFunction(a);
  memo('same', a, args());
  memo('same', b, args());
  assert.equal(aCalls, 2);
  assert.equal(bCalls, 1);
});

test('frames reuse retained entries and prune unused keys', () => {
  reset();
  let calls = 0;
  const f = xs => { calls++; return { x: xs[0] }; };
  begin();
  const a = memo('a', f, args(1));
  memo('b', f, args(2));
  finish();
  begin();
  assert.equal(memo('a', f, args(1)), a);
  assert.equal(memo('a', f, args(1)), a);
  finish();
  assert.equal(calls, 2);
  begin();
  memo('b', f, args(2));
  finish();
  assert.equal(calls, 3);
});

test('current-frame values take precedence over previous-frame entries', () => {
  reset();
  let calls = 0;
  const f = xs => { calls++; return xs[0]; };
  begin();
  assert.equal(memo('a', f, args(1)), 1);
  finish();
  begin();
  assert.equal(memo('a', f, args(2)), 2);
  assert.equal(memo('a', f, args(2)), 2);
  finish();
  assert.equal(calls, 2);
});
