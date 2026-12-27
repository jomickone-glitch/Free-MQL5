# QNE Free Tools Factory - Roadmap to 200 free tools

All tools are **read-only** or **chart cosmetics**: they never call `OrderSend`, never
modify positions, and never leak the proprietary QNE engines (quantum forces,
proprietary math). Every tool is unique to avoid duplicate-rejection on any platform.

Status: **60 tools shipped** (tools 01-60). This roadmap holds the idea bank for the
next batches. Rule of thumb: ship 5-15 tools per batch, grouped by category.

---

## Categories already shipped (01-30)

| # | Tool | Type |
|---|------|------|
| 01 | Position Size Calculator | EA (read-only) |
| 02 | Trading Session Clock | Indicator |
| 03 | Candle Countdown | Indicator |
| 04 | Spread Monitor | Indicator |
| 05 | Risk / Reward Calculator | Indicator |
| 06 | Account Snapshot | EA (read-only) |
| 07 | Price Alert Panel | EA (read-only) |
| 08 | Pip Value Calculator | Indicator |
| 09 | Margin Calculator | Indicator |
| 10 | Previous High/Low | Indicator |
| 11 | Daily Open Line | Indicator |
| 12 | Round Number Levels | Indicator |
| 13 | Candle Size Meter | Indicator |
| 14 | Bid/Ask Lines | Indicator |
| 15 | ATR Display | Indicator |
| 16 | Daily Range Display | Indicator |
| 17 | Swap Rates Viewer | EA (read-only) |
| 18 | Symbol Specifications | EA (read-only) |
| 19 | Trade History Exporter | EA (read-only) |
| 20 | Floating P/L Calculator | EA (read-only) |
| 21 | Trading Checklist | EA (interactive, no trading) |
| 22 | Chart Screenshot | EA (utility) |
| 23 | Chart Notes | EA (utility) |
| 24 | Chart Theme Manager | EA (cosmetics) |
| 25 | Timeframe Switch | EA (navigation) |
| 26 | Symbol Favorites | EA (navigation) |
| 27 | Connection Monitor | EA (read-only) |
| 28 | Candle Data Export | EA (export) |
| 29 | Object Manager | EA (chart care) |
| 30 | MarketWatch Snapshot | EA (detector) |

## Shipped batches 16-19 (31-50)

| # | Tool | Type |
|---|------|------|
| 31 | Volatility Scanner | EA (detector) |
| 32 | Session Overlap Timer | EA (monitor) |
| 33 | Lot Converter | EA (calculator) |
| 34 | Symbol Correlation Meter | EA (detector) |
| 35 | Pivot Points Panel | EA (calculator) |
| 36 | Monthly Open Line | Indicator (levels) |
| 37 | Volume Profile Lite | Indicator (visualization) |
| 38 | Candle Pattern Finder | Indicator (detector) |
| 39 | High Volume Alert | Indicator (detector) |
| 40 | Gap Detector | Indicator (detector) |
| 41 | Spread History | Indicator (monitor) |
| 42 | Trend Slope Meter | Indicator (monitor) |
| 43 | Swing High Low | Indicator (levels) |
| 44 | Currency Strength Lite | Indicator (monitor) |
| 45 | Big Move Alert | Indicator (detector) |
| 46 | Trade Session Stats | EA (monitor) |
| 47 | History Equity Sketch | EA (visualization) |
| 48 | Broker Time Mirror | EA (monitor) |
| 49 | Risk Limits Panel | EA (monitor) |
| 50 | Symbol Health Check | EA (detector) |

## Shipped batch 20 (51-60)

| # | Tool | Type |
|---|------|------|
| 51 | Fresh High Low Scanner | EA (detector) |
| 52 | Range Breakout Detector | Indicator (detector) |
| 53 | Stagnation Detector | Indicator (detector) |
| 54 | Divergence Spotter | Indicator (detector) |
| 55 | MTF Signal Board | EA (monitor) |
| 56 | Fibonacci Auto | Indicator (visualization) |
| 57 | Auto Trend Lines | Indicator (visualization) |
| 58 | Grid Overlay | Indicator (visualization) |
| 59 | Session VWAP | Indicator (visualization) |
| 60 | Zone Highlighter | Indicator (visualization) |

---

## Idea bank for the next 140 tools (tools 61-200)

Items already shipped are crossed off the original bank. Covered so far:
divergence radar, Asian range box, grid overlay generator, doji/engulfing/pin
bar radar (pattern finder), volatility spike (big move alert), volume spike
(high volume alert), gap detector, currency strength snapshot, symbol
correlation table, cross-timeframe trend table (MTF board), Fibonacci
retracement helper, trend line touch counter (auto trend lines), session
high/low detector (fresh high/low scanner), range expansion detector
(stagnation detector).

