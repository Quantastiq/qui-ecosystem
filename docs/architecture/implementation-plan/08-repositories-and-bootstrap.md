# 08 — Repository architecture and Phase 0 coding-agent brief

**Status:** repository model accepted; names, exact toolchain, tooling, dependency versions and release mechanisms subject to verification. This is the standalone setup assignment for F01. Read README and 05–07 alongside it. Phase 0 establishes infrastructure and contracts; do not implement or claim completed framework features, publish crates, or proceed to Phase 1 without approval.

## Objective and ownership
Create four independently versioned Git repositories. The working master name is `qui-ecosystem`; its only three direct Git submodules are `qui`, `qui-components`, and `qui-charts`. Each submodule is one independent Cargo workspace. The master has no `Cargo.toml`, no production Rust library code and no permanent fourth workspace. Do not nest another core checkout inside either downstream repository. QUANTASTIQ stays separate and consumes public library APIs.

The master owns cross-library specifications, global ADRs, roadmap, integration test scenarios, compatible child revision pins, shared dependency policy, ecosystem release verification and coordinated work assignment. Each child owns implementation, local ADRs, documentation, tests, benchmarks, examples/galleries as applicable, CI and independent releases. Shared rules must be accessible in standalone clones via maintained local agent instructions and a link to the versioned master specification; do not assume a parent directory exists. The exact pinned commits, not branch heads or a version table, are authoritative for ecosystem reproduction.

## 1. Master repository layout
```text
qui-ecosystem/
├── .gitmodules
├── .cargo/config.toml
├── .github/
│   ├── workflows/{integration,dependencies,compatibility,benchmarks,release}.yml
│   └── CODEOWNERS
├── qui/                       # direct Git submodule
├── qui-components/            # direct Git submodule
├── qui-charts/                # direct Git submodule
├── docs/
│   ├── architecture/
│   ├── specifications/{core,components,charts,language,styling}/
│   ├── adr/
│   ├── roadmap/
│   ├── standards/
│   └── benchmarks/
├── integration/{fixtures,scenarios,compatibility,visual-regression}/
├── scripts/{bootstrap,build,test,dependencies,release}/
├── AGENTS.md
├── ARCHITECTURE.md
├── ROADMAP.md
├── CONTRIBUTING.md
├── SECURITY.md
├── README.md
├── .gitignore
├── .editorconfig
├── rust-toolchain.toml
├── rustfmt.toml
├── deny.toml
├── versions.toml
└── justfile
```
No root Cargo manifest. A temporary ignored integration consumer package may be generated for combined dependency and runtime tests; remove or retain only as ignored test output, never register as a fourth permanent workspace. Master shared tooling, fixtures and scripts are allowed. Import the complete implementation-plan bundle into `docs/architecture/implementation-plan/` preserving relative links; link its sections from the other docs directories rather than creating divergent copies. Use existing repository names and paths if already agreed; inspect and preserve any existing code/history. Confirm remote ownership/visibility before creating repositories or pushing.

## 2. Child workspaces
Use the following initial crate layout, with valid minimal packages and documentation of unimplemented features. Create Cargo manifests using consistent edition, MSRV, resolver, workspace package metadata/dependencies/lints and explicit features. Choose stable toolchain and resolver after compatibility checks; do not introduce speculative dependencies. Avoid unnecessary cycles or permanently empty crates. If a crate split needs changing, record an ADR. Keep any host-only tools out of default WASM build sets.

```text
qui/
├── Cargo.toml / Cargo.lock
├── .github/workflows/
├── crates/
│   ├── qui/                # public facade
│   ├── qui-core/
│   ├── qui-platform/
│   ├── qui-renderer/
│   ├── qui-layout/
│   ├── qui-reactive/
│   ├── qui-animation/
│   ├── qui-input/
│   ├── qui-text/
│   ├── qui-style/
│   ├── qui-canvas/
│   ├── qui-accessibility/
│   ├── qui-assets/
│   ├── qui-i18n/
│   ├── qui-declarative/
│   ├── qui-parser/
│   ├── qui-compiler/
│   ├── qui-macros/
│   └── qui-devtools/
├── tools/{qui-cli,qui-fmt,qui-lsp}/
├── examples/ benchmarks/ tests/ fixtures/ shaders/ docs/ adr/
└── AGENTS.md / README.md / CHANGELOG.md

qui-components/
├── Cargo.toml / Cargo.lock
├── .github/workflows/
├── crates/{qui-components,qui-primitives,qui-themes,qui-icons,qui-docking,qui-editors}/
├── apps/qui-gallery/
├── assets/{icons,styles,themes}/
├── examples/ benchmarks/ tests/ fixtures/ docs/ adr/
└── AGENTS.md / README.md / CHANGELOG.md

qui-charts/
├── Cargo.toml / Cargo.lock
├── .github/workflows/
├── crates/{qui-charts,qui-chart-core,qui-chart-renderer,qui-chart-series,
│          qui-chart-financial,qui-chart-indicators,qui-chart-drawing,qui-chart-interaction}/
├── apps/qui-chart-gallery/
├── shaders/ examples/ benchmarks/ tests/ fixtures/ docs/ adr/
└── AGENTS.md / README.md / CHANGELOG.md
```
`qui-lsp` is reserved for later full language-server work, not an MVP obligation. Reserve five theme resources (Graphite, Indigo, Nord, Forest, High Contrast) for later implementation. Local Git histories, changelogs and lockfiles belong to the child repos. `qui-chart-core` and `qui-chart-indicators` must not require QUI, wgpu or the components library. `qui` must not depend on either downstream library; default `qui-charts` must not depend on `qui-components`. Optional chart-gallery/adapter integration can use components; avoid cyclic dependencies. `qui-components` must not depend on charts. All crate graphs acyclic. See 01, 03 and 04 for subsystem responsibilities.

