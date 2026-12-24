## Memof for Calcit

<a href="https://repo.calcit-lang.org/calcit-viewer/?repo=calcit-lang/memof" target="_blank" rel="noopener noreferrer">Browse <code>calcit.cirru</code> online in Calcit Viewer</a>

A memoization and scoped-state library for Calcit applications. Its APIs cover
single-slot and keyed memoization, frame-managed cache lifecycles, and
identity-path based state.

### 使用者影响：当前源码

当前候选 **0.0.72** 配对正式 Calcit CLI / `@calcit/procs` **0.74.4**；正式 tag 发布后请同步工具链并重新生成 JS。
- 全量 15 个定义附着测试通过内置 `calcit calcit.cirru test --backend native,js --require-match` 在 Native 与 JS 上验证，不再需要单独检出外部测试脚本。
- 纯槽位管理辅助函数（`put-singleton-entry` / `read-singleton-entry` / `remove-singleton-entry` / `put-keyed-entry` / `read-keyed-entry` / `remove-keyed-entry` 与 `MemoEntry` / `SingletonSlot` / `KeyedSlot`）为纯 Static Core 实现，已通过 `calcit calcit.cirru test --tag pure --backend native,js,wasm --require-match` 在 Native、JS 与 WASM 上同步验证。
- **WASM / Static Core 边界限制**：全局缓存与 Anchor 存储（`*singleton-call-caches`、`*keyed-call-caches`、`*frame-keyed-call-caches`、`*once-caches`、`*anchor-states`）需要在 `Ref` 中保存任意闭包（`AnyFn`）与异构存在值（`Any`），`StateAnchorShape<K,V>` 的 `Ref<Map<K,V>>` 含无约束泛型参数，`identity-path` 使用 `&extract-code-into-edn` 反射；这些能力超出 WASM/Static Core 的静态无环 `RefSafe` 约束，因此完整缓存与 Anchor 运行时 API 仅支持 Native 与 JS 后端。
- 文档示例同步更新为 `fn-type`（替代 0.69.0 退役的 `hint-fn`）。
- 既有缓存命中、函数/结果身份、Anchor Option 与逐定义质量预算保持不变。

历史版本：候选 0.0.63 配对 **0.61.0**，已发布 0.0.62 配对 0.60.1，0.0.61 配对 0.58.2，0.0.60 配对 0.58.1，0.0.59 配对 0.58.0，0.0.58 配对 0.57.0，0.0.57 配对 0.53.0，0.0.56 配对 0.52.0，0.0.55 配对 0.51.0，0.0.54 配对 0.47.1，0.0.53 配对 0.46.0，已发布 0.0.52 配对 0.45.1，使用 Calcit 0.38.0 的项目可继续用已发布的 0.0.50。 共享测试运行器所需的 Cirru 解析与写入包固定为开发依赖，不进入运行时 API。
- `memof.anchor/identity-path` 改为通过 `&extract-code-into-edn` + `edn:parse` 匹配名义 `EdnValue`，移除 `symbol?` / `list?` 运行时谓词。
- `memof.once/memof1-call-by` 改用 `nil->option` + `match`，保留直接传入 `nil` 跳过缓存的公开契约并清零 `W_RUNTIME_TYPE_PREDICATE`（通过 `--deny-migration-warnings`）。
- `memof.anchor/anchor-state` 标注 `(:open :reflect)` 并同步收紧 `config/calcit-quality.jq`（`W_OPEN_FAMILY` 仅余 5 个异构全局 `defref` 上的 9 个开放类型）。
零、单、双参数入口保留回调的具体返回类型。这些入口与变长入口按原函数和完整参数列表共用单槽位缓存。
变长调用标记为反射边界，native 和 JS 的合同一致。
`memof1-as` 的两个宏参数标为 `Syntax`。结果仍取决于键中缓存的第一个值，后续表达式的类型无法约束缓存命中结果。
读写缓存 Ref 的函数在 `Fn` schema 里声明 `:state`，`main!` / `reload!` 声明 `:io`（0.42.0 效果边界）。CI 使用 weak-types 和覆盖率报告接续逐定义预算。

### 历史：0.0.48 开放类型理由

工具链沿用 Calcit **0.37.0**。memo 回调、缓存读写等 7 个函数签名加上 `(:open :reflect)`，
写明这里有意接受任意参数个数的函数作缓存键；类型、调用和运行时行为不变。
三个缓存 Ref（`*keyed-call-caches`、`*frame-keyed-call-caches`、`*singleton-call-caches`）的 `Map AnyFn …`
不是 `Fn` 签名，`:open` 写不上，仍计入 `W_OPEN_FAMILY`。

### 历史：Calcit 0.37.0

开发与 CI 配对正式 Calcit CLI / `@calcit/procs` **0.37.0**；消费者需同步工具链并重新生成 JS。
候选为 **0.0.47**，发布状态以实际 Git tag 为准。

0.37.0 把旧的 `& T` 变长参数写法改为载入错误，并且对依赖同样生效。本次用官方 `edit format`
把 `memof1-call` 与 `memof1-call-by` 的 schema 改成分组写法 `(& Dynamic)`，类型含义不变；
缓存命中、结果身份、Anchor Option、unsafe 边界与逐定义质量预算均保持。

### 历史：Calcit 0.35.1