### A. Detectors - target 40

News blackout window detector, Trend strength via ADX display,
Overbought/oversold scanner (RSI display),
Support/resistance proximity radar, Liquidity sweep marker (visual),
London breakout box, NY range box, Weekend gap mapper,
Spread widening alert, Ping/latency graph, Fractal cluster detector,
Inside bar radar, Three-candle momentum radar,
Candle exhaustion wick meter, Consecutive candle streak counter,
Equal highs/equal lows marker, Double top/bottom visual radar,
Breakout retest marker, Higher-highs/lower-lows structure labels,
Pivot proximity meter, Fibonacci confluence detector, Moving
average alignment scanner, Correlation heatmap (price-based), Holiday/half-day
calendar note panel, Server time vs local time offset panel, DST shift advisor.

### B. Monitoring panels (live info) - target 40

Open positions table, Pending orders table, Closed deals today, Daily P/L
tracker, Weekly P/L tracker, Monthly P/L tracker, Win-rate snapshot,
Profit-factor snapshot, Best/worst pair of the day,
Drawdown monitor, Margin level gauge, Account age + growth,
Commission summary, Swap accumulated viewer, Breakeven distance monitor,
Time-in-trade timer, Stale-position alert (no movement), Partial-close history
viewer, Order execution speed logger (local), Quote age monitor per symbol,
Weekend gap risk viewer, Trading-day progress
bar, Market open/close countdown, Holiday market hours viewer,
Session P/L per session (manual notes), R:R of open positions monitor,
Distance-to-TP/SL monitor (read-only), Free margin stress tester (math only).

### C. Calculators - target 30

Compounding projection, Recovery factor calculator, Kelly fraction calculator
(math only), Break-even price adjuster, Partial close lot splitter, Trailing
stop distance planner, ATR-based stop planner (raw ATR, no QNE math),
Camarilla calculator, Fibonacci extension helper, Value-at-risk estimate (raw vol),
Volatility percentile calculator, Average daily range planner, Swap cost
projector (7-day), Overnight hold cost compare, Lot ladder table,
Position scaling planner, Martingale risk visualizer (warning only),
Risk-of-ruin estimator (math only), Win-rate needed for target R, Cost of
spread in pips-year, Point value multi-symbol table, Contract size converter,
Unit converter (lots<->units<->notional), Pip-to-currency converter,
Cross-rate check, Time-zone pip planner, Friday-close cost estimator,
Margin-call distance calculator.

### D. Chart utilities / cosmetics - target 30

Vertical session separators, Time zone vertical lines, Custom period
separators, Auto-screenshot on new bar, Screenshot on pattern, Chart event
marker (manual stamps), Trade idea stamps (visual only), Price level ladder
buttons, Quick horizontal line tool, Quick vertical line tool, Quick box tool,
Quick fib tool, Line cleaner by age, Label repositioner, Zoom presets,
Price scale presets, Chart in window manager, Multi-chart theme sync,
Chart profile switcher, Auto-scroll timer, Pause/step review toolbar,
Candle-by-candle review helper, Quadrant price/time
grid, Median line starter tool, Pitchfork helper, Volume by price histogram
(raw ticks), Tick speedometer, Bar speed meter (bars per minute),
Chart activity heatmap.

### E. Data / export / documentation - target 30

History export per symbol, Multi-symbol OHLC export, Tick count export,
Equity log to CSV, Position snapshot export, Orders
journal export, Alert log export, Indicator values snapshot export
(standard indicators only), Timeframe coverage report, Data quality report
(gaps/holes), Symbol list export, Market Watch export, Broker specs bundle
export, Template note exporter, Chart description exporter (PNG+CSV),
Session statistics CSV, Candle statistics CSV (ranges/streaks), Day-of-week
stats (raw data), Hour-of-day stats (raw data), Volatility by hour CSV,
Spread by hour CSV, Volume by hour CSV, Gap history CSV, Weekly change CSV,
Monthly change CSV, High/low distance CSV, Round number touch log,
Event log exporter, Backup notes to file.

---

## Hard rules for every new tool

1. **No trading.** No `OrderSend`, no position modification, no account changes.
2. **No proprietary QNE technology.** Free tools use only standard MQL5 data and
   simple math; the 6 quantum forces and the proprietary math engine stay paid.
3. **Unique by design.** Before building, check the catalog: a new tool must add
   a new function, not a restyle of an existing one.
4. **QNE look.** Every panel uses `Include/QNE/QNEPanel.mqh` for the shared
   dark + cyan identity.
5. **Easy to use.** Attach, see, act. One panel, zero mandatory inputs.