## 3. Git submodule setup and reproducibility
Use actual repository URLs, not assumed organization/account names. With authorized remotes already created and initial child commits accessible:

```bash
# Run inside the initialized master repository. Set the three variables to actual URLs.
git submodule add "$QUI_REPO_URL" qui
git submodule add "$QUI_COMPONENTS_REPO_URL" qui-components
git submodule add "$QUI_CHARTS_REPO_URL" qui-charts
git add .gitmodules qui qui-components qui-charts
git diff --cached --submodule=log
# Commit through the authorized project workflow after review.
```

Example `.gitmodules` (replace URL placeholders with actual accessible remotes):
```ini
[submodule "qui"]
    path = qui
    url = <QUI_REPO_URL>
[submodule "qui-components"]
    path = qui-components
    url = <QUI_COMPONENTS_REPO_URL>
[submodule "qui-charts"]
    path = qui-charts
    url = <QUI_CHARTS_REPO_URL>
```
A `branch = main` setting is optional and not required for reproducibility. Default sync must never use `git submodule update --remote`. Normal commands:
```bash
git clone --recurse-submodules "$MASTER_REPO_URL"
# In an existing master checkout, after reviewing local changes:
git submodule update --init --recursive
git submodule status --recursive
git ls-tree HEAD qui qui-components qui-charts
```
The three entries must be mode 160000 gitlinks. Submodule checkout normally uses detached HEAD; developers create or switch to named branches before editing. Use `git status` in master and each child; refuse destructive sync if changes or unpushed work would be lost. Never force reset or clean. No extra submodules within children. An offline/local bootstrap may use authorized local repositories if remote access is missing; explicitly record that a remote clean clone and remote CI are still blocked, rather than fabricate remotes or mark them complete. For private repositories, configure least-privilege CI credentials able to read all three; no secrets in repository files.

## 4. Cargo dependency resolution and lockfiles
Maintain ordinary versioned dependencies for public crates. Within each workspace centralize compatible versions using `[workspace.dependencies]`; packages inherit as appropriate. Cross-workspace consumers should not depend on fixed sibling directory layouts in published manifests. Example in downstream workspace root:
```toml
[workspace.dependencies]
qui = { version = "0.1.0", default-features = false }
```
Enable audited features explicitly. In a child package use `qui = { workspace = true }` when applicable. The exact initial version `0.1.0` is a proposal. Before any library release, standalone downstream builds need an explicit compatible upstream checkout or another documented, authorized source override; do not claim crates.io availability.

Proposed master `.cargo/config.toml`:
```toml
[patch.crates-io]
qui = { path = "qui/crates/qui" }
qui-core = { path = "qui/crates/qui-core" }
qui-style = { path = "qui/crates/qui-style" }
qui-animation = { path = "qui/crates/qui-animation" }
qui-components = { path = "qui-components/crates/qui-components" }
qui-charts = { path = "qui-charts/crates/qui-charts" }
```
Extend or generate entries for every cross-workspace registry crate used by consumers; do not duplicate package sources. Local patch versions must satisfy consumer constraints. Cargo may select a higher compatible registry version or retain another source in a lockfile if patch resolution is not controlled: explicitly verify selected package IDs, versions and manifest paths. Use master-root-relative paths in this configuration and verify discovery when invoking Cargo from the master and child directories. A manifest path alone does not guarantee discovery of a config outside the invocation directory; standardize `cd`/`--manifest-path` in scripts. Ensure the temporary integration consumer is inside the master config discovery hierarchy (and ignored), or pass an explicit equivalent config. Test clean builds from all supported working directories. For crates.io publication, check actual packaged manifests and compile against the intended released upstream version, without local patches. If Cargo patches do not meet prepublication requirements, document and validate an explicit alternative source override in P0; never silently publish a package with unavailable dependencies.

