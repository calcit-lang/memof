# memof1-call

## Closed `Any` calls with zero, one, two, or variadic arguments

Use `memof1-call-nullary`, `memof1-call-unary`, `memof1-call-binary`, or
variadic `memof1-call` to memoize closed `Any`-boxed callbacks without
`Dynamic` or `unsafe-coerce`. All four share the same single-slot cache,
including function identity, the complete argument list, clearing and reset.
缓存用实际执行的函数和完整参数列表查找结果，参数与返回值通过封闭存在类型 `Any`（`any:box` / `any:downcast`）传递。

```cirru
; ns app.demo $ :require
    memof.once :refer $ memof1-call-unary

let
    inc-boxed $ fn (x)
      hint-fn $ Fn Any (-> Any)
      any:box $ inc $ .unwrap-or (any:downcast x Number) 0
  memof.once/memof1-call-unary inc-boxed $ any:box 2
```

```cirru
; ns app.demo $ :require
    memof.once :refer $ memof1-call-nullary

let
    header $ fn ()
      hint-fn $ Fn $ -> Any
      any:box |header
  memof.once/memof1-call-nullary header
```

```cirru
; ns app.demo $ :require
    memof.once :refer $ memof1-call-binary

let
    label $ fn (name active?)
      hint-fn $ Fn Any Any $ -> Any
      let
          n $ .unwrap-or (any:downcast name String) |
          a $ .unwrap-or (any:downcast active? Bool) false
        any:box $ if a n |inactive
  memof.once/memof1-call-binary label (any:box |demo) (any:box true)
```

```cirru
; ns app.demo $ :require
    memof.once :refer $ memof1-call memof1-call-by reset-memof1-caches!

let
    add3 $ fn (xs)
      hint-fn $ Fn (List Any) (-> Any)
      any:box $ foldl xs 0 $ fn (acc item)
        hint-fn $ Fn Number Any (-> Number)
        + acc $ .unwrap-or (any:downcast item Number) 0
  do
    memof.once/memof1-call add3 $ [] (any:box 1) (any:box 2) (any:box 3)
    memof.once/memof1-call-by (any:box :a-unique-key) add3 $ [] (any:box 1) (any:box 2) (any:box 3)
    , memof.once/reset-memof1-caches!
```

Clear cache for one function:

```cirru
; ns app.demo $ :require
    memof.once :refer $ clear-memof1-function!

let
    f $ fn (x) (+ x 1)
  memof.once/clear-memof1-function! f
```

## Frame-managed keyed memoization

`memof1-call-by` accepts a key before the function and its arguments. When a
memo frame is active, calls are reused inside the frame and the cache is
replaced at `finish-memof1-frame!`, so keys not used by the current frame are
pruned. This is useful for rebuilding a tree where keyed entries can disappear
between renders. A `nil` (or boxed `nil`) key always bypasses memoization.

```cirru
; ns app.demo $ :require
    memof.once :refer $ begin-memof1-frame! finish-memof1-frame! memof1-call-by

let
    build-item $ fn (xs)
      hint-fn $ Fn (List Any) (-> Any)
      let
          x $ .unwrap-or (.and-then (first xs) (fn (v) (any:downcast v Number))) 0
        any:box $ + x 1
  do
    memof.once/begin-memof1-frame!
    let
        first-item $ memof.once/memof1-call-by (any:box :first) build-item $ [] (any:box 1)
        second-item $ memof.once/memof1-call-by (any:box :second) build-item $ [] (any:box 2)
      memof.once/finish-memof1-frame!
      , [] first-item second-item
```

Use `reset-memof1-caches!` when the owning lifecycle is reset. A frame should
be finished after all memoized calls for that frame have completed.

```cirru
; ns app.demo $ :require
    memof.once :refer $ memof1-as

, memof.once/memof1-as |key (+ 1 2)
```
