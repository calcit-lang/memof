
{}
  :about "|Machine-generated snapshot. Do not edit directly — changes will be overwritten. Use `calcit query` to inspect and `calcit edit`/`calcit tree` to modify. Run `calcit docs agents --contract` before mutations; use `--full` for first orientation or changed contract digest. Manual edits must follow format and schema conventions, then run `calcit edit format`."
  :package |memof
  :entries $ {} $ :default
    {} (:description |) (:init-fn 'memof.main/main!) (:mode :native) (:reload-fn 'memof.main/reload!) (:target :native)
      :feature-policy $ {}
      :modules $ []
      :type-slots $ {}
  :files $ {}
    'memof.anchor $ %{} 'FileEntry
      :defs $ {}
        '*anchor-states $ %{} 'CodeEntry
          :doc "|Global atom storing all anchor states, mapping paths to their values"
          :code $ quote $ defref *anchor-states ({})
          :examples $ []
          :schema $ quote $ Ref (Map Any Any) (:open :cache)
        'StateAnchor $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def StateAnchor StateAnchorShape
          :examples $ []
          :schema $ quote StructDef
        'StateAnchorImpl $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defimpl StateAnchorShape StateAnchorTrait
            .deref $ fn (self)
              hint-fn $ Fn (StateAnchorShape K V)
                -> $ Option V
                :generics K V
              get
                deref $ :states self
                :path self
            .set! $ fn (self value)
              hint-fn $ Fn (StateAnchorShape K V) V
                -> $ Map K V
                :generics K V
              swap! (:states self)
                fn (states key next-value)
                  hint-fn $ Fn (Map K V) K V $ -> (Map K V)
                  .assoc states key next-value
                :path self
                , value
          :examples $ []
          :schema $ quote Impl
        'StateAnchorShape $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct StateAnchorShape (:generics K V) (:path K)
            :states $ Ref $ Map K V
            :impls StateAnchorTrait
          :examples $ []
          :schema $ quote StructDef
        'StateAnchorTrait $ %{} 'CodeEntry (:doc |)
          :code $ quote $ deftrait StateAnchorTrait
            .deref $ Fn (StateAnchorShape K V)
              -> $ Option V
              :generics K V
            .set! $ Fn (StateAnchorShape K V) V
              -> $ Map K V
              :generics K V
          :examples $ []
          :schema $ quote Trait
        'anchor-state $ %{} 'CodeEntry
          :doc "|Creates an anchor state for storing local state at a specific path. Similar to React Hooks internal state implementation."
          :code $ quote $ defn anchor-state (path) (StateAnchor :path path :states *anchor-states)
          :examples $ [] $ quote
            [] $ let
                *a $ anchor-state $ any:box :example-path
              do
                .set! *a $ any:box 1
                .deref *a
          :schema $ quote $ Fn Any
            -> $ StateAnchorShape Any Any
          :tests $ []
            %{} 'TestEntry (:name |retains-state-for-identity-path)
              :code $ quote $ do
                reset! memof.anchor/*anchor-states $ {}
                let
                    *a $ memof.anchor/anchor-state $ any:box :path
                  is $
                    .deref *a
                    , .none?
                  let
                      next-nil $ .set! *a $ any:box nil
                    is $ = 1 $ count next-nil
                  match (.deref *a)
                    (:some value)
                      is $ = (Some nil) (any:downcast value Nil)
                    (:none) (is false)
                  let
                      next-one $ .set! *a $ any:box 1
                    is $ = 1 $ count next-one
                  match (.deref *a)
                    (:some value)
                      is $ = (Some 1) (any:downcast value Number)
                    (:none) (is false)
                let
                    *a $ memof.anchor/anchor-state $ any:box :path
                  match (.deref *a)
                    (:some value)
                      is $ = (Some 1) (any:downcast value Number)
                    (:none) (is false)
              :tags $ #{} :core :unit
            %{} 'TestEntry (:name |typed-storage-aliases-and-watchers)
              :code $ quote $ let
                  states $ ref $ {} (|counter 1) (|other 9)
                  anchor $ memof.anchor/StateAnchor :path |counter :states states
                  alias $ memof.anchor/StateAnchor :path |counter :states states
                  *changes $ ref 0
                add-watch! states :count $ fn (new-state old-state)
                  assert= (Some 9) (.get new-state |other)
                  assert= (Some 9) (.get old-state |other)
                  swap! *changes inc
                  , &unit
                assert= (Some 1) (.deref alias)
                assert=
                  {} (|counter 2) (|other 9)
                  .set! anchor 2
                assert= 1 @*changes
                assert= (Some 2) (.deref alias)
                assert=
                  {} (|counter 3) (|other 9)
                  .set! alias 3
                assert= 2 @*changes
                assert= (Some 3) (.deref anchor)
                remove-watch! states :count
                , &unit
              :tags $ #{} :core :unit
        'identity-path $ %{} 'CodeEntry
          :doc "|Extracts the full path of a symbol in format \"<ns> / <def> / <sym>\". Used to generate unique identifiers for anchor states."
          :code $ quote $ defmacro identity-path (s0)
            &let
              raw-edn $ &extract-code-into-edn s0
              &let
                edn-res $ edn:parse $ format-cirru-edn raw-edn
                &let
                  sym-map $ match edn-res
                    (:ok v)
                      match v
                        (:map m) (Some m)
                        (:list xs)
                          match (get xs 1)
                            (:some elem)
                              match elem
                                (:map m) (Some m)
                                _ None
                            (:none) None
                        _ None
                    (:err _) None
                  match sym-map
                    (:some m)
                      &let
                        is-sym $ match
                          get m $ EdnValue :tag |kind
                          (:some kv)
                            = kv $ EdnValue :tag |symbol
                          (:none) false
                        if (not is-sym)
                          raise $ str "|expected a symbol, got: " s0
                          &let
                            get-str $ fn (k)
                              hint-fn $ Fn String $ -> String
                              match
                                get m $ EdnValue :tag k
                                (:some fv)
                                  match fv
                                    (:string s) s
                                    _ $ raise $ str "|expected string field for " k
                                (:none)
                                  raise $ str "|missing field " k
                            str (get-str |ns) "| / " (get-str |at-def) "| / " $ get-str |val
                    (:none)
                      raise $ str "|expected symbol, got: " s0
          :examples $ [] $ quote
            [] $ identity-path s0
          :schema $ quote $ Macro Syntax
            -> $ Expr String
          :tests $ [] $ %{} 'TestEntry (:name |extracts-symbol-and-quoted-path)
            :code $ quote $ let
                direct $ memof.anchor/identity-path my-sym
                quoted $ memof.anchor/identity-path 'my-sym
              do (assert= direct quoted)
                assert= true $ .starts-with? direct "|memof.anchor / "
                assert= true $ .ends-with? direct "| / my-sym"
            :tags $ #{} :core :unit
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns memof.anchor
          :require $ calcit.test :refer $ is
    'memof.main $ %{} 'FileEntry
      :defs $ {}
        'main! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn main! () (println |Started.) &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io)
        'reload! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn reload! () (println |Reloaded!) &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns memof.main
    'memof.once $ %{} 'FileEntry
      :defs $ {}
        '*frame-keyed-call-caches $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *frame-keyed-call-caches ([])
          :examples $ []
          :schema $ quote $ Ref
            List $ KeyedSlot AnyFn Any Any Any
            :open :cache
        '*keyed-call-caches $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *keyed-call-caches ([])
          :examples $ []
          :schema $ quote $ Ref
            List $ KeyedSlot AnyFn Any Any Any
            :open :cache
        '*memo-frame-active? $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *memo-frame-active? false
          :examples $ []
          :schema $ quote $ Ref Bool
        '*once-caches $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *once-caches ({})
          :examples $ []
          :schema $ quote $ Ref (Map Any Any) (:open :cache)
        '*singleton-call-caches $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *singleton-call-caches ([])
          :examples $ []
          :schema $ quote $ Ref
            List $ SingletonSlot AnyFn Any Any
            :open :cache
        'KeyedSlot $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct KeyedSlot (:generics F K A V) (:fn F)
            :entries $ Map K $ MemoEntry A V
          :examples $ []
          :schema $ quote StructDef
        'MemoEntry $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct MemoEntry (:generics A V)
            :args $ List A
            :value V
          :examples $ []
          :schema $ quote StructDef
        'SingletonSlot $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct SingletonSlot (:generics F A V) (:fn F)
            :entry $ MemoEntry A V
          :examples $ []
          :schema $ quote StructDef
        'begin-memof1-frame! $ %{} 'CodeEntry
          :doc "|Start a frame-managed keyed memoization frame for memof1-call-by. Call finish-memof1-frame! after all memoized calls for the frame."
          :code $ quote $ defn begin-memof1-frame! ()
            reset! *frame-keyed-call-caches $ []
            reset! *memo-frame-active? true
            , &unit
          :examples $ [] $ quote (do memof.once/begin-memof1-frame! memof.once/finish-memof1-frame!)
          :schema $ quote $ Fn (-> Unit) (:features :state)
        'clear-memof1-function! $ %{} 'CodeEntry
          :doc "|Clear singleton, persistent keyed, and current-frame memo entries associated with one function identity."
          :code $ quote $ defn clear-memof1-function! (f) (swap! *singleton-call-caches remove-singleton-entry f) (swap! *keyed-call-caches remove-keyed-entry f) (swap! *frame-keyed-call-caches remove-keyed-entry f) &unit
          :examples $ [] $ quote
            let
                f $ fn (x) (+ x 1)
              memof.once/clear-memof1-function! f
          :schema $ quote $ Fn AnyFn (-> Unit) (:features :state) (:open :reflect)
        'finish-memof1-frame! $ %{} 'CodeEntry
          :doc "|Finish the current frame-managed keyed memoization frame and replace the persistent keyed cache with entries used in this frame."
          :code $ quote $ defn finish-memof1-frame! ()
            if @*memo-frame-active? $ reset! *keyed-call-caches @*frame-keyed-call-caches
            reset! *memo-frame-active? false
            reset! *frame-keyed-call-caches $ []
            , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :state)
        'memof1-as $ %{} 'CodeEntry
          :doc "|Memoize an expression by key. The expression is evaluated at most once for each key until the cache is reset."
          :code $ quote $ defmacro memof1-as (key v)
            quasiquote $ memof.once/memof1-once-or-put! (any:box ~key)
              fn ()
                hint-fn $ Fn $ -> Any
                any:box ~v
          :examples $ []
          :schema $ quote $ Macro Syntax Syntax
            -> $ Expr Any
          :tests $ []
            %{} 'TestEntry (:name |memoizes-expression-by-key)
              :code $ quote $ do
                reset! memof.once/*once-caches $ {}
                let
                    *calls $ ref 0
                  is $ = (Some 0)
                    any:downcast
                      memof.once/memof1-as :key $ do (swap! *calls inc) 0
                      , Number
                  is $ = (Some 0)
                    any:downcast
                      memof.once/memof1-as :key $ do (swap! *calls inc) 0
                      , Number
                  is $ &= 1 @*calls
              :tags $ #{} :core :unit
            %{} 'TestEntry (:name |method-write-preserves-lazy-falsey-results)
              :code $ quote $ do (memof.once/reset-memof1-caches!)
                let
                    cache 42
                    key :method-write
                    value false
                    *key-calls $ ref 0
                    *computations $ ref 0
                  assert= (Some false)
                    any:downcast
                      memof.once/memof1-as
                        do (swap! *key-calls inc) key
                        do (swap! *computations inc) value
                      , Bool
                  assert= (Some false)
                    any:downcast
                      memof.once/memof1-as
                        do (swap! *key-calls inc) key
                        do (swap! *computations inc) true
                      , Bool
                  assert= 2 @*key-calls
                  assert= 1 @*computations
                  assert= 42 cache
                  assert= (Some nil)
                    any:downcast
                      memof.once/memof1-as :cached-nil $ do (swap! *computations inc) nil
                      , Nil
                  assert= (Some nil)
                    any:downcast
                      memof.once/memof1-as :cached-nil $ do (swap! *computations inc) 9
                      , Nil
                  assert= 2 @*computations
              :tags $ #{} :core :unit
        'memof1-call $ %{} 'CodeEntry
          :doc "|Memoize a function call by function and its full argument list."
          :code $ quote $ defn memof1-call (f & args)
            memof1-call-with-args f args $ fn ()
              hint-fn $ Fn $ -> Any
              f & args
          :examples $ []
          :schema $ quote $ Fn
            Fn (& Any) (-> Any)
            & Any
            -> Any
            :features :erased-cache :state
          :tests $ []
            %{} 'TestEntry (:name |memoizes-matching-call)
              :code $ quote $ do
                reset! memof.once/*singleton-call-caches $ []
                let
                    sum-boxed $ fn (& xs)
                      hint-fn $ Fn (& Any) (-> Any)
                      any:box $ foldl xs 0 $ fn (acc item)
                        hint-fn $ Fn Number Any $ -> Number
                        + acc $ .unwrap-or (any:downcast item Number) 0
                  is $ = (Some 6)
                    any:downcast
                      memof.once/memof1-call sum-boxed (any:box 1) (any:box 2) (any:box 3)
                      , Number
                  is $ = (Some 6)
                    any:downcast
                      memof.once/memof1-call sum-boxed (any:box 1) (any:box 2) (any:box 3)
                      , Number
              :tags $ #{} :core :unit
            %{} 'TestEntry (:name |reuses-same-callable-and-replaces-arguments)
              :code $ quote $ do (memof.once/reset-memof1-caches!)
                let
                    *calls $ ref 0
                    add3 $ fn (& xs)
                      hint-fn $ Fn (& Any) (-> Any)
                      swap! *calls inc
                      any:box $ foldl xs 0 $ fn (acc item)
                        hint-fn $ Fn Number Any $ -> Number
                        + acc $ .unwrap-or (any:downcast item Number) 0
                  assert= (Some 6)
                    any:downcast
                      memof.once/memof1-call add3 (any:box 1) (any:box 2) (any:box 3)
                      , Number
                  assert= (Some 6)
                    any:downcast
                      memof.once/memof1-call add3 (any:box 1) (any:box 2) (any:box 3)
                      , Number
                  assert= 1 @*calls
                  assert= (Some 7)
                    any:downcast
                      memof.once/memof1-call add3 (any:box 1) (any:box 2) (any:box 4)
                      , Number
                  assert= (Some 7)
                    any:downcast
                      memof.once/memof1-call add3 (any:box 1) (any:box 2) (any:box 4)
                      , Number
                  assert= 2 @*calls
                  assert= (Some 6)
                    any:downcast
                      memof.once/memof1-call add3 (any:box 1) (any:box 2) (any:box 3)
                      , Number
                  assert= 3 @*calls
              :tags $ #{} :core :unit
            %{} 'TestEntry (:name |isolates-cache-by-callable)
              :code $ quote $ do (memof.once/reset-memof1-caches!)
                let
                    *inc-calls $ ref 0
                    *double-calls $ ref 0
                    f-inc $ fn (& xs)
                      hint-fn $ Fn (& Any) (-> Any)
                      swap! *inc-calls inc
                      let
                          n $ .unwrap-or
                            .and-then (first xs)
                              fn (x) (any:downcast x Number)
                            , 0
                        any:box $ + n 1
                    f-double $ fn (& xs)
                      hint-fn $ Fn (& Any) (-> Any)
                      swap! *double-calls inc
                      let
                          n $ .unwrap-or
                            .and-then (first xs)
                              fn (x) (any:downcast x Number)
                            , 0
                        any:box $ * n 2
                  assert= (Some 3)
                    any:downcast
                      memof.once/memof1-call f-inc $ any:box 2
                      , Number
                  assert= (Some 4)
                    any:downcast
                      memof.once/memof1-call f-double $ any:box 2
                      , Number
                  assert= (Some 3)
                    any:downcast
                      memof.once/memof1-call f-inc $ any:box 2
                      , Number
                  assert= (Some 4)
                    any:downcast
                      memof.once/memof1-call f-double $ any:box 2
                      , Number
                  assert= 1 @*inc-calls
                  assert= 1 @*double-calls
              :tags $ #{} :core :unit
        'memof1-call-binary $ %{} 'CodeEntry
          :doc "|Memoize a two-argument callback with independent argument types and preserve its return type R. Shares the single-slot cache and clearing with memof1-call."
          :code $ quote $ defn memof1-call-binary (f first-arg second-arg)
            memof1-call-with-args f ([] first-arg second-arg)
              fn ()
                hint-fn $ Fn $ -> Any
                f first-arg second-arg
          :examples $ []
          :schema $ quote $ Fn
            Fn Any Any $ -> Any
            , Any Any (-> Any) (:features :erased-cache :state)
          :tests $ [] $ %{} 'TestEntry (:name |shares-cache-with-variadic-call)
            :code $ quote $ do (reset-memof1-caches!)
              let
                  calls $ ref 0
                  label $ fn (& xs)
                    hint-fn $ Fn (& Any) (-> Any)
                    swap! calls inc
                    let
                        name $ .unwrap-or
                          .and-then (nth xs 0)
                            fn (x) (any:downcast x String)
                          , |
                        active? $ .unwrap-or
                          .and-then (nth xs 1)
                            fn (x) (any:downcast x Bool)
                          , false
                      any:box $ if active? name |inactive
                assert= (Some |demo)
                  any:downcast
                    memof1-call label (any:box |demo) (any:box true)
                    , String
                assert= (Some |demo)
                  any:downcast
                    memof1-call-binary label (any:box |demo) (any:box true)
                    , String
                assert= 1 @calls
                assert= (Some |inactive)
                  any:downcast
                    memof1-call-binary label (any:box |demo) (any:box false)
                    , String
                assert= (Some |inactive)
                  any:downcast
                    memof1-call label (any:box |demo) (any:box false)
                    , String
                assert= 2 @calls
            :tags $ #{} :core :unit
        'memof1-call-by $ %{} 'CodeEntry
          :doc "|Memoize a keyed function call. The cache identity is function, key, and full argument list. A nil key bypasses memoization. When a memo frame is active, entries are collected for that frame and inactive keys are pruned at finish-memof1-frame!."
          :code $ quote $ defn memof1-call-by (key f & args)
            match (nil->option key)
              (:none) (f & args)
              (:some cache-key)
                match (any:downcast cache-key Nil)
                  (:some _) (f & args)
                  (:none)
                    let
                        cached-entry $ match (read-keyed-entry @*frame-keyed-call-caches f cache-key)
                          (:some entry) (Some entry)
                          (:none) (read-keyed-entry @*keyed-call-caches f cache-key)
                      match cached-entry
                        (:some entry)
                          if
                            &= args $ :args entry
                            if @*memo-frame-active?
                              do (swap! *frame-keyed-call-caches put-keyed-entry f cache-key entry) (:value entry)
                              :value entry
                            let
                                ret $ f & args
                                next-entry $ MemoEntry :args args :value ret
                              if @*memo-frame-active? (swap! *frame-keyed-call-caches put-keyed-entry f cache-key next-entry) (swap! *keyed-call-caches put-keyed-entry f cache-key next-entry)
                              , ret
                        (:none)
                          let
                              ret $ f & args
                              next-entry $ MemoEntry :args args :value ret
                            if @*memo-frame-active? (swap! *frame-keyed-call-caches put-keyed-entry f cache-key next-entry) (swap! *keyed-call-caches put-keyed-entry f cache-key next-entry)
                            , ret
          :examples $ [] $ quote
            [] $ let
                sum-boxed $ fn (& xs)
                  hint-fn $ Fn (& Any) (-> Any)
                  any:box $ foldl xs 0 $ fn (acc item)
                    hint-fn $ Fn Number Any $ -> Number
                    + acc $ .unwrap-or (any:downcast item Number) 0
              memof1-call-by (any:box :demo) sum-boxed (any:box 1) (any:box 2) (any:box 3)
          :schema $ quote $ Fn Any
            Fn (& Any) (-> Any)
            & Any
            -> Any
            :features :erased-cache :state
          :tests $ [] $ %{} 'TestEntry (:name |keyed-cache-and-nil-bypass)
            :code $ quote $ do
              reset! memof.once/*keyed-call-caches $ []
              reset! memof.once/*frame-keyed-call-caches $ []
              reset! memof.once/*memo-frame-active? false
              let
                  *calls $ ref 0
                  add3 $ fn (& xs)
                    hint-fn $ Fn (& Any) (-> Any)
                    swap! *calls inc
                    any:box $ foldl xs 0 $ fn (acc item)
                      hint-fn $ Fn Number Any $ -> Number
                      + acc $ .unwrap-or (any:downcast item Number) 0
                is $ = (Some 6)
                  any:downcast
                    memof.once/memof1-call-by (any:box :a) add3 (any:box 1) (any:box 2) (any:box 3)
                    , Number
                is $ = (Some 6)
                  any:downcast
                    memof.once/memof1-call-by (any:box :a) add3 (any:box 1) (any:box 2) (any:box 3)
                    , Number
                is $ = (Some 6)
                  any:downcast
                    memof.once/memof1-call-by (any:box nil) add3 (any:box 1) (any:box 2) (any:box 3)
                    , Number
                is $ &= 2 @*calls
            :tags $ #{} :core :unit
        'memof1-call-nullary $ %{} 'CodeEntry
          :doc "|Memoize a zero-argument callback and preserve its return type R. Shares the single-slot cache and clearing with memof1-call."
          :code $ quote $ defn memof1-call-nullary (f)
            memof1-call-with-args f ([])
              fn ()
                hint-fn $ Fn $ -> Any
                f
          :examples $ []
          :schema $ quote $ Fn
            Fn $ -> Any
            -> Any
            :features :erased-cache :state
          :tests $ [] $ %{} 'TestEntry (:name |preserves-typed-return-and-shares-cache)
            :code $ quote $ do
              reset! *singleton-call-caches $ []
              let
                  calls $ ref 0
                  make-label $ fn (& _xs)
                    hint-fn $ Fn (& Any) (-> Any)
                    swap! calls inc
                    any:box |label
                assert= (Some |label)
                  any:downcast (memof1-call make-label) String
                assert= (Some |label)
                  any:downcast (memof1-call-nullary make-label) String
                assert= 1 @calls
                clear-memof1-function! make-label
                assert= (Some |label)
                  any:downcast (memof1-call-nullary make-label) String
                assert= (Some |label)
                  any:downcast (memof1-call make-label) String
                assert= 2 @calls
            :tags $ #{} :core :unit
        'memof1-call-unary $ %{} 'CodeEntry
          :doc "|Memoize one argument while preserving Fn<A,R> -> R. Reuses the existing function/argument single-slot cache; the trusted cache-return restoration stays inside Memof."
          :code $ quote $ defn memof1-call-unary (f arg)
            memof1-call-with-args f ([] arg)
              fn ()
                hint-fn $ Fn $ -> Any
                f arg
          :examples $ []
          :schema $ quote $ Fn
            Fn Any $ -> Any
            , Any (-> Any) (:features :erased-cache :state)
          :tests $ []
            %{} 'TestEntry (:name |preserves-callback-return)
              :code $ quote $ let
                  inc-boxed $ fn (x)
                    hint-fn $ Fn Any $ -> Any
                    any:box $ inc $ .unwrap-or (any:downcast x Number) 0
                is $ = (Some 3)
                  any:downcast
                    memof.once/memof1-call-unary inc-boxed $ any:box 2
                    , Number
              :tags $ #{} :unit
            %{} 'TestEntry (:name |shares-cache-clearing-and-argument-replacement)
              :code $ quote $ do (memof.once/reset-memof1-caches!)
                let
                    *calls $ ref 0
                    f $ fn (& xs)
                      hint-fn $ Fn (& Any) (-> Any)
                      swap! *calls inc
                      let
                          v $ .unwrap-or
                            .and-then (first xs)
                              fn (x) (any:downcast x Number)
                            , 0
                        any:box $ * v 10
                  assert= (Some 20)
                    any:downcast
                      memof.once/memof1-call-unary f $ any:box 2
                      , Number
                  assert= (Some 20)
                    any:downcast
                      memof.once/memof1-call-unary f $ any:box 2
                      , Number
                  assert= (Some 20)
                    any:downcast
                      memof.once/memof1-call f $ any:box 2
                      , Number
                  assert= 1 @*calls
                  assert= (Some 30)
                    any:downcast
                      memof.once/memof1-call-unary f $ any:box 3
                      , Number
                  assert= 2 @*calls
                  memof.once/clear-memof1-function! f
                  assert= (Some 20)
                    any:downcast
                      memof.once/memof1-call-unary f $ any:box 2
                      , Number
                  assert= 3 @*calls
              :tags $ #{} :unit
        'memof1-call-with-args $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn memof1-call-with-args (f args compute)
            match
              .and-then (read-singleton-entry @*singleton-call-caches f)
                fn (entry)
                  hint-fn $ Fn (MemoEntry Any Any)
                    -> $ Option $ MemoEntry Any Any
                  if
                    &= args $ :args entry
                    Some entry
                    , None
              (:some entry) (:value entry)
              (:none)
                let
                    ret $ compute
                    cache-entry $ MemoEntry :args args :value ret
                  swap! *singleton-call-caches put-singleton-entry f cache-entry
                  , ret
          :examples $ []
          :schema $ quote $ Fn AnyFn (List Any)
            Fn $ -> Any
            -> Any
            :features :erased-cache :state
            :open :reflect
        'memof1-once-or-put! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn memof1-once-or-put! (key compute)
            match (calcit.core/get @*once-caches key)
              (:some v) v
              (:none)
                let
                    result $ compute
                  swap! *once-caches
                    fn (cache k v)
                      hint-fn $ Fn (Map Any Any) Any Any $ -> (Map Any Any)
                      .assoc cache k v
                    , key result
                  , result
          :examples $ []
          :schema $ quote $ Fn Any
            Fn $ -> Any
            -> Any
            :features :erased-cache :state
        'put-keyed-entry $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn put-keyed-entry (cache f key entry)
            let
                existing $ foldl cache
                  assert-type None $ Option $ Map K (MemoEntry A V)
                  fn (acc slot)
                    hint-fn $ Fn
                      Option $ Map K $ MemoEntry A V
                      KeyedSlot F K A V
                      -> $ Option $ Map K (MemoEntry A V)
                    match acc
                      (:some _) acc
                      (:none)
                        if
                          &= (:fn slot) f
                          Some $ :entries slot
                          , None
                by-key $ match existing
                  (:some m) m
                  (:none)
                    assert-type (&{})
                      Map K $ MemoEntry A V
                rest-slots $ filter cache $ fn (slot)
                  hint-fn $ Fn (KeyedSlot F K A V) (-> Bool)
                  not $ &= (:fn slot) f
              append rest-slots $ KeyedSlot :fn f :entries $ .assoc by-key key entry
          :examples $ []
          :schema $ quote $ Fn
            List $ KeyedSlot F K A V
            , F K (MemoEntry A V)
              -> $ List $ KeyedSlot F K A V
              :generics F K A V
        'put-singleton-entry $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn put-singleton-entry (cache f entry)
            let
                rest-slots $ filter cache $ fn (slot)
                  hint-fn $ Fn (SingletonSlot F A V) (-> Bool)
                  not $ &= (:fn slot) f
              append rest-slots $ SingletonSlot :fn f :entry entry
          :examples $ []
          :schema $ quote $ Fn
            List $ SingletonSlot F A V
            , F (MemoEntry A V)
              -> $ List $ SingletonSlot F A V
              :generics F A V
        'read-keyed-entry $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn read-keyed-entry (cache f key)
            foldl cache
              assert-type None $ Option $ MemoEntry A V
              fn (acc slot)
                hint-fn $ Fn
                  Option $ MemoEntry A V
                  KeyedSlot F K A V
                  -> $ Option $ MemoEntry A V
                match acc
                  (:some _) acc
                  (:none)
                    if
                      &= (:fn slot) f
                      get (:entries slot) key
                      , None
          :examples $ []
          :schema $ quote $ Fn
            List $ KeyedSlot F K A V
            , F K
              -> $ Option $ MemoEntry A V
              :generics F K A V
        'read-singleton-entry $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn read-singleton-entry (cache f)
            foldl cache
              assert-type None $ Option $ MemoEntry A V
              fn (acc slot)
                hint-fn $ Fn
                  Option $ MemoEntry A V
                  SingletonSlot F A V
                  -> $ Option $ MemoEntry A V
                match acc
                  (:some _) acc
                  (:none)
                    if
                      &= (:fn slot) f
                      Some $ :entry slot
                      , None
          :examples $ []
          :schema $ quote $ Fn
            List $ SingletonSlot F A V
            , F
              -> $ Option $ MemoEntry A V
              :generics F A V
        'remove-keyed-entry $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn remove-keyed-entry (cache f)
            filter cache $ fn (slot)
              hint-fn $ Fn (KeyedSlot F K A V) (-> Bool)
              not $ &= (:fn slot) f
          :examples $ []
          :schema $ quote $ Fn
            List $ KeyedSlot F K A V
            , F
              -> $ List $ KeyedSlot F K A V
              :generics F K A V
        'remove-singleton-entry $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn remove-singleton-entry (cache f)
            filter cache $ fn (slot)
              hint-fn $ Fn (SingletonSlot F A V) (-> Bool)
              not $ &= (:fn slot) f
          :examples $ []
          :schema $ quote $ Fn
            List $ SingletonSlot F A V
            , F
              -> $ List $ SingletonSlot F A V
              :generics F A V
        'reset-memof1-caches! $ %{} 'CodeEntry
          :doc "|Reset all memoization caches and leave frame-managed memoization inactive."
          :code $ quote $ defn reset-memof1-caches! ()
            reset! *singleton-call-caches $ []
            reset! *keyed-call-caches $ []
            reset! *frame-keyed-call-caches $ []
            reset! *memo-frame-active? false
            reset! *once-caches $ {}
            , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :state)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns memof.once
          :require $ calcit.test :refer $ is
