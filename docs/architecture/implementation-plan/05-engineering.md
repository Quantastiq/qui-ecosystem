# 05 — Engineering standards, dependency policy and ADRs

## Decision record baseline
Approved direction (A); implementation proposal (P); conditional/unresolved (C). Store cross-library and ecosystem ADRs in master `docs/adr/NNNN-title.md`; subsystem ADRs live in the owning child repository with links to master decisions and downstream tests. Preserve existing ADR IDs; do not renumber accepted records. Status, context, alternatives, decision, consequences, measured evidence, owner/date, reconsideration trigger. Do not fabricate benchmarks.
| ID | Decision | Status / rationale |
|---|---|---|
| 001 | Three independent Cargo workspaces; no reverse dependencies | A; isolation and modular consumers |
| 002 | Native + WASM equal MVP targets | A; product priority |
| 003 | wgpu primary; native backends only justified | A; portability and maintenance |
| 004 | Retained reactive tree + immediate canvas | A; incremental work and GPU extension |
| 005 | Generational arena and selective data-oriented storage | A; stale-handle protection and locality |
| 006 | Single UI owner thread, bounded message passing | A; browser portability |
| 007 | In-house .qui, shared schema, optional macros | A; equal authoring paths, dependency control |
| 008 | CSS-inspired typed style with deterministic cascade | A; familiarity without browser engine |
| 009 | Taffy behind layout adapter, cosmic-text candidate | P; validate dependency/performance and text tests |
| 010 | Core animation + semantic theme motion | A; consistent composable behavior |
| 011 | Headless primitives, five themes and galleries | A; reusable building blocks |
| 012 | Shared GPU device and public extension contract | A; independent chart pipelines |
| 013 | Independent chart model and precise/LOD storage | A; performance and reuse |
| 014 | Canvas plus semantic DOM/IME bridge | A; browser accessibility |
| 015 | Dependency minimization and replacement rule | A; maintainable graph |
| 016 | WebGL2 fallback and exact browser/OS floors | C; capability spike and approval |
| 017 | MSRV, license, release channel and exact crate versions | C; phase 0 decisions |
| 018 | GPU extension raw wgpu versioning, shader capability tiers | P; prototype and conformance |
| 019 | Proposed crate splits, schedules and numerical budgets | P; validate in vertical slice |
| 020 | Master Git repository with exactly three direct Git submodules | A; independent histories/releases and pinned verified ecosystem; supersedes monorepo recommendation |
| 021 | Versioned manifests, ecosystem local Cargo patches, two-level CI | P; verify prepublication/locked/source resolution and independent checkout in P0 |

## Dependency process (mandatory)
Before adding dependency, include need, alternative in-house cost, target support, license, maintenance/security and enabled features. Capture baseline/after resolved graphs per workspace AND integration consumer (all three together), per target and supported feature set. `cargo metadata --locked --format-version 1`, `cargo tree --duplicates --target <target>`, `cargo tree -e features --target <target>`, inverse `cargo tree -i crate@version`; separate build/dev/target dependencies. Measure cold/warm `cargo build --timings`, release binary/WASM transfer size, count direct/transitive/duplicate package versions and features. Track lockfiles for workspace builds; library consumers resolve their own graph, so integrated tests are essential. Central workspace dependency versions and feature minimization; compare lockfiles and resolved package sources across submodules. Follow 08 for separate standalone and ecosystem lockfile/provenance handling; do not assume three separate lockfiles enforce one common graph. Avoid uncontrolled default features. Reuse same wgpu and compatible helper versions across all workspaces.

