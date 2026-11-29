# 07 — Verification, benchmarks and definition of MVP done

## Methodology
No measurements yet. Proposed targets below need validation on fixed reference tiers chosen in F03. Record CPU/GPU/RAM/driver/OS, display Hz/DPI, power mode, backend, browser/version, adapter features, master commit and all three gitlink SHAs, resolved dependency sources and lockfile, compiler/profile, dataset seed and harness version. Representative desktop GPU and integrated GPU (each OS), browser WebGPU on supported Chrome/Edge/Firefox/Safari versions as verified by capability spike. Do not promise support for all versions before tests. Native 1440p reference, browser fixed viewport/DPR; warmup then repeated trials, p50/p95/p99 and max, report failures/dropped frames; separate CPU prepare, GPU elapsed (timestamp queries where supported), presentation and input latency. GPU timestamp unavailable → explicitly state measurement limitation. Input-to-present use presentation feedback or external instrumented measurement; proxy input-to-submit labeled as proxy, not latency result. Baseline GPUI, egui, Iced where equivalent workload possible; no apples-to-oranges claims, publish harness/version/limitations. Test against same synthetic data, styles, fonts and rendering scale.

## Proposed quantitative budgets
| Scenario | Initial target / metric |
|---|---|
| Native refresh | 144 Hz reference target (6.94 ms total frame); 120Hz 8.33ms, 60Hz 16.67ms; 240Hz supported scheduling, not universal throughput |
| Browser | 60 FPS reference; 120Hz where supported; report capability tier |
| Retained UI | 10k nodes, 1% changed; p95 CPU update/layout/prepare under 3ms on reference desktop |
| Charts | 1M resident candles, ≥2k visible; pan/zoom benchmark, incremental upload not full reallocation |
| Streaming | 100k synthetic ingress events/s native stress target; bounded queue, no silent critical drops; separate browser budget after baseline |
| Integrated | 4 charts + DOM/watchlist at 1440p, 120Hz target desktop |
| Input | p95 input-to-present <25ms reference; actual measurement methodology above |
| Virtualization | 100k logical rows; mounted count bounded by viewport/overscan, stable scrolling |
| Animation | 1k transform animations stress case; no full tree/layout rebuild on transform-only updates; measure p95 |
| Idle | No continuous frame submissions after stabilization; measure CPU/GPU activity |
| Text | Large document scroll/edit, complex scripts, IME; measure shaping count, latency, allocations |
| Startup/WASM | Raw + compressed WASM, JS/assets, startup cold/warm to first interactive frame; baseline then enforce explicit budget |
| Memory | CPU/GPU resident and peak, chart buffer growth, 8h soak; no unbounded post-warmup growth, establish numeric cap by tier |
| Dependencies | Direct/transitive counts and duplicate package versions per target/features + combined consumer; no unreviewed growth |

Performance regression policy proposal: fail reproducible p95 slowdown >10% against same-machine baseline on critical workload, investigate variance first; startup/size/memory limits set after slice and approved. Absolute targets are engineering goals, require evidence and approval for any exception. Distinguish benchmark from requirement of correctness: no data loss or invalid state permitted even when slower. No speculative specialized backend: only after controlled equivalent benchmark or missing capability, ADR compares benefit, complexity and parity.

## Test matrix
| Area | Required checks |
|---|---|
| Runtime | Arena stale IDs, key reorder/type change, scope destruction, subscriptions/cycles/reentry, bounded queues, errors and hot reload state |
| Layout/style | Flex/grid fixtures, absolute/intrinsic/overflow, specificity/cascade/state, inheritance, typed vars, viewport/container queries and cycle prevention, RTL/DPI |
| Renderer | Ordering, alpha, clips, gradients, path/glyph, resource lifetime, device/surface recovery, multiple windows/charts, custom pass boundaries |
| Input/text | Pointer/keyboard/touch/pen, capture cancellation, focus/modal, shortcuts, CJK IME, Unicode grapheme/bidi, undo/selection/clipboard/secure text |
| Language | Grammar valid/invalid fixtures, schema mismatch, imports/cycles/bounds, runtime vs compile-time IR, action capabilities, hot reload last-valid, formatter idempotence, fuzz |
| Animation | Fake clock, refresh independence, interruption/retarget, layout/exit, cancellation, reduced motion, idle/background |
| Components | Every control both authoring paths, keyboard/semantic action, variants, virtualized data, focus/error states, docking restore/detach |
| Themes | Five × light/dark, system appearance updates, runtime scoped overrides without remount, contrast and reduced motion |
| Charts | Precise coordinates, OHLC/LOD/correction/indicator vectors, real data provenance requirements, pan/zoom/sync, drawings, order ack/reject, recovery, streaming/soak |
| Accessibility | Keyboard-only completion, semantic snapshots, actual native screen readers + browser DOM/IME bridge, focus/live regions, chart alternative data |
| Assets/i18n | Async cache/dedup/cancel, traversal/size limits, CORS/permissions, localization/plural/date/number, RTL and fonts |
| Packaging | Clean native build/run and web deploy over HTTPS, asset manifest, offline embedded assets, user-facing errors |