Each child keeps its own lockfile for repository builds, while final downstream consumers resolve their own. Local patched sources may differ from standalone registry sources, so do not assume one committed lockfile always supports both modes unchanged. Define canonical child lockfile policy, use isolated CI checkout/temporary consumer when resolution must update, retain the resolved lock and metadata with test evidence, and fail or flag unexpected changes to tracked child lockfiles. `--locked` should be used for the appropriate already-resolved mode; do not bypass it silently. Before publication, stand-alone CI may explicitly clone the pinned core commit and pass a generated local patch configuration. After publication, independently verify a registry-only build. A release consumer can use `cargo package` verification once actual upstream packages are available. Never report a patch-based build as a registry build.

## 5. Dependency policy and integration consumer
Follow 05: inspect direct/transitive graph, duplicate versions, features, licensing/security, build time and WASM size. Consolidate versions and remove unnecessary features. If significant dependency growth or duplicate versions remain, replace the smaller/more practical offending crate with focused in-house code, with tests and an ADR for any unavoidable exception. Do not force incompatible versions. Use `cargo metadata`, `cargo tree --duplicates`, `cargo tree -e features`, optional cargo-deny and cargo-machete after auditing dev tools. Record target/feature set and exact sources.

Create a generated integration consumer with all three public facades as dependencies and their intended features; use the master patch configuration. Check default/core-only/chart-without-components and supported feature combinations. Validate target graphs for Windows/macOS/Linux and `wasm32-unknown-unknown` separately; distinguish host tools/dev deps from runtime. Check no unintended copies of ecosystem crates or GPU dependency versions. Generate under an ignored master integration temp directory or disposable checkout, not as a permanent fourth workspace. Store dependency report, lockfile provenance and explicit exceptions as CI evidence. Integrate smoke tests for the public facades, then extend to reference native and browser applications in P1+. Do not claim empty scaffold tests exercise real rendering.

## 6. Two-level CI/CD
**Child CI:** format, Clippy, native tests and docs, WASM compilation for target-compatible packages (host proc macros/CLI/LSP tested as host tools), dependency and licensing checks, benchmark compile. Add actual browser/native runtime tests and hardware benchmarks when functionality exists. Standalone child CI must establish its documented upstream source, not depend on implicit ancestor config. A PR may have upstream candidate refs; record them and verify exact source provenance.

**Master CI:** checkout the exact three gitlinks recursively (including coordinated PR candidates), verify all are reachable in configured remotes, build/test each workspace, run combined integration consumer, validate public contract compatibility and duplicate dependency graph, run native and browser tests/visual regression/benchmarks/soak when available, retain evidence and verify release compatibility. Matrix: macOS ARM64 and x64 where supported, Windows x64, Linux x64, supported Chromium/Firefox/Safari WebGPU versions after capability checks. Compilation-only checks cannot establish runtime support. Use appropriately permissioned hardware runners for actual GPU benchmarks, report unavailable platforms/GPU and keep gates pending. Use stable pinned CI actions/tools under project security policy, do not introduce runtime dependencies for CI.

Trigger ecosystem integration for candidate pointer changes and shared standards/contract changes; child CI should link or request an integration candidate run for public API changes. Do not automatically test `main` in all children in place of gitlink pins. A scheduled latest-head compatibility check may be supplemental, labeled separately. Do not create passing placeholder benchmark, browser or release jobs; conditional jobs must report pending/no implementation clearly. Use explicit release authorization and avoid auto-publishing in P0.

## 7. Coordinated development and release workflow
1. Start from a known master pin set; inspect existing working changes, create scoped child branches and a master branch. Use separate worktrees for agents if needed and coordinate ownership.
2. Implement changes only in the owning repo. Core API changes require a master ADR/contract update and downstream conformance tests. Prefer additive transition APIs; breaking coordinated changes need explicit candidate pins and sequencing.
3. Commit and push child changes to authorized reachable refs before master points to them. The master PR names child PRs/SHAs, exact compatible versions, and integration evidence. Never pin an unpublished/unreachable SHA in a merged master commit.
4. Run master integration CI against those candidate pins. Merge child changes according to coordinated plan, reverify final child SHAs (squash/rebase may change IDs), then merge master pin update once all referenced commits are available. Cross-repository commits are not atomic; the master commit represents a tested combination. Master pointer changes require review. Do not push or modify remotes without authorization.
5. Independently publish child crates only after their applicable release gates and in dependency order. Core leaf crates/facade first, then downstream packages. A master ecosystem release/tag pins verified sources and documents a compatible release matrix. `versions.toml` is descriptive; validate it against actual package manifests/tags, never substitute it for exact gitlinks. Initial synchronized versions are proposed; later independent versions are supported.

