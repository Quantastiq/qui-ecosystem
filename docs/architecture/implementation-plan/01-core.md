# 01 — Core workspace specification (`qui`)

The `qui` repository is an independent Cargo workspace and a direct Git submodule of the master ecosystem repository. It owns core code, local CI and releases, and never depends on the master or downstream libraries. See 08 for checkout, local patches and cross-repository integration.

## Proposed crate structure and dependency contract
```
qui/
  Cargo.toml Cargo.lock AGENTS.md README.md CHANGELOG.md
  .github/workflows/
  crates/{qui,qui-core,qui-reactive,qui-platform,qui-input,qui-style,
          qui-layout,qui-text,qui-animation,qui-renderer,qui-canvas,
          qui-assets,qui-accessibility,qui-i18n,qui-declarative,qui-parser,
          qui-compiler,qui-macros,qui-devtools}/
  tools/{qui-cli,qui-fmt,qui-lsp}/ # full LSP deferred
  examples/ tests/ benchmarks/ fixtures/ shaders/ docs/ adr/
```
| Crate | Responsibilities / allowed dependencies |
|---|---|
| qui | Public facade, prelude and integration of subsystems |
| qui-core | App/window lifecycle, retained tree, identity, registry, frame transaction; orchestrates subsystems |
| qui-reactive | Signals, dependency graph, scopes, effects, async resources; no renderer |
| qui-platform | Window/event/surface/service adapters, native vs browser async; no widgets |
| qui-input | Normalized events, hit testing, focus, semantic commands, gestures |
| qui-style | Typed style, tokens, selector index, cascade, queries; no layout engine coupling |
| qui-layout | Geometry, layout style, intrinsic measurement callback, Taffy adapter |
| qui-text | Font loading, shaping, glyph runs, headless editor; no component library |
| qui-animation | Clocks, interpolation, timelines, springs; no direct timers |
| qui-renderer | Scene, resources, wgpu pipelines, surface presentation; no widgets |
| qui-canvas | Drawing API and render extension contract |
| qui-assets | Asset IDs, providers, bundles, cache, decode lifecycle |
| qui-accessibility | Semantic tree and native/browser bridges |
| qui-i18n | Translation resources, locale formatting, pluralization, direction and RTL integration |
| qui-parser | Lexer, AST and spans; no runtime or GPU dependency |
| qui-compiler | Typed validation and IR lowering against schema |
| qui-declarative | Document mounting, registry and reactive bindings |
| qui-macros | Optional host compile helpers, never required |
| qui-devtools | Inspection and telemetry snapshots; no downstream UI dependencies |

Use leaf contracts for IDs, geometry, schema metadata and scene/event types. If necessary extract internal `qui-types` or merge tightly coupled modules after ADR to avoid cycles. Phase 0 may create minimal buildable scaffolds, explicitly marked unimplemented; avoid unnecessary permanent crate splits. No dependency from core to components/charts. Keep platform-specific crates behind target features; choose exact versions after auditing on all four targets.

## Runtime and element model
`App` owns registry, services, resources, global state, windows and executor. `Window` owns root, focus/capture, DPI, surface and overlays. Native `run`, browser async mount. UI thread is single owner (no compulsory Send/Sync on components); worker handles can transfer. Do not block event loop. Platform executor abstraction; native threads and optional Tokio adapter, browser futures and optional Web Workers. Bounded mailboxes, replaceable snapshots coalesce; ordered critical events deliver or signal overflow/resync, never silently discard. Service injection with typed retrieval, explicit dependency startup/shutdown ordering, cancellation, test doubles. Semantic commands have typed payloads, can-execute, scope and shortcut precedence; same command from menu, keyboard and accessibility.

Element is short-lived description: kind, key, typed props/bindings, handlers, children/slots. Node is retained mounted instance. Entity<T> owns persistent typed state; scoped weak handles; contexts enforce read/build, update/event, measure/layout and paint phases. Example (illustrative):
```rust
trait Component { type Props; fn build(&self, cx: &mut BuildContext<'_>) -> Element; }
struct NodeId { index: u32, generation: u32 }
```
Builders accept IntoElement, child/children/when/slot/key/class, typed callbacks and reactive values. Core primitives: Element/Container, Row, Column, Grid, Stack, Text, Image, Canvas. Data-oriented arenas for hierarchy, layout, style handles, dirty bits; cold typed state and callbacks stored separately. Checked generational handles; retire slots on generation exhaustion. Test churn, stale handles and reentrancy. Prefer dense storage for hot traversal; profile SoA vs AoS rather than forcing all state into arrays.

