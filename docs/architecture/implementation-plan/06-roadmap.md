# 06 — Implementation roadmap and coding-agent backlog

## Execution plan
Dates are illustrative elapsed weeks for parallel engineering tracks, not estimates of individual task duration or a delivery commitment. Recommend 4–6 active implementation tracks (core/runtime, GPU/platform, language/style, components/text, charts, QA/tooling) with a human architecture/integration owner. Re-estimate after first vertical slice. Full MVP may exceed 36 weeks; no scope reduction without explicit approval. Dependencies, not dates, determine readiness.

| Phase | Illustrative weeks | Exit evidence |
|---|---|---|
| P0 contracts and bootstrap | 1–2 | Four Git repositories, three direct pinned submodules/workspaces, master + child CI, verified local/standalone dependency resolution, ADRs, graph baseline, target/browser floors, reference hardware, schema/renderer contracts (08) |
| P1 vertical slice | 2–9 | Native + web button/input/list/animation/theme/chart; Rust/.qui parity, initial accessibility/IME, device and dependency baseline |
| P2 production core | 7–18 | Retained runtime, layout/style, animation, resources, text, window/input, semantic bridges and stable public API |
| P3 language, components, charts | 10–26 | Complete mandatory catalog and chart types, themes, grammar, galleries, docking, editor and extensions |
| P4 integration and tooling | 22–32 | Reference workspace, CLI/build/inspector, parity, persistent layouts and packaging |
| P5 stabilization | 30–36+ | All benchmark/quality gates, accessibility and browser matrix, docs/release |

Gate P1 before broad catalog parallelization; prototypes in other tracks may start earlier against approved contracts. Agent task size below is logical work package; split into PRs, no giant unreviewed commits.

| Task | Agent/owner | Depends | Deliverable and acceptance |
|---|---|---|---|
| F01 | Integration | — | Execute 08 Phase 0 brief: initialize or inspect four repositories and three submodules, valid scaffold crates, lockfiles and public dependency edges; local/standalone resolver checks, clean clone smoke, native/WASM compile matrix, master/child CI and graph audit; record blockers for remote setup |
| F02 | Architect | F01 | ADRs, target floor/MSRV/license decisions, component/renderer/platform contracts; compile contract fixture |
| F03 | QA | F01 | Reference machines/browser list, fixtures, graph/size baselines and reporting |
| R01 | Runtime | F02 | Generational arena/hierarchy/scope; stale handles, churn and duplicate key tests |
| R02 | Runtime | R01 | Signals/computed/effects/transactions; cycle, cancellation, reentrant tests |
| R03 | Runtime | R01,R02 | Node reconciliation/lifecycle, typed entities, slots/keys; state preservation tests |
| R04 | Runtime | R03 | Dirty tracking/frame transaction/commands; bounded queues and no idle frames |
| P01 | Platform | F02 | winit native event loops + browser host; canvas resize/DPI and four-target smoke |
| G01 | GPU | P01,F02 | wgpu surface/device/quad pipeline, capability report, loss/resize tests |
| G02 | GPU | G01 | Scene, batching, clip/transforms, resource IDs/atlas/upload; ordering tests |
| G03 | GPU | G02 | Canvas and custom pass contract, demo with two passes/shared device |
| S01 | Style | F02,R01 | Typed property metadata, semantic tokens, cascade, style invalidation fixtures |
| L01 | Style/layout | S01,R03 | Taffy adapter flex/grid/intrinsic sizing; conformance and caching |
| T01 | Text | G02,S01 | Font discovery/fallback/shaping/atlas, Unicode/glyph fixtures, native/web |
| I01 | Input | P01,R03,L01 | Pointer/key/IME normalized input, capture/bubble, hit test, focus and shortcuts |
| A01 | Animation | R04,S01,G02 | Clock/transitions/keyframes/spring/enter/exit/layout/gesture; deterministic tests |
| D01 | Language | F02 | Lexer/parser/AST/spans, errors/fuzz, import resolution |
| D02 | Language | D01,R03,S01 | Registry schemas, typed checker/IR, binding/actions/slots, runtime mount |
| D03 | Language | D02,A01 | Inline styles/style sheets, theme and animation grammar, compile-time loader |
| C01 | Components | R03,I01,S01 | Headless button/list/input minimal and two sample themes; accessible schema |
| H01 | Charts | F02 | Independent columnar chart-core, precise scales, range/LOD/stream fixtures |
| H02 | Charts/GPU | H01,G03 | Candlestick custom pass, incremental buffer, resize and recovery |
| V01 | Integration | R04,L01,T01,I01,A01,D02,C01,H02 | Vertical slice in both authoring forms, native/browser runtime evidence; go/no-go |
| S02 | Style | V01,D03 | Indexed selectors, full units, responsive/container queries, cache and RTL |
| T02 | Text | T01,I01,V01 | Headless editing, IME bridges, undo, rich spans, long document perf |
| P02 | Platform | V01 | Multi-window/multi-monitor, persistent geometry, async services/permissions, browser equivalents |
| P03 | Platform/assets | V01 | Asset providers/bundler, resource cache, origin limits, hot reload |
| X01 | Accessibility/i18n | V01,I01,T02 | Native bridge + semantic DOM, keyboard/assistive parity, locale/plural/RTL |
| D04 | Language | D03,P03,V01 | Full hot reload, bounded validation, formatter, docs/schema manifest |
| G04 | GPU | V01,G03 | Complex clipping/path/gradient/shadow/offscreen pooling, device recovery and perf |
| C02 | Components | V01,S02 | All five themes, variants/modes, scoped customization, motion/contrast tests |
| C03 | Components | C01,T02,C02 | Forms and editor catalog, validation/IME/undo, schema and gallery |
| C04 | Components | C02,I01,X01 | Navigation, menus, overlays, feedback and focus contracts |
| C05 | Components | C02,L01,X01 | VirtualList/DataGrid/Table/TreeView, containers, advanced controls and command palette |
| C06 | Components | C04,C05,P02 | Docking/detach, save/restore/migration, browser fallback, focus/keyboard |
| C07 | Gallery | C02,C03,C04,C05,C06,D04 | Native and web gallery, every component both examples, theme/animation editors |
| H03 | Charts | H02,V01 | Line/area/bar/scatter/pie + OHLC series, axes/panes/legend/tooltip |
| H04 | Charts | H03,H01 | Volume profile, footprint, heatmap, corrections/data provenance |
| H05 | Charts | H03 | Indicator trait, baseline indicators and correction/warmup fixtures |
| H06 | Charts | H03,I01,A01 | Crosshair/zoom/pan/sync/scales and drawings, undo/serialize/hit tests |
| H07 | Charts | H06,D04 | Order overlays with simulated ack/reject, schemas, theme/animation integration |
| H08 | Charts gallery | H03,H04,H05,H06,H07,X01 | Native/web chart gallery, accessible summaries, benchmarks, custom series |
| U01 | Tooling | D04,P03 | CLI new/dev/build/check/fmt native/web, packaging and deploy docs |
| U02 | Tooling | V01,S02,A01,G04 | Inspector: style source, tree, layout, signals, timelines, GPU/CPU telemetry |
| Z01 | Integration | C07,H08,U01,U02 | Reference trading workspace, both forms, cross-workspace graph and runtime tests |
| Z02 | QA | Z01,F03 | Full platform/accessibility/visual/fuzz/soak/performance results per 07 |
| Z03 | Release | Z02 | Docs, semver/migrations, audited graph, known issues, release gate approval |

