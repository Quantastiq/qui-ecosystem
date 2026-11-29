# Architecture

Accepted: three independent Cargo workspaces in direct Git submodules; `qui-components -> qui` and `qui-charts -> qui`; no reverse dependencies, no nested submodules. Retained reactive data-oriented UI, generational identity, GPU-first wgpu, native + WASM parity, declarative `.qui`, CSS-inspired styling, accessibility, i18n/RTL, animation, assets, independent chart data/calculation, strict dependencies. Specialized native GPU backends require evidence. See the imported complete specifications; proposals remain proposals unless accepted in an ADR.