Keyed siblings match by parent scope + key + compatible type/schema; unkeyed by structural position and type. Duplicate sibling keys error; dynamic loops require keys. Type changes remount. Cross-parent moves reset unless explicit docking transfer contract. Keep logical vs visual ancestry for portals. Lifecycle create/mount/build/update/layout/paint/unmount; most components only implement build. Scoped subscriptions/tasks/resources cancel on unmount. Exit nodes are temporarily retained but noninteractive; bounded cleanup. Hot reload validates then atomically reconciles; bad input retains previous interface. Preserve compatible state, focus, selection, scroll, chart view.

## Reactivity, scheduling and invalidation
Signal<T>, ReadSignal<T>, Computed<T>, Effect, Resource<T>, Binding<T>, Entity<T>, subtree context. Dependency tracking in build/compute/effect, unsubscribe stale edges, cache computed values, equality policy, topological recompute and batch transactions. Detect cycles; bound effect reentry; async resource generation prevents stale completions. Two-way bindings distinguish writeability, validate, prevent feedback echo, expose rejection; large data via versioned shared buffers, not repeated copies.

Frame: drain bounded messages → dispatch against committed geometry → apply transaction/derive → reconcile dirty boundaries → sample animations and resolve styles → layout/intrinsic measurement → hit-test/semantics → scene prepare → encode/submit/present → deferred effects and lifecycle. Work arriving mid-frame scheduled safely. Monotonic clock, VSync/native redraw or requestAnimationFrame; idle and hidden windows don't continuously redraw; resume correctly. Dirty structure/style/text/layout/paint/transform/hit-test/accessibility separately. Changes propagate only across dependency and constraint boundaries. Cache scene segments and dirty GPU ranges; full compositing may still be necessary (not a promise of partial swapchain redraw). Record node visits, layout calls, draw count, upload bytes and frame timing.

## Platform and input contracts
Pointer mouse/touch/pen, wheel, keyboard logical/physical, IME/text, focus, capture/target/bubble, stop propagation vs prevent default, pointer capture/cancel, drag/drop, shortcuts, semantic activation. Hit testing honors clips, stacking, transforms and pointer-events. Portals use logical event ancestry. Tab traversal, focus-visible, modal traps, roving focus and restore. Do not infer text from keycodes. Test lost capture/unmount/window blur.

Native: multiple windows/monitors, custom/native title bars, borderless/fullscreen, per-window scale, restore geometry, native drag regions, resize, close veto. Share device/resources when adapter compatible; don't assume all displays use same GPU. Browser: canvas host, resize/DPR observation, in-page windows/docking, fullscreen via gesture, visibility, optional tab/pop-up capability; no native window parity promise. Storage adapter with quota errors; versioned layout; clamp restored windows to screens. Same runtime state across windows in app, not magically across browser tabs. Platform APIs for clipboard, file picker, storage, URL open, locale, appearance/reduced motion and async I/O; explicit capabilities/permissions and typed failure.

## Style and layout
Definition → compiled selectors → resolved cascade → computed typed style → animated presentation → layout/paint/transform inputs. Immutable interned styles; cache by scope, rule version, theme, state and environment. Selector indexes (type/id/class), invalidate affected subtree on ancestry/class changes. Separate layout/text/paint/transform/interaction data. Cascade low→high: inherited/theme fallback, defaults, variant, application rules, interaction states, inline override. Within layers specificity (id, class/pseudo/attribute, type) then source order; explicit inline state overrides ordinary inline for state. Disabled suppresses pressed/hover behavior; preserve accessible focus indicator. Animated values override presentation only. Text/foreground/direction/custom vars inherit, geometry doesn't. No !important/:has MVP. See 02.

Flexbox, Grid, absolute/relative, dimensions/min/max/intrinsic/aspect, overflow, scrolling, transforms, z-index/stacking. Logical px, %, em/rem, vw/vh, fr, auto, min/max-content, calc/clamp typed lengths. Viewport and container queries, containment or bounded convergence to prevent cycles. RTL/logical alignment. Taffy initially behind adapter if graph audit passes; intrinsic text/custom measure callbacks cached by constraint/style/font generation. DPI conversion and shared-edge snapping; fractional scaling. Virtualize large collections. Test layout fixtures, resize, responsive dock panels and fractional DPI.

