# QNE Free Tools Factory

**Free, professional MQL5 tools for MetaTrader 5** - part of the Quantum Forex Engine (QNE) product family.

A collection of 30 lightweight, read-first utilities that solve everyday trading problems: sizing, sessions, spreads, levels, exports and chart utilities. Every tool is **permanently free**, has **no expiration**, **no external licenses**, **no intrusive advertising** and **never opens, closes or modifies trades**.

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
|   `-- PRODUCTS.md       One-page spec sheet for all 30 tools
|-- Include/QNE/
|   `-- QNEPanel.mqh      Shared panel framework (dark UI, buttons, labels)
|-- Indicators/QNE/       Chart-window tools (indicators)
`-- Experts/QNE/          Read-only account & data utilities (EAs, no trading)
```

## The 30 tools

### Week 1 - Essentials

| Day | Product | Type | Function |
|---|---|---|---|
| 01 | QNE Position Size Calculator | EA (read-only) | Lot size from capital, risk % and stop distance |
| 02 | QNE Trading Session Clock | Indicator | Sydney / Tokyo / London / New York + server time |
| 03 | QNE Candle Countdown | Indicator | Time left until bar close, single & multi-timeframe |
| 04 | QNE Spread Monitor | Indicator | Current / average / maximum spread |
| 05 | QNE Risk Reward Calculator | Indicator | Risk, reward and R:R from draggable chart lines |
| 06 | QNE Account Snapshot | EA (read-only) | Balance, equity, margin, exposure |
| 07 | QNE Price Alert Panel | EA (read-only) | Local price level alerts (Alert popup only) |
| 08 | QNE Pip Value Calculator | Indicator | Monetary value of pip / tick per symbol |
| 09 | QNE Margin Calculator | Indicator | Required margin for volume and price |

### Week 2 - Chart basics

| Day | Product | Type | Function |
|---|---|---|---|
| 10 | QNE Previous High Low | Indicator | Previous day / week / month high & low levels |
| 11 | QNE Daily Open Line | Indicator | Daily open price line + distance |
| 12 | QNE Round Number Levels | Indicator | Psychological round-number grid |
| 13 | QNE Candle Size Meter | Indicator | Candle range, body and ATR ratio |
| 14 | QNE Bid Ask Lines | Indicator | Live bid / ask lines + spread tag |
| 15 | QNE ATR Display | Indicator | ATR per timeframe, in price and pips |
| 16 | QNE Daily Range Display | Indicator | Today's range vs average daily range |
| 17 | QNE Swap Rates Viewer | Indicator | Swap long / short and rollover cost |
| 18 | QNE Symbol Specifications | Indicator | Tick size, tick value, volume limits, margin, stops level |
| 19 | QNE Profit Loss Calculator | Indicator | Simulated P/L for lots and pips |

### Week 3 - Market info

| Day | Product | Type | Function |
|---|---|---|---|
| 20 | QNE ATR Volatility Meter | Indicator | ATR-based relative volatility meter |
| 21 | QNE Connection Monitor | Indicator | Connection, ping and quote age status |

### Week 4 - Data, exports and workflow

| Day | Product | Type | Function |
|---|---|---|---|
| 22 | QNE Trade History Exporter | EA (read-only) | Export deal history to CSV |
| 23 | QNE Candle Data Exporter | EA (read-only) | Export OHLCV bars to CSV |
| 24 | QNE Trading Checklist | EA (read-only) | Personal pre-trade checklist panel |
| 25 | QNE Chart Screenshot Tool | Indicator | One-click PNG screenshots of the chart |
| 26 | QNE Chart Notes | Indicator | Persistent text notes on the chart |
| 27 | QNE Chart Theme Manager | Indicator | One-click chart color themes |
| 28 | QNE Multi-Chart Synchronizer | EA (read-only) | Apply a timeframe to all open charts |
| 29 | QNE Timeframe Quick Switch | EA (read-only) | Button row to switch timeframes |
| 30 | QNE Symbol Quick Switch | EA (read-only) | Button row for favorite symbols |

See `docs/PRODUCTS.md` for the full specification of every tool (inputs, math, limitations).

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