开发与 CI 配对正式 Calcit CLI / `@calcit/procs` **0.35.1**；消费者需同步工具链并重新生成 JS。
候选为 **0.0.46**，完成原 CI、评审和消费者复核后才发布 Git tag；发布状态以实际 tag 为准。

相对已发布 0.0.45，本 patch 包含此前已合并 #64 的 `Fn` → `AnyFn` 缓存签名拼写；二者为同一类型，用于真实异构函数族，不改变调用能力或运行时信任。缓存命中、结果身份、Anchor Option 和泛型合同保持；本次候选不再修改 Snapshot。
共享缓存保存任意调用方的键与结果，Anchor 同样承载异构状态；这些真实开放边界不适合机械换成有限 union。
当时零参数工厂的变长入口结果为开放 Dynamic；[0.0.50](https://github.com/calcit-lang/memof/issues/65) 已提供保留具体返回类型的 `memof1-call-nullary`。唯一 unsafe 泛型缓存信任边界及原逐定义质量预算保留，不以不完整 union 宣称类型闭合。

官方 native/JS 共享 runner 与 CLI 同步到正式 0.35.1。原完整 strict、全部定义、逐定义预算、动态方法零门禁、示例、native/JS 入口、keyed-cache 和文档检查保留；本轮精确验收结果以 PR 为准，不沿用旧版本数字。
新解析的 npm 版本须已发布至少60分钟，无单包豁免。不新增测试框架或验证脚本；本模块没有前端部署，不发布 npm。

### Docs

- [memof1-call / memof1-as](docs/memof1.md) — single-slot, keyed, and frame-managed memoization
- [anchor-state](docs/anchor.md) — hook-like scoped state and `identity-path`

Doc Cirru blocks are checked with `yarn check-docs` (`calcit.cirru` entry; `ns` imports shown as `;` comments in snippets).

### Develop

Install [Calcit](https://calcit-lang.org/) to run the demo:

```bash
calcit calcit.cirru
```

### Workflow

https://github.com/calcit-lang/calcit-workflow

### 中文说明

Memof 为 Calcit 应用提供记忆化与作用域状态能力，包括单槽位/按键缓存、
帧生命周期管理，以及基于 identity path 的状态定位。项目依赖固定到已发布
tag，并保持 Calcit runtime 与 JS procs 版本一致。

### 0.0.40：用户影响

本次仅将 CLI/procs 成对升级到正式 `0.30.1`，原 Snapshot、缓存/Anchor 合同和质量基线
不变。严格依赖消费者需同步工具链；发布状态以 GitHub Releases 为准。
CI 增加完整 strict workflow，保留原附着测试、JS 缓存测试、文档检查和逐定义质量门禁，
不增加检查脚本或放宽预算。剩余 Dynamic / unary unsafe 边界仍如实保留。

### 已发布 0.0.39：Anchor 迁移影响

Anchor `.deref` 改为 `Option<Dynamic>`，调用方必须处理 `:none` / `:some`；
明确存入 `nil` 会得到 `Option :some nil`，不再与缺失混淆。`.set!` 仍返回更新后的
共享 Map，不改成 Unit。升级后需要完整刷新或重启，不可跨热重载保留旧 Anchor 实例。
详见 [Anchor 文档](docs/anchor.md)。此合同已随正式 0.0.39 发布，不是本次新增破坏性变更。

0.0.39 的最低 CLI/procs 为正式 `0.30.0`，曾验证配对的 `0.30.1-alpha.4`。
缓存读取改用公开 `get` 的 Option 合同，避免 0.30.1 原语返回变化造成双层 Option，
包括 `memof1-as` 生成的代码；缓存命中、函数/结果 identity、惰性求值、frame 和 reset 语义不变。

缓存保存真实的 `Fn`、`List<Dynamic>` 和结果，不伪装成 `JsObject`；现有
`unsafe-coerce` 仍只有 `memof1-call-unary` 的一处缓存返回信任边界。
Anchor 使用 `StateAnchorShape<K,V>`，实际保存 `path: K` 和 `Ref<Map<K,V>>`，
trait/impl 的读写共享同一 K/V。公共 helper 连接的是原有异构全局存储，因此返回
`StateAnchorShape<Dynamic,Dynamic>`，不通过自由泛型假装其值已被收窄。

本地已通过配对 0.30.0 / 0.30.1-alpha.4 的全部定义检查、完整 strict workflow、
5 个附着测试与 JS 编译；0.30.0 原有 7 个 JS 缓存测试、8 个文档代码块通过。
Hestory 在 alpha.4 下临时接入此候选，完整 strict 和原有 10 个运行测试通过；
该证据不代表未发布依赖已可用于正式安装。经逐项审阅并获得授权，质量基线只迁移
`anchor-state` 的真实异构边界：schemaDynamic/unresolved 各 1→3，
全局各 10→12 / 7→9；unsafe 上限仍为 1，其他预算不变。

CI 保留现有严格检查和测试，不新增 proof 规则、迁移脚本或验证框架。
跟踪：[Anchor 合同](https://github.com/calcit-lang/memof/issues/40)、
[缓存迁移](https://github.com/calcit-lang/memof/issues/48)、
[核心 trait 模型讨论](https://github.com/calcit-lang/calcit/issues/2128)。
本模块没有前端部署，不添加 COS/CDN 配置。

### License

MIT