## Text and editing
Evaluate cosmic-text for shaping/bidi and glyphon or direct atlas; reuse only if wgpu version and dependency policy compatible. Font discovery native, web packaged fonts, fallback, emoji/complex script/ligatures, grapheme segmentation, bidi, line breaks, measurement caches, bounded glyph atlases. Licensed font assets only. Headless editing separate from visual component: UTF-8 storage, grapheme-safe navigation, byte/UTF-16 mappings for IME, hit-test, selection, caret, clipboard, composition, multiline, undo/redo, rich spans, syntax highlight ranges, large-document virtualization. Evaluate rope/piece table with benchmarks; reuse mature Unicode algorithms rather than incorrect custom shaping. Browser input/textarea bridge for real IME/selection/focus and accessible semantics; dedup composition commits. Password text redacted from inspector/semantic value. Tests: combining marks, emoji ZWJ, mixed RTL/LTR, CJK IME, ligatures and long lines. Editor UI downstream.

## Animation
Build own shared scheduler with deterministic clock, tween/easing (linear/cubic Bézier/steps), keyframes, springs, enter/exit, gesture/layout animation, pause/resume/seek/cancel/repeat/delay/fill, reactive retarget from current presentation/velocity. Stable integration/analytic solution with bounded step and settling threshold. Document color space and transform order. Geometry affects incremental layout; opacity/translate/rotate/scale avoid layout and reuse GPU instances when feasible. FLIP-style transforms for layout changes where suitable. Hit testing tracks visual positions. Respect OS/browser reduced motion plus app/subtree override. No per-animation timers; active visible animation requests frames; no inactive redraw. Test 60/120/144/240Hz fake clock, interruption, cancellation, background/resume. Themes specify semantic motion defaults.

## GPU renderer and extension API
Scene ordered primitives: quads, rounded rectangles, gradients, borders, shadows, glyphs, images, paths, clip stacks, custom passes. Instance batching only where order preserved; premultiplied alpha and explicit sRGB/linear conversion. Scissor rectangular clips, masks/stencil/offscreen for complex clips as supported. Central GPU resource manager, generational IDs, device generation, bounded atlases, buffer growth/ring buffers, dirty range uploads, offscreen pooling, deferred release after submission. Evaluate lyon for paths. Handle zero resize, surface/device loss, adapter failure/OOM with typed errors and bounded retry; reconstruct from CPU source. Cache geometry. No GPU per chart.
```rust
// Illustrative contract
trait RenderExtension {
    fn prepare(&mut self, cx: &mut PrepareContext<'_>) -> Result<(), RenderError>;
    fn encode(&self, cx: &mut ScopedPass<'_>) -> Result<(), RenderError>;
    fn device_changed(&mut self, generation: DeviceGeneration);
}
```
Prepare exposes managed buffers/textures/pipelines, uploads, capabilities, frame/device IDs. Scoped pass gives viewport, clip, projection, format, samples, z ordering and lifetime. Extension never presents or holds pass past callback, does not create separate surface/device, cannot bypass clipping. Declare compute/offscreen dependencies explicitly. Opaque general API; versioned optional advanced wgpu access, same version as core. Raw wgpu extensions may need adaptation for future native backend. Unsupported capability yields documented fallback or typed diagnostic, not blank chart. Test overlay ordering, two charts, multi-window and recovery.

## Assets, accessibility, internationalization, devtools
Asset URI asset://, embedded bundle/native approved dir/web approved URL; async providers, normalized paths, cache/dedup, version/hash manifest, size/decode budgets, cancellation, eviction. Raster/SVG/fonts/shaders/configs; block path traversal and unrestricted external references; browser CORS/CSP; file watcher/dev server last-valid reload. No privileges through .qui. Decode off UI where possible, cooperative chunks otherwise.
Semantic tree separate from scene: role/name/value/state/actions, relationships/focus/bounds/live regions. AccessKit candidate for native; canvas semantic DOM bridge with text-input integration, no duplicate focus/actions. Keyboard, screen reader, contrast, reduced motion and accessible chart summaries/data navigation. Locale provider, translation args/plurals, locale date/number, RTL, runtime language switch and fallback; evaluate mature locale crates. Verify actual screen readers, not only snapshots.
Inspector: node/key tree, computed styles/source, box model, dependencies, dirty flags, animation, scene batches, CPU/GPU stats; dev-only mutation and sensitive text redaction. CLI in roadmap. Core acceptance: four-target vertical slice, builder/.qui parity, audited graph, no downstream dependency, IME and accessibility, demand-driven idle, recovery and benchmarks.
