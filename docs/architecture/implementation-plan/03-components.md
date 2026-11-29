# 03 — Component workspace (`qui-components`)

This independent repository is a direct submodule of `qui-ecosystem`; use versioned public core dependencies and master local patches (08). No nested checkout of core.

```
qui-components/
  Cargo.toml Cargo.lock AGENTS.md README.md CHANGELOG.md
  .github/workflows/
  crates/{qui-components,qui-primitives,qui-themes,qui-icons,qui-docking,qui-editors}/
  apps/qui-gallery/
  assets/{icons,styles,themes}/
  examples/ benchmarks/ tests/ fixtures/ docs/ adr/
```
`qui-primitives` depends on core facade only: focus/selection/scroll/overlay positioning, input/gesture behavior, virtual range and headless control state. `qui-themes` supplies theme definitions atop `qui-style` public tokens; core contains token infrastructure, not built-in themes. `qui-icons` vector icons, licensed built-in subset and custom registry; no mandatory large asset pack. `qui-components` facade composes primitives, icons/themes (feature gates where helpful); `qui-docking` uses core and public component APIs, not internals; expose docking separately to avoid dependency cycle. `qui-editors` composes the public components and core headless editing engine for rich text and code editors. Keep dependencies acyclic: expose editors and docking independently or via an acyclic public facade split. Gallery depends on public facade, editors and docking. No chart dependency. Integration trading workspace can use both libraries in chart gallery/example.

## Required catalog
| Area | MVP components |
|---|---|
| Layout | Row, Column, Stack, Grid, Container, Spacer, SplitPane |
| Controls | Button, IconButton, ToggleButton, ButtonGroup |
| Form | TextInput, TextArea, NumberInput, Select, Checkbox, Radio, Switch, Slider |
| Text/editor | Heading, Label, RichText, CodeEditor (pluggable syntax provider) |
| Navigation | Tabs, Sidebar, Toolbar, Breadcrumb, MenuBar |
| Overlays | Dialog, Modal, Popover, Tooltip, ContextMenu, Dropdown |
| Feedback | Toast, Alert, Badge, ProgressBar, Spinner, Skeleton |
| Data | Table, virtualized DataGrid, VirtualList, TreeView |
| Containers | Card, Panel, Accordion, ScrollArea |
| Advanced | CommandPalette, ColorPicker, ResizablePanel, Docking |

Every component must have typed fluent builder and declarative schema; children/iterators/conditional composition, stable keys, slots, reactive binding, style/class overrides, documented variants/sizes/states, callbacks and accessibility semantics. Prefer composition over inheritance. Core doesn't know standard component types. Standard components use the same public API available to consumers. Headless primitives independently reusable with custom visuals. State is scoped, controlled/uncontrolled props explicit, no resets on theme/style/reload. Validation and input error presentation, focus/keyboard and semantic actions; disabled prevents activation; no inaccessible icon-only buttons. Reduced motion honored. No hardcoded theme colors. Design slot contracts for e.g. button content, input leading/trailing, dialog header/body/footer, custom data grid cell/row, tabs panel and docking panel. Optional macros may reduce boilerplate, not a requirement.

```rust
Dialog::new("settings")
    .header(Row::new().child(Heading::new("Settings")))
    .content(SettingsForm::new())
    .footer(Row::new().child(Button::new("save").label("Save")))
```
Equivalent .qui slot syntax. Test mounted parity, not just parser output.

## Headless behavior and performance
Button action on keyboard/pointer/assistive activation; forms validation, focus association, selection/IME and undo via core; dropdown focus and dismissal; modal trap and restore; menus roving focus, shortcut labels, typeahead; tooltip noninteractive and accessible alternative; sliders keyboard bounds; toast live regions; selection models for list/tree/table; keyboard and screen-reader virtual row/cell navigation. Virtual list/grid variable and fixed heights, overscan budget, stable keyed selection and scroll anchoring, incremental updates, sortable/filterable data sources without cloning everything. Rich text/editor only shapes visible regions where possible; syntax provider async/cancellable; editor selection/IME, large docs, code font, line numbers and undo. Data virtualization benchmark at 100k logical rows.

## Themes
| Theme | Dark palette seed (background/surface/accent/text) | Light palette seed |
|---|---|---|
| Graphite (default) | #18181b/#27272a/#a1a1aa/#fafafa | #fafafa/#ffffff/#52525b/#18181b |
| Indigo | #0b0e1c/#15182c/#6366f1/#e0e4ff | #f5f5ff/#ffffff/#4f46e5/#1e1b4b |
| Nord | #2e3440/#3b4252/#88c0d0/#eceff4 | #eceff4/#ffffff/#5e81ac/#2e3440 |
| Forest | #101c17/#1c2c24/#34a77c/#e3f3eb | #f0f7f3/#ffffff/#237a57/#163a2b |
| High Contrast | #000000/#151515/#ffdf00/#ffffff | #ffffff/#f0f0f0/#1748ce/#000000 |
Seeds are proposals, not certified contrast pairs. Derive and test foreground-on-accent, borders, muted text, focus, hover/pressed/selected/disabled, success/warning/danger/info. Include chart bullish/bearish/grid/axis/series palette roles and non-color-only encoding. Typography family/weight/size/line height, spacing, radius, density, shadows, opacity, motion tokens (0/100/200/350ms proposed). Light/dark/system independent of theme identity; system changes detected; app/window/subtree overrides, custom Rust builder or .theme.qui; extend built-in with validation; state remains mounted. Color-only change paint, metrics layout, motion respects reduced motion. Test five themes × two resolved modes; system-mode transitions and contrast WCAG targets in 07.

## Docking and window persistence
Dock tree split(axis,ratio), tabs(active,panel IDs), floating/detached panel references. Drag preview, drop zones, min sizes, keyboard docking/resize alternative, collapse empty branches, tab reorder, state-preserving transfer by explicit runtime contract. Native detachable windows with shared app services, per-monitor DPI; web in-page floating panels and optional supported separate-window capability. Versioned save/restore, validate tree and panel IDs, missing-panel placeholder with recovery (not placeholder implementation), clamp geometry, migrate layouts. Don't persist sensitive contents by default. Test cross-window focus, DPI, drag cancellation, restore and theme switches.

## Gallery MVP
Native + public web-deployable gallery sharing code. Every component: live variants, property editor from schema, Rust and .qui snippets, keyboard/assistive usage, interaction state examples, themes/density/reduced-motion, composition patterns, responsive layouts, animation examples/curves/spring tuning, inspector links, performance stats and visual snapshots. Gallery uses own public components exclusively, no separate UI framework. Provide navigation, search and accessible code copy. CI checks all registrations appear in catalog and both authoring paths build. No component called done without docs, tests, both examples and gallery entry.
