# 02 — Declarative language and stylesheets

Parser/compiler and declarative runtime live in the `qui` submodule; component and chart schemas are exported by their respective independent submodules through public APIs. Master integration verifies both authoring paths at the pinned commit combination (08).

## Contract
`.qui` official declarative UI language; `.style.qui` CSS-inspired style sheets; `.theme.qui` theme files; `.workspace.qui` convention for layout documents, not separate language. In-house lexer and recursive descent parser. One AST/IR/schema path for runtime and compile-time. Build-time validation uses exported component and binding/action schemas; optional macro or build script; runtime path validates before mounting. Same runtime and renderer as Rust builders, no mandatory macro. Embed compiled IR for production; version IR and recompile on incompatible version. WASM supports embedded or asynchronous approved resources. No arbitrary Rust/JS, filesystem, network or unbounded scripts.

## Proposed grammar baseline (EBNF-like, to finalize in language ADR)
```
document    = { import | component | element } ;
import      = 'import' ( qualified_name | string ) ;
component   = 'component' ident '{' { property_decl | slot_decl | element } '}' ;
property_decl = 'property' ident ':' type [ '=' expression ] ;
slot_decl   = 'slot' ident [ ':' type ] ;
element     = qualified_name '{' { assignment | element | slot_body | conditional | loop | style_block } '}' ;
assignment  = [ 'bind' ] ident ':' expression ;
slot_body   = 'slot' ident '{' { element | conditional | loop } '}' ;
conditional = 'if' expression '{' { element } '}' [ 'else' '{' { element } '}' ] ;
loop        = 'for' ident 'in' expression '{' { element } '}' ;
expression  = literal | '$' path | '@' path | 'theme' '.' path | list | typed_expression ;
```
Finalize lexical grammar: UTF-8, quoted escaped strings, identifiers/namespaces, numeric literals, unit literals (px, %, em, rem, vw, vh, fr, ms, s), hex colors, comments, newline/semicolon delimiters, source byte spans + line/column, operator precedence via bounded Pratt parser. Distinguish theme refs vs enums vs string; avoid ambiguous hex/comment forms. Expressions only literals, typed property/field access, booleans/comparison/arithmetic with explicit units, `if` and small approved pure functions. No arbitrary eval. Types bool/int/float/string/color/length/duration/enum/list/record/asset/opaque typed binding handles; validate finite numbers/ranges and conversions, no implicit string-number coercion. Scope: local props and loop items shadow external named bindings; explicit namespaces/import aliases; reject cyclic imports/components/styles and duplicate keys. Dynamic lists require key expression; bound evaluated expansion count and recursion depth. Named slots accept schema cardinality/default; unknown props/actions/types error. Read-only `$` vs explicit `bind` for writable; `@action` resolves typed registered command/action, no string execution.

```text
import qui.components
import qui.charts
import "./app.style.qui"
component StatCard {
    property title: string
    property value: string
    Card { Text { text: $title } Heading { text: $value } }
}
Window {
    title: "Dashboard"
    theme: "indigo"
    mode: system
    Column {
        class: "dashboard"
        StatCard { title: "Status" value: $status }
        NumberInput { id: "qty" bind value: $quantity min: 1 }
        Button { id: "save" label: "Save" on_click: @save }
        CandlestickChart { id: "chart" data: $candles crosshair: true }
        for row in $rows { Text { key: $row.id text: $row.label } }
    }
}
```
Whitespace-separated inline assignments above are a proposed syntax; grammar must define termination unambiguously. Rust equivalent uses same component definitions:
```rust
let doc = QuiDocument::load("dashboard.qui")?
    .bind("quantity", quantity)
    .bind("candles", chart_data)
    .action("save", save_action)
    .build()?;
// or compile-time optional qui_include!("dashboard.qui")
```

## Shared component schema
Each component exposes namespaced stable type ID, schema version, typed props/default/range/required, bind mode (static/read/write), supported slots/cardinality, event/action signatures, style/semantic capabilities and constructor. Rust typed builder is not stringly typed; registry adapter translates validated IR props to same builder or component description. Manual registration mandatory, derives optional. Generate catalog docs, property editors, compiler schema manifest and later IDE metadata from schema. Downstream libraries register via public API, parser never imports components/charts. Unknown types/props error before mount; no silent fallback. Test parity of builder and document defaults, slots, semantics, updates and diagnostics. Version saved documents and migration policies; optional future schema fields must have defaults.

## Style grammar and resolution
```
.dashboard { display: grid; grid-template-columns: repeat(4, 1fr); gap: 12px; }
.card { background: theme.surface; border: 1px solid theme.border; border-radius: 8px; }
.toolbar > Button:hover { opacity: 0.9; }
#submit:focus-visible { border-color: theme.primary; }
@media (max-width: 1200px) { .dashboard { grid-template-columns: repeat(2, 1fr); } }
@container (max-width: 350px) { .order-panel { flex-direction: column; } }
```
Support type/class/id, child/descendant, attribute, hover/pressed/active/focus/focus-visible/disabled/checked/selected/first/last child; no :has or !important MVP. Property table specifies type/default/inheritance/invalidation/interpolation, shorthands expand before cascade. Core precedence per 01, specificity then order. Inline `style { ... }`, typed custom variables `--padding`, `var(--padding)` with fallback and cycle detection; theme references, reactive expressions, calc/clamp dimensions. CSS-style comments, invalid rule diagnostics. Responsive queries on logical viewport/container dimensions, containment to avoid oscillation. Test conformance with reference fixtures, not full CSS conformance.

Animation declarations:
```text
Button {
    label: "Submit"
    transition { properties: [background, scale, opacity] duration: 150ms easing: ease-out }
    hover { scale: 1.05 }
    pressed { scale: 0.95 }
}
Dialog {
    visible: $settings_open
    enter { duration: 250ms from { opacity: 0 } to { opacity: 1 } }
    exit { duration: 150ms opacity: 0 }
}
```
Add named reusable keyframes, spring and layout/gesture declarations; validate typed interpolatable properties, timing and defaults. Integrate reduced motion and lifecycle. Stylesheet keyframes and transitions lower to same animation IR as builders.

Theme document: name, extends, shared typography/spacing/radius/density/motion, light/dark maps, optional per-mode overrides, typed semantic roles. Detect inheritance cycles and missing roles; contrast tests. Runtime switching retains identity. Example:
```text
Theme {
    name: "Quantastiq"
    extends: "indigo"
    typography { family: "Plus Jakarta Sans" size: 13px }
    light { primary: #4f46e5 background: #f5f5ff }
    dark { primary: #6366f1 background: #080810 }
}
```

## Compiler, diagnostics, reload and security
Lexer → AST with spans → import resolution → schema and type checking → validated IR → instantiate descriptions → reconcile. Source map preserved for inspector. Stable diagnostic codes, file/line/column, expected/actual, source excerpt, suggestions; parser recovery reports multiple independent errors. Reject unsafe URI/path, origin escapes, cycles and excessive depth/size/expansion; no config-granted capabilities. Only explicitly registered actions may execute; host authorization/validation always controls sensitive action, not config UI. Runtime reload uses debounce/watcher/native or dev-server browser transport, validate full dependency closure, transactionally mount if valid, retain last valid content and show errors otherwise. Preserve keyed state/selection/focus/scroll/chart view. Build compiler and formatter deterministic, idempotent, comments preserved; fuzz malformed files, stress large docs, test compile-time vs runtime parity. CLI `qui check`, `qui fmt`, `qui dev --web`, `qui build --web --release`; full LSP deferred, schema designed for future autocomplete.
