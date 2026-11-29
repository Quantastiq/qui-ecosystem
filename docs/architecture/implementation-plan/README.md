# QUI — Master implementation plan
Planning baseline | 29 November 2026 | v0.2 — master repository and submodules revision

## Purpose and reading order
Build a general-purpose Rust GUI ecosystem for Windows, macOS, Linux and browser WASM, with QUANTASTIQ as a reference demanding workload, not a dependency. MVP means a usable first release, not a technical demonstration. Read this file, the owning specification and engineering rules before implementation. API examples and numeric thresholds are proposed contracts until validated. Approved scope may not be silently reduced to fit a schedule.

| Specification | File |
|---|---|
| Core runtime, rendering, platform, text, styling, animation | [01-core.md](01-core.md) |
| Declarative UI and styling languages | [02-language.md](02-language.md) |
| Component library, themes, gallery | [03-components.md](03-components.md) |
| Charting engine and chart gallery | [04-charts.md](04-charts.md) |
| ADRs, dependencies, agent engineering rules | [05-engineering.md](05-engineering.md) |
| Task graph, phases, coding-agent assignments | [06-roadmap.md](06-roadmap.md) |
| Benchmarks, test matrix and release gates | [07-verification.md](07-verification.md) |
| Repository architecture and Phase 0 coding-agent brief | [08-repositories-and-bootstrap.md](08-repositories-and-bootstrap.md) |

## Mandatory architecture and MVP scope
- **Accepted repository architecture:** four independent Git repositories. A master repository (working name `qui-ecosystem`) owns shared architecture, roadmap, integration CI, compatibility and release coordination; `qui`, `qui-components`, and `qui-charts` are its three direct Git submodules, each with its own Cargo workspace, Git history, CI and release lifecycle. The master pins exact compatible child commits; no nested submodules, no root Cargo.toml or permanent fourth Cargo workspace, and no production library code in the master. QUANTASTIQ remains a separate consumer. See 08 for concrete setup and workflow. `qui-components -> qui`; `qui-charts -> qui`; core never imports downstream libraries. Charts' optional gallery/integration adapter may use components, but chart core/default facade must not.
- Native Windows/macOS/Linux and WebAssembly are equal targets from the first commit. wgpu with Metal/DX12/Vulkan/WebGPU is primary. Specialized native backend only with reproducible performance benefit or unavailable required capability. WebGL2 fallback remains a proposed capability-tier option; mobile platform integration deferred, touch/pen not deferred.
- Retained reactive element tree, transient descriptions, stable scoped keys, generational handles, data-oriented hot stores, fine-grained invalidation, demand-driven frames, single UI owner thread and optional workers. Immediate canvas and custom GPU passes, not a second runtime.
- Fluent typed Rust builders and `.qui` declarative language with equivalent public behavior. In-house parser/compiler, runtime and compile-time loading, imports, reusable components, slots, typed reactive and two-way bindings, conditionals/loops, source-located errors, state-preserving hot reload. No arbitrary code execution; macros optional.
- CSS-inspired typed style engine, `.style.qui`, inline/builder styles, selectors/cascade, semantic variables, Flexbox/Grid, responsive viewport/container queries, logical/DPI units, transforms, gradients, shadows. Not full browser CSS.
- Composable headless behavior and comprehensive standard/composite component catalog. Graphite, Indigo, Nord, Forest, High Contrast, each with light/dark/system modes, custom `.theme.qui`, scoped overrides, live switching without state loss.
- In-house animation engine: transitions, tweens, keyframes, springs, enter/exit, layout and gesture animations, continuous/custom animations, reduced motion, theme defaults and deterministic clock. No artificial latency on live price/order state.
- Text shaping/rendering and headless editing, Unicode/bidi/RTL, IME, undo, rich text, syntax-highlighted editor and large-document virtualization. Native multi-window, multi-monitor, persistent docking/detachment, browser in-page equivalents. Shared service/runtime/command/asset infrastructure, accessibility including DOM bridge, internationalization and locale formatting.
- Independent chart data/calculations, general and financial series, live ingestion, precise scales, drawing, indicators, order overlays, synchronized panes, direct GPU pipelines sharing core device, no UI node per datum.
- CLI, formatter, compiler, inspector, native/web galleries with Rust and .qui examples, automated tests, fuzzing, profiling, dependency audits and reproducible benchmarks. Full LSP, visual designer, marketplace, mobile and real broker integration deferred.
- Strict dependency policy: minimize features and align versions. If crate addition introduces substantial graph growth or unresolved duplicate versions, build a focused replacement for whichever conflicting crate is most practical to replace. Avoid reimplementing complex mature infrastructure if smaller replacement suffices. CI blocks unreviewed growth/duplicates; baseline unavoidable duplicates only with documented rationale and removal plan.

## Repository and workspace ownership
```text
qui-ecosystem/                  # master Git repository; no Cargo workspace
  .gitmodules
  .cargo/config.toml             # local ecosystem patches
  docs/ integration/ scripts/   # common contracts and integration harnesses
  qui/                         # Git submodule + Cargo workspace
  qui-components/              # Git submodule + Cargo workspace
  qui-charts/                  # Git submodule + Cargo workspace
```
Gitlinks in the master commit identify the tested source combination. Use versioned publishable manifests and local Cargo patches to substitute the pinned child sources during ecosystem development. Each child can be cloned and tested independently (with explicit upstream source checkout before publishing). The master runs integration across the three repositories; child repos own implementation and local tests. See 08 for dependency resolution, CI, release and agent instructions.

## Workspace and dependency diagram
```
Application
  ├─ qui-components (controls, themes, docking, editors)
  │   └─ qui
  └─ qui-charts (chart widgets, GPU pipelines)
      ├─ qui
      └─ independent chart data/calculation crates
qui → runtime + platform + layout + style + input + text + animation + renderer
    → native adapters or browser adapters → wgpu
```
Shared contracts: component identity/lifecycle/schema, typed properties/bindings, semantic style tokens, frame scheduler/clock, render extension and device capabilities, platform/async services, input/accessibility, assets, versioned chart snapshots. Core owns each general contract; charts owns data schemas. Changes need an ADR and downstream contract tests.

## Reference vertical slice and final application
First demonstrate button, counter, text input (including IME), virtual list, animated panel, theme switch and live GPU chart in both Rust and .qui, on all four targets. Confirm focus/state preservation, WASM size, dependency baseline, basic accessibility and performance before parallel catalog work.
Final reference workspace: synchronized charts, volume profile/footprint/heatmap, watchlist, DOM-style virtual ladder, order-entry form with simulated actions, positions table, docking and detached native window, editor, command palette, theme toggle, saved workspace, responsive panels and browser equivalents. No real trading integration. Tests must show both authoring paths produce equivalent semantics and visuals.

## Planning assumptions
Earlier 20-week and 28–36-week estimates predate the expanded scope. Roadmap uses a proposed 36-week multi-track sequence with a longer hardening window if needed; not a single-engineer commitment. Re-estimate after vertical slice using actual throughput and evidence. Exact OS/browser floors, MSRV, library versions, license, device budgets, release channels and WebGL2 fallback require explicit decisions in phase 0/1. No benchmarks have been executed and no implementation exists in this package.