## Parallelization and integration boundaries
Master `qui-ecosystem` coordinates work packages and owns shared contracts. Agents commit implementation only in the owning submodule and coordinate child PRs through the architecture owner. Before advancing master pointers, verify all referenced child commits are accessible to CI; run integration against the exact candidate combination. Child commits are not atomic across repositories; master gitlinks provide a tested combination. For incompatible changes, use compatible transitional APIs or explicitly coordinated candidate refs; never claim child/main and master are always in sync. See 08.

F02 locks shared contract drafts; runtime R01/R02, platform P01, language D01, chart model H01 and QA F03 run in parallel. GPU and layout depend on platform/style but not components. Components and charts consume core public contract fixtures; avoid private access. P1 integration verifies real GPU/UI/IME/WASM before full catalog; C03/C04/C05 can then parallelize with shared headless/theme APIs. H03/H04/H05/H06 can parallelize after model/renderer stability; dependency graph above reflects integration completion, subtasks may prototype independently. One owner reviews changes to schema, renderer, platform and versioned data contracts; cross-workspace CI every integration merge. No silent breaking changes.

## Agent assignment template
Include target Git repository, current pinned baseline, branch/worktree, upstream API revision and related child PRs, plus master pin-update PR when integration spans repos.

Task ID/title; owning workspace/crates; goal; prerequisites/ADR links; public contracts to preserve; explicit in/out scope; deliverable files; unit/integration/platform/benchmark tests; dependency diff; acceptance checklist; risks/limitations. Agent returns PR summary, exact commands/results, failed/skipped tests, evidence paths and handoff notes. A task isn't done with TODOs or demo-only workaround. Architecture owner reviews API changes; QA independently verifies acceptance. Re-estimate after V01 using evidence and task throughput.
