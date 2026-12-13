# anchor-state

`.deref` returns `Option<Any>`: a missing path is `Option :none`, while
an explicitly stored boxed `nil` is `Option :some (any:box nil)`. Callers must
handle the Option and downcast with `any:downcast` instead of treating the
result as an unboxed value or nullable data.
`.set!` still returns the updated shared state Map, not Unit.

Upgrade with a full reload/restart: anchors now carry their storage Ref as well
as their path. Do not retain old anchor instances across hot reload. The shared
state Ref and path identity remain unchanged.

```cirru
; ns app.demo $ :require
    memof.anchor :refer $ anchor-state identity-path

let
    *a $ memof.anchor/anchor-state $ any:box :s0
  do
    .set! *a $ any:box 1
    match (.deref *a)
      (:some value) $ println (any:downcast value Number)
      (:none) $ println |missing
```

The same path reuses stored state:

```cirru
; ns app.demo $ :require
    memof.anchor :refer $ anchor-state

let
    *a $ memof.anchor/anchor-state $ any:box :s0
  .set! *a $ any:box 1

let
    *a $ memof.anchor/anchor-state $ any:box :s0
  .deref *a
```

The last expression returns `Option :some (any:box 1)`. Generic anchor shapes retain the
same `K` and `V` across path, `Ref<Map<K,V>>`, reads, and writes. The public
`anchor-state` helper uses the closed heterogeneous `Map Any Any` global store,
so keys and values are boxed with `any:box` and recovered with `any:downcast`.

Path macro:

```cirru
; ns app.demo $ :require
    memof.anchor :refer $ identity-path

, memof.anchor/identity-path 's0
```