```toml
# versions.toml — example
[ecosystem]
version = "0.1.0"
[libraries]
qui = "0.1.0"
qui-components = "0.1.0"
qui-charts = "0.1.0"
[compatibility]
declarative_language = 1
component_schema = 1
rendering_contract = 1
```
These values are placeholders for metadata decisions, not published versions or finalized ABI guarantees. Record release policies, MSRV/license and schema compatibility through ADRs. No publishing during Phase 0.

## 8. Master documentation, ADRs and agent instructions
Import README and 01–08 unchanged except deliberate reviewed updates. Master ADRs use 05's existing ID sequence: ADR-001 three workspaces, ADR-002 platform parity, ADR-003 wgpu-first, ADR-004/005/006 runtime and storage, ADR-007/008 language and styling, ADR-010 animations, ADR-011/012/013 components and GPU/chart contracts, ADR-015 dependency rules, ADR-020 submodule architecture, ADR-021 Cargo/CI proposal. Do not renumber or overwrite earlier ADRs; use next unused IDs for new decisions. Each includes status, context, decision, rationale, alternatives, consequences, owner and evidence. Document open decisions (toolchain/MSRV, license, browser floors/WebGL2, version and release policies). Preserve MVP scope and all previously agreed requirements in README.

Root `AGENTS.md` governs architecture, dependencies, testing, native/WASM parity, agent handoff, ownership and cross-repo commit coordination. Child `AGENTS.md` adds workspace-specific rules, links master specs and includes enough mandatory policy to operate in a standalone clone. No private cross-library APIs, no competing shared infrastructure, no undocumented architecture changes, no fake completed features, no unnecessary deps, no force pushes or changes to unrelated repositories. Require unit/integration tests, docs, benchmark evidence for performance-sensitive changes and reports of skipped tests/blockers. Review other agents' edits before modifying shared files.

## 9. Developer commands
Provide a root `justfile` (proposed development-only tool) with scripts that invoke explicit workspace paths and preserve user changes. At minimum implement and verify `just bootstrap`, `just status`, `just sync`, `just verify-submodules`, `just build`, `just build-core`, `just build-components`, `just build-charts`, `just build-web`, `just test`, `just test-web`, `just test-integration`, `just format`, `just lint`, `just check-dependencies`, `just ci`. For `test-web`, distinguish scaffold compilation from browser runtime; no silent success if required runtime fixtures do not yet exist. `sync` only checks out pinned SHAs and refuses unsafe working trees. Bootstrap documents required tools (Rust toolchain, WASM target, Git, just or equivalent) and does not install or modify global settings without authorization. Future commands `gallery`, `gallery-web`, `chart-gallery`, `chart-gallery-web`, `benchmark`, `verify-release` may be reserved and must report not implemented until meaningful. Do not add Rust dependencies solely to wrap existing command-line tools.

## 10. Phase 0 acceptance checklist
- [ ] Four Git repositories exist; exactly three direct submodule gitlinks in master, no nested submodules; no root Cargo manifest/permanent fourth workspace.
- [ ] All three child repos have Cargo workspace manifests, intentional lockfiles and valid scaffold packages; toolchain/MSRV, resolver, lints and host/target build selection documented.
- [ ] Local recursive checkout works at pinned SHAs; remote clean clone verified if authorized remote available; local changes safeguarded.
- [ ] Native and WASM target-compatible scaffold compilation tested; actual OS/browser GPU compatibility remains a later gate.
- [ ] Combined consumer resolves intended local sources and compatible package versions; standalone source strategy demonstrated, with registry-only verification deferred until packages exist.
- [ ] No forbidden/cyclic dependencies; graph audit outputs available, baseline duplicates/growth documented with remediation.
- [ ] Master and child CI workflows established and verified to the extent available; exact gitlink checkout and credential requirements documented; pending hardware/runtime jobs disclosed.
- [ ] README/01–08 specs imported and linked; initial ADRs and root/child agent instructions in place.
- [ ] Root development commands verified; future commands explicitly report missing functionality, no misleading no-op passes.
- [ ] Independent release/compatibility policy documented; no crate publication or unrelated business logic.
- [ ] All unresolved setup issues and deviations from architecture recorded; any failed or blocked acceptance criterion remains unchecked.

## 11. Final report and stop condition
Provide repository tree, local/remote URLs as authorized, master and child commit IDs, `.gitmodules` configuration, Cargo package inventory, toolchain, actual dependency graph and lockfile/source evidence, native/WASM command results, CI summary, ADR list, acceptance checklist with each status, unresolved blockers, and recommendations for P1. Include exact commands and failed/skipped results. Do not report network, browser, GPU or publishing tests you did not run. Stop at Phase 0; Phase 1 is the end-to-end architecture validation slice described in 06 and 07.
