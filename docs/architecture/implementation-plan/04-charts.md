# 04 — Chart workspace (`qui-charts`)

This independent repository is a direct submodule of `qui-ecosystem`. Core GUI integration uses versioned public `qui` APIs and the master local patches (08); chart model and indicator packages remain independently usable. No nested submodules.

```
qui-charts/
  Cargo.toml Cargo.lock AGENTS.md README.md CHANGELOG.md
  .github/workflows/
  crates/{qui-charts,qui-chart-core,qui-chart-renderer,qui-chart-series,
          qui-chart-financial,qui-chart-indicators,qui-chart-drawing,qui-chart-interaction}/
  apps/qui-chart-gallery/
  shaders/ examples/ benchmarks/ tests/ fixtures/ docs/ adr/
```
Chart core independent of GUI/wgpu: model, time/price coordinates, precision, viewport, scales, snapshots, data provider. Series/financial/indicators depend on core; drawing model/hit test depends on core; interaction owns pan/zoom, hit testing and crosshair coordination using public contracts; rendering depends on core and public qui canvas/renderer interfaces, not private storage. Facade integrates typed builders, .qui schemas, theme roles and input. Optional gallery/integration layer may import components, no default chart dependency on them. Chart-core can later be reused from mobile/native clients independent of GUI.

## Data and streaming
Use columnar OHLCV/time buffers with stable sample identity; integer timestamps and price ticks or documented exact decimal representation where appropriate, f64 for continuous transforms, origin-relative f32 GPU coordinates to avoid precision loss. Define units, missing values, gaps, session boundaries, time zones, DST, trading calendars supplied by caller. No implicit real-market data entitlement. Data API supports immutable snapshot/version, range query, append/update-last, correct historical ranges, replace/reset; validate ordering and OHLC consistency, reject invalid/NaN where inappropriate. Use chunked bounded storage and optional external provider, avoid clones; a million historical candles resident on reference hardware. Backfill/live sequence watermark, dedup/reconcile corrections; distinguish current forming vs completed bar. Ingest queues bounded, latest snapshots coalesce only when lossless for semantics; fills/trades/order book deltas maintain sequence or resync. Aggregation/indicator math must see all required samples; frame coalescing is presentation only.

## Scales, viewport, layout
Time/index/category, linear/log (validate positive domain), multiple independent left/right scales, percentage/normalized where useful, price formatting/tick spacing, autoscale and manual lock, axis labels and collision avoidance, panes with shared time axis, shared-price scale multiple higher timeframes, synchronize crosshair/time/zoom across charts via scoped group IDs. Financial chart data gaps handled explicitly. Pixel-to-data inverse mapping, high DPI and RTL formatting. Visible-range binary search plus LOD buckets preserving first/last and extrema; OHLC aggregation preserves open/high/low/close/volume, no misleading sampled wicks. Recompute only changed chunks; data changes outside viewport avoid unnecessary draw. Overlay hit testing via CPU indexed bounds and z order, GPU picking only justified by profiling.

## MVP chart series
Line/area, bar/histogram, scatter, pie/donut, candlesticks/OHLC, volume profile (price-bin horizontal histograms, POC/value-area algorithm documented), footprint (bid/ask/delta cells), order-book liquidity heatmap (time × price aggregated tiles). Numeric chart examples include axis labels, legends, tooltips, selection, responsive layout. Financial profiles require appropriate trade-at-price/volume inputs, not fabricated from OHLC; order-book heatmap requires sequenced depth snapshots/deltas; footprint requires bid/ask classification or explicit provided side, with provenance. Indicator plugin contract typed inputs/outputs, lookback/warmup, incremental update and historical correction; ship baseline SMA, EMA, ATR, VWAP (session definition), volume and example custom indicator (proposed minimum). CPU baseline, optional GPU compute only if beneficial, browser capability checks. Indicator computation independent of rendering and test against known vectors. No promise of every third-party indicator.

## Renderer contract
Use shared device, surface and frame scheduler from qui. Instanced candle body/wick geometry, batched line/area, volume bins, glyph atlas shared where possible, heatmap texture/tiled buffers and dirty range uploads. CPU visibility/aggregation and bounded GPU buffers; optional compute pipeline behind capability check, CPU fallback. No one UI node per point/cell. Use separate cached base/series and overlay passes so crosshair movement doesn't rebuild candle geometry. Scissor/clip and z-order integrate standard overlays; multiple charts same surface. Device-generation changes recreate buffers/pipelines from CPU source; report unsupported features explicitly. Shared render extension interface per 01; no raw internal access. Instrument upload bytes, visible vertices, draw calls, CPU/GPU times, resident memory. No per-chart swapchain/device.

## Interaction and overlays
Pan/zoom wheel/pinch, crosshair, nearest sample tooltip, viewport autoscale, drag price/time scale, selection, multiple panes, axis and drawing hit tests, keyboard navigation, accessible summary/current sample, table alternative. Draw tools: horizontal/vertical line, trend line, ray, rectangle, Fibonacci retracement, annotation/text, risk/reward visual box; handles, snap-to-price/time, edit/delete, undo/redo, versioned persistence; tool plugin API and custom series registry. Trading overlay: position, entry/current price, quantity, TP/SL lines and handles, order updates with validation, cancellation and explicit acknowledgement. Dragging creates proposed change; app service owns authorization, broker validation, confirmed vs pending state; rejection restores confirmed data, never simulate fill as actual. Demo uses synthetic actions only. Live prices immediate; optional viewport/series/zoom animations, reduced motion; never interpolate actual order status. Use pointer capture and deterministic transforms.

```rust
Chart::new("execution")
    .series(CandlestickSeries::new(data).up_color(theme.bullish))
    .series(LineSeries::new(ema))
    .crosshair(true).price_scale(ScalePosition::Right)
    .zoomable(true).pannable(true)
```
Expose typed schema for chart, series, scales, indicators, overlays, drawing config; equivalent .qui binds opaque typed dataset/provider and actions. No copying dataset into config. Theme tokens/overrides and responsive sizing; maintain viewport/selection/drawings on reload. Public extension docs with custom series/drawing and indicator examples.

## Gallery and release evidence
Native/web chart gallery all series, multiple scales/panes, synchronized viewports, financial profiles/footprints/heatmaps, editable drawings, synthetic live streaming, custom indicators, GPU stats and LOD toggles, accessible keyboard navigation, theme switching and Rust/.qui examples. Reference trading integration uses components optionally. Benchmarks: 1M resident bars/2k visible, 100k synthetic ingress events/s native target, browser measured capability tier, 4 charts plus DOM/watchlist, corrections and resizing. Verify exact data/LOD/coordinate correctness, no hidden drops, order overlay ack/reject, memory soak, device recovery, integration through public APIs. See 07.
