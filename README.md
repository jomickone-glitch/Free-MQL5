# QNE Free Tools Factory

**Free, professional MQL5 tools for MetaTrader 5** - part of the Quantum Forex Engine (QNE) product family.

A collection of 30 lightweight, read-first utilities that solve everyday trading problems: sizing, sessions, spreads, levels, exports, chart utilities and detectors. Every tool is **permanently free**, has **no expiration**, **no external licenses**, **no intrusive advertising** and **never opens, closes or modifies trades**.

> Es la linea gratuita de captacion de la familia QNE. No incluye los motores cuantitativos, las fuerzas cuanticas ni la tecnologia de los productos premium (QNE Professional / Quantum / Integrated).

---

## Product philosophy

| Free tools | QNE paid products |
|---|---|
| Show information | Analyze information |
| Calculate lots | Manage risk automatically |
| Display volatility | Interpret market regimes |
| Export trades | Professional Trading Journal |
| Display prices | Detect structures & opportunities |
| Individual utilities | Integrated ecosystems |

Design rules for every product in this repo:

1. Native MQL5, no DLLs, no web requests, no external dependencies.
2. Read-only by default: no order sending, no position modification.
3. Shared visual framework (`Include/QNE/QNEPanel.mqh`): dark panels with cyan accent, consistent controls.
4. Fail safe with insufficient data: tools show `n/a` instead of crashing or printing garbage.
5. Explicit limitations in every product description.

## Repository structure

```text
Free-MQL5/
|-- README.md
|-- LICENSE
|-- docs/
|   |-- BUILD.md          How to compile to EX5 in MetaEditor
|   |-- PRODUCTS.md       One-page spec sheet for all 30 tools
|   `-- ROADMAP-200.md    Idea bank and rules to reach 200 free tools
|-- Include/QNE/
|   `-- QNEPanel.mqh      Shared panel framework (dark UI, buttons, labels)
|-- Indicators/QNE/       Chart-window tools (indicators)
`-- Experts/QNE/          Read-only account & data utilities (EAs, no trading)
```

## The 30 tools

### Essentials (01-09)

| # | Product | Type | Function |
|---|---|---|---|
| 01 | QNE Position Size Calculator | EA (read-only) | Lot size from capital, risk % and stop distance |
| 02 | QNE Trading Session Clock | Indicator | Sydney / Tokyo / London / New York + server time |
| 03 | QNE Candle Countdown | Indicator | Time left until bar close |
| 04 | QNE Spread Monitor | Indicator | Current / average / maximum spread |
| 05 | QNE Risk Reward Calculator | Indicator | Risk, reward and R:R from chart prices |
| 06 | QNE Account Snapshot | EA (read-only) | Balance, equity, margin, exposure |
| 07 | QNE Price Alert Panel | EA (read-only) | Local price level alerts (Alert popup only) |
| 08 | QNE Pip Value Calculator | Indicator | Monetary value of pip / tick per symbol |
| 09 | QNE Margin Calculator | Indicator | Required margin for volume and price |

### Chart levels and market info (10-18)

| # | Product | Type | Function |
|---|---|---|---|
| 10 | QNE Previous High Low | Indicator | Previous day / week / month high & low levels |
| 11 | QNE Daily Open Line | Indicator | Daily open price line + distance |
| 12 | QNE Round Number Levels | Indicator | Psychological round-number grid |
| 13 | QNE Candle Size Meter | Indicator | Candle range, body and ATR ratio |
| 14 | QNE Bid Ask Lines | Indicator | Live bid / ask lines + spread tag |
| 15 | QNE ATR Display | Indicator | ATR per timeframe, in price and pips |
| 16 | QNE Daily Range Display | Indicator | Today's range vs previous day vs 20-day average |
| 17 | QNE Swap Rates Viewer | EA (read-only) | Swap long / short, nightly cost and triple-swap day |
| 18 | QNE Symbol Specifications | EA (read-only) | Contract size, lot limits, stop levels, margin per lot |

### Trade analysis and exports (19-20, 22, 28)

| # | Product | Type | Function |
|---|---|---|---|
| 19 | QNE Trade History Exporter | EA (read-only) | Export closed deals (7d/30d/1y) to CSV |
| 20 | QNE Floating P/L Calculator | EA (read-only) | Open positions: lots, floating P/L, average pips, margin |
| 22 | QNE Candle Data Export | EA (read-only) | Export OHLCV candles of the current timeframe to CSV |
| 28 | QNE MarketWatch Snapshot | EA (read-only) | Scans Market Watch and ranks symbols by spread |

### Workflow and chart care (21-30)

| # | Product | Type | Function |
|---|---|---|---|
| 21 | QNE Trading Checklist | EA (interactive, no trading) | 5-point pre-trade checklist with READY flag |
| 23 | QNE Chart Notes | EA (utility) | Persistent sticky notes on the chart |
| 24 | QNE Chart Theme Manager | EA (cosmetics) | One-click chart color themes (QNE Dark, Paper...) |
| 25 | QNE Timeframe Switch | EA (navigation) | Button row to switch timeframes |
| 26 | QNE Symbol Favorites | EA (navigation) | Button grid to switch favorite symbols |
| 27 | QNE Connection Monitor | EA (read-only) | Connection, ping, AutoTrading flag, drop counter |
| 29 | QNE Object Manager | EA (chart care) | Counts chart objects by type and bulk-cleans drawings |
| 30 | QNE Chart Screenshot | EA (utility) | One-click PNG screenshots saved to MQL5/Files |

See `docs/PRODUCTS.md` for the tool specs and `docs/ROADMAP-200.md` for the plan to expand this library to 200 free tools.

## Installation

1. Open MetaTrader 5.
2. `File > Open Data Folder`.
3. Copy the folders:
   - `Include/QNE/` into `MQL5/Include/QNE/`
   - `Indicators/QNE/` into `MQL5/Indicators/QNE/`
   - `Experts/QNE/` into `MQL5/Experts/QNE/`
4. Restart MetaEditor (or press refresh), open each tool and compile (`F7`).
5. In MT5 enable **Algo Trading** only if the tool is an EA; all QNE free tools are read-only and never trade.

## Building the EX5 files

EX5 binaries can only be produced by the MetaEditor compiler (Windows). See `docs/BUILD.md` for the exact steps. Every source file in this repo targets a clean compile: **0 errors, 0 warnings**.

## Commercial rules respected by this repo

- No near-identical variants of the same tool.
- No artificial limitations (no trial, no time bomb, no feature lock).
- No profitability promises: tools show context, not signals.
- No review incentives, no download manipulation.
- The premium QNE core (quantum engines, integrated dashboards, Market Arena intelligence) stays out of this repository.

Official MQL5 Market rules: https://www.mql5.com/en/market/rules

## License

Released under the MIT License. See `LICENSE`.

## Disclaimer

These tools provide informational and calculation context only. Nothing in this repository is trading advice, and no result or metric shown by any tool predicts future performance. Use at your own risk.

---

**QNE Free Tools Factory** - part of Quantum Forex Engine by BandB Corporation.