Resolution: remove unnecessary feature/dependency; align compatible versions or update the smaller crate; if unresolved duplicates or substantial graph growth remain, implement focused internal replacement for one conflicting crate, choosing smaller/safer lifecycle cost. Test behavior and compare before/after graph. Prefer replacing small helper over reimplementing Unicode or GPU abstraction. No arbitrary hard count ceiling yet: establish measured baseline and require review for any growth. CI rejects newly introduced unreviewed duplicates/growth. Existing unavoidable duplicates need named ADR, reason, owner and elimination plan; no blanket exemptions. Do not force incompatible semver versions or disable security updates. Use cargo-deny for licenses/advisories/bans, cargo-machete (review false positives) for unused deps. Pin tools in CI, not application runtime.

| Reuse candidate | Policy |
|---|---|
| wgpu | Required primary abstraction; aligned version |
| winit | Preferred native/browser window/event integration, audit |
| Taffy | Flexbox/grid adapter, audit |
| cosmic-text / glyphon | Shape/cache candidates; validate wgpu alignment, bidi, IME |
| AccessKit | Native bridge candidate; own browser bridge |
| wasm-bindgen/web-sys/js-sys/wasm-bindgen-futures | Browser interop, minimal features |
| lyon, arboard, glam/bytemuck | Evaluate paths/clipboard/math/buffer layout; build focused replacements if graph cost excessive |
| Tokio | Optional native app service adapter only; no shared requirement |
| tracing, Criterion | Evaluate instrumentation/dev-only benchmarks |
| Unicode/locale/image/SVG helpers | Prefer mature correctness, narrow features, audit and license |
| In-house | arena, runtime, reconciliation, reactive engine, CSS/.qui parsers, schema, events, animation, asset orchestration, widgets, chart engine, GPU pipelines, inspector |

## Coding-agent contract
1. Read master, owning spec, ADRs, task dependencies and existing APIs before editing. Work only assigned subsystem; no independent competing implementations of shared contracts.
2. Provide short design/contract proposal and fixtures first; owner approves shared API changes. Build against public interfaces; no downstream reaching private core.
3. Implement actual functionality, not stubs/TODOs presented as done. Temporary test doubles explicitly labeled. No feature flags hiding required unimplemented behavior. No unsafe unless narrow invariant documented and audited; test with Miri where feasible. No blocking UI; no unbounded queues/caches/loops.
4. Add unit/integration/regression tests, both authoring examples where applicable, docs, accessibility, benchmark evidence if hot path, dependency diff. Run formatting/clippy/test and target checks. Record any skipped/failed checks honestly.
5. Provide PR with task ID, changed files, contracts/ADRs, exact commands, outputs, dependency graph diff, performance baseline comparison, known limitations and next dependencies. Reviewer checks scope, correctness and tests; integration owner merges shared changes first. Separate performance and architectural changes where feasible.

## CI and release
Child repositories own independent CI and releases. Master integration CI checks out the exact gitlinks (including candidate pins), verifies their provenance and validates the combined consumer; never advance child revisions implicitly. See 08 for PR sequencing, credentials and release gates. Per workspace: fmt, clippy, test, doc examples, native matrix (Windows/macOS/Linux), wasm32-unknown-unknown build and browser smoke tests, dependency policy, license/security, visual snapshots with stable fonts/DPI and tolerances, parser fuzz smoke, release size baseline. Nightly: longer browser/device tests, IME/accessibility manual evidence as needed, performance/soak/fuzz. Cross-workspace integration consumer resolves all three; check feature combinations incl core-only/no-default-features where supported, WASM host vs target proc macro separation, graph duplicates and common GPU version. CI cross-compilation alone not evidence of runtime support. Hardware runners for GPU benchmarks; software renderer only functional smoke. Version public APIs and .qui schema/IR; track migration guides, changelogs, compatible release matrix and license decisions. No publish until all 07 gates pass. Developer CLI: new/dev/dev --web/build/build --web/check/fmt/inspect/benchmark; use minimal argument parser if dependency cost excessive, invoke Cargo rather than reinvent build system. Package native app/assets and web WASM/JS/canvas bootstrap, hashed assets and proper MIME/HTTPS; documentation for deploy. Full LSP later.