Visual regression: deterministic bundled font/scale, scene and semantic snapshots plus GPU image comparisons with documented tolerances and per-platform reference where needed; inspect diffs, don't auto-approve. Contrast proposed WCAG AA 4.5:1 normal text, 3:1 large text and relevant nontext controls; test focus/disabled semantics and non-color-only info; do not claim full compliance without audit. Browser tests actual keyboard, pointer, IME and assistive tech on supported versions. CI smoke each commit, longer fuzz/soak/benchmark nightly/hardware runners, manual cross-platform accessibility/release evidence. Fuzz parsers and config/resource limits; Miri where feasible for unsafe invariants.

## Repository bootstrap verification (P0)
Run the clean-checkout, local patch, standalone resolution, native/WASM scaffold compile, graph audit and CI checks defined in 08. Record commands, commit SHAs, and actual resolved package sources. Verify a master commit can reproduce child revisions from their configured remotes (or report remote setup blocked). Compilation of empty scaffolds proves only build infrastructure, not GUI or GPU functionality.

## MVP release checklist (all mandatory)
- [ ] Four Git repositories; master has exactly three direct pinned submodules, no root Cargo workspace or nested submodules; clean recursive checkout reproduces verified combination; independent child and master integration CI; all three buildable workspaces, no forbidden edges; combined consumer dependency audit; unresolved duplicates/growth handled per 05.
- [ ] Published/standalone and ecosystem local dependency resolution verified separately; versioned manifests do not require a sibling checkout for released versions, and prepublication checkout requirements are documented. No unintended mixed sources or unreviewed lockfile changes.
- [ ] Windows/macOS/Linux and browser WASM/WebGPU runtime support verified on agreed matrix. WebGL2 conditional decision recorded. Mobile not required.
- [ ] Shared wgpu renderer, resource/device recovery, direct custom passes; no unjustified native backend.
- [ ] Retained reactive runtime, stable keys, dirty flags, scoped state/tasks, services/commands and demand-driven scheduling.
- [ ] Complete .qui syntax baseline, schemas, runtime/compile-time loading, typed/two-way bindings, slots, loops, imports, diagnostics and state-preserving reload.
- [ ] CSS-inspired stylesheets, tokens, cascade, layout/responsive queries, DPI, and builder parity.
- [ ] Full animation types, deterministic clock, theme integration and reduced motion.
- [ ] Text rendering/headless editing, IME, rich text, code editor and virtualization.
- [ ] All catalog components, composability, five themes/light/dark/system/custom, native/browser galleries with every Rust/.qui example.
- [ ] Native multi-window/docking/detachment, web in-page equivalents, saved layout, asset/locale/accessibility bridges.
- [ ] All required chart series, data/indicator/drawing extension APIs, streaming, GPU performance, financial overlays and chart gallery.
- [ ] CLI, formatter, compiler, inspector, native/web packaging, documentation and example apps.
- [ ] Reference trading workspace runs both forms all targets with synthetic data, accessibility and restore.
- [ ] Benchmarks recorded, approved targets met or explicitly adjudicated; no hidden test skips or unbounded memory; regression baseline established.
- [ ] Security/license review, semver/schema migration docs, CI matrix green, known limitations disclosed, release owner signs off.

Evidence per gate: task IDs, commit/PR, exact commands and reports, screenshots only as supplemental evidence, performance raw results, machine/browser matrix, known limitations and ADR exception if approved. A successful compile alone is not a platform test. A placeholder control is not a completed catalog item. No MVP label until all gates have evidence.
