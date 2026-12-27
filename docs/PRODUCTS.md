# QNE Free Tools - Product specification sheet

All tools share the visual framework `Include/QNE/QNEPanel.mqh` (dark background, cyan accent, Calibri). Indicators render in the chart window. EA tools are read-only and never send orders.

| # | Product | Type | Core calculation / behavior | Key inputs | Limitations |
|---|---|---|---|---|---|
| 1 | QNE Position Size Calculator | EA | `lots = (equity * risk%) / (stop_points * point_value_per_lot)`, clamped to volume step/min/max. Shows risk money, margin for the calculated lots and pip value. | Risk %, stop loss points, max lots | Calculation only; does not place orders; margin shown is the broker estimate |
| 2 | QNE Trading Session Clock | Indicator | Server time + UTC-based session windows (Sydney, Tokyo, London, New York) with manual GMT offsets per session; shows open/closed status per session. | Offsets per session, open/close hours (UTC) | DST must be adjusted manually; sessions are calendar windows, not liquidity guarantees |
| 3 | QNE Candle Countdown | Indicator | `remaining = PeriodSeconds(tf) - (TimeCurrent() - bar_open_time(tf))` for current TF (big) plus M1..D1 rows. | Show multi-TF list on/off | Countdown is server-clock based; a new bar may arrive slightly later |
| 4 | QNE Spread Monitor | Indicator | Current spread in points and pips; running average and session maximum sampled on every tick. | Pips vs points display, sample reset button | Average resets when the indicator reloads; not a statistical study |
| 5 | QNE Risk Reward Calculator | Indicator | Three horizontal lines (entry, SL, TP) the user drags; computes risk pips, reward pips and R:R; shows money risk/reward for a given lot size. | Lot size, line colors | Lines are manual; the tool never moves orders |
| 6 | QNE Account Snapshot | EA | Reads balance, equity, floating P/L, margin, free margin, margin level, leverage, open buy/sell exposure and position count. | Refresh seconds | Read-only; nothing is calculated about performance |
| 7 | QNE Price Alert Panel | EA | Adds alerts at current bid or a typed distance; fires `Alert()` once per level when price crosses it. | Max alerts, sound on/off | Local only: alerts vanish when the terminal closes; no push/email |
| 8 | QNE Pip Value Calculator | Indicator | `pip_value_per_lot = tick_value * (pip_size / tick_size)` for 1.00, 0.10 and 0.01 lots, in account currency. | Lots presets | Uses broker tick value; symbol must be selected in Market Watch |
| 9 | QNE Margin Calculator | Indicator | `OrderCalcMargin` for buy/sell at current or custom price; shows margin, leverage and free margin after margin. | Lots, price (0 = market), side toggle | Broker estimate only; real margin may vary |
| 10 | QNE Previous High Low | Indicator | Draws previous day, week and month high/low from D1/W1/MN1 bar 1, with distance labels. | Which periods to show, line style | Requires history of each timeframe |
| 11 | QNE Daily Open Line | Indicator | Daily open price (`iOpen(D1,0)`), line + label with distance in pips. | Color, show pips | One symbol per chart |
| 12 | QNE Round Number Levels | Indicator | Grid of round levels around price at a configurable step; major levels (big figure) highlighted. | Step, range in pips | Step must fit the symbol digits |
| 13 | QNE Candle Size Meter | Indicator | Last candle range and body in pips, plus range / ATR(14) ratio. | ATR period, threshold colors | Simple descriptive metric |
| 14 | QNE Bid Ask Lines | Indicator | Two horizontal lines pinned to live bid and ask + spread tag. | Colors, show spread | Lines follow ticks; useless on charts without quotes |
| 15 | QNE ATR Display | Indicator | ATR(14) for M5, M15, H1, H4, D1 in price and pips. | ATR period | Needs history for each timeframe |
| 16 | QNE Daily Range Display | Indicator | Today's high-low range vs average of the last N daily ranges (ADR). | ADR days | ADR is descriptive, not predictive |
| 17 | QNE Swap Rates Viewer | Indicator | Broker swap long/short per lot, swap mode, 3-day swap flag, projected swap cost for X lots and days. | Lots, days | Swap projection ignores the broker 3-day rule unless the flag says otherwise |
| 18 | QNE Symbol Specifications | Indicator | Full symbol info: digits, point, tick size/value, volume min/step/max, margin initial/maintenance, stops level, trade mode. | None | Reflects broker configuration only |
| 19 | QNE Profit Loss Calculator | Indicator | Simulated P/L for a chosen lot size and pip distance, both directions. | Lots, pips | Simulation only |
| 20 | QNE ATR Volatility Meter | Indicator | Current ATR vs long-term ATR percentile-style ratio with a simple Low/Normal/High label. | Fast/slow ATR periods | Descriptive classification only |
| 21 | QNE Connection Monitor | Indicator | Terminal connected flag, last ping, quote age (server time since last tick). | Refresh rate | Ping comes from the terminal; quote age depends on the broker feed |
| 22 | QNE Trade History Exporter | EA | `HistorySelect` from a start date, writes every deal (ticket, time, symbol, type, volume, price, commission, swap, profit, comment) to `MQL5/Files/QNE_TradeHistory.csv`. | Start date, include today | Closed deals only; broker cost fields depend on broker data |
| 23 | QNE Candle Data Exporter | EA | Copies the last N bars of a timeframe and writes OHLC + tick volume + spread to `MQL5/Files/QNE_CandleData.csv`. | Timeframe, bar count | Limited by available history |
| 24 | QNE Trading Checklist | EA | Editable checklist items rendered as toggle buttons (done / pending), reset button. | Up to 10 items | State is local to the terminal and resets on reload |
| 25 | QNE Chart Screenshot Tool | Indicator | Buttons capture the visible chart to `MQL5/Files/QNE_Shots/*.png` (1280 and 1920 presets). | Width presets | Captures what the terminal renders; not watermark-safe |
| 26 | QNE Chart Notes | Indicator | Renders a multi-line text note in a chosen corner. | Note text, corner, color | Purely visual; notes are not persisted across reloads |
| 27 | QNE Chart Theme Manager | Indicator | Applies preset chart color themes (QNE Dark, Midnight, Paper, Terminal Green) with one click. | Theme list | Changes the chart colors of the current chart only |
| 28 | QNE Multi-Chart Synchronizer | EA | Buttons apply a timeframe (M5..H4) to all open charts via `ChartSetSymbolPeriod`. | Symbol per chart stays unchanged | Only timeframes are synced; heavy on many open charts |
| 29 | QNE Timeframe Quick Switch | EA | Row of buttons M1..MN1 that switch the current chart timeframe. | Button size | Standard chart switch, nothing custom |
| 30 | QNE Symbol Quick Switch | EA | Buttons for favorite symbols (comma-separated input) that switch the current chart symbol. | Favorite symbols list | Symbols must exist on the broker |
| 31 | QNE Volatility Scanner | EA | Ranks a user symbol list by today's D1 range in pips vs the 5-day average; rows colored hot/normal/quiet by ratio. | Symbol list, refresh seconds | Descriptive scanner; D1 history needed per symbol |
| 32 | QNE Session Overlap Timer | EA | Sydney/Tokyo/London/New York open-closed board from UTC hours; HH:MM:SS countdown to the next London-NY overlap. | Session UTC hours | DST adjusted manually; countdown based on TimeGMT |
| 33 | QNE Lot Converter | EA | `lots = equity * risk% / (pips * pip_value)` for four preset risk buttons (0.25-2%), clamped to volume step. | Stop pips | Calculation only; pip value from broker tick value |
| 34 | QNE Symbol Correlation Meter | EA | Pearson r of closes between the chart symbol and a second symbol over a 50/100/200 bar lookback. | Second symbol, lookback | Same-timeframe closes; both symbols must be quoted |
| 35 | QNE Pivot Points Panel | EA | Classic or Fibonacci daily pivots from the previous D1 bar with signed pip distance per level; nearest level highlighted. | Mode toggle | Panel only, does not draw levels; needs D1 history |
| 36 | QNE Monthly Open Line | Indicator | Dotted cyan line at the current month open (MN1 bar 0) with a live pip distance label. | Show pips | One symbol per chart; needs MN1 history |
| 37 | QNE Volume Profile Lite | Indicator | Tick-volume histogram over N bars split into M price buckets; POC bucket and dashed POC line highlighted. | Bars, buckets | Tick volume approximation; rebuilt on each new bar |
| 38 | QNE Candle Pattern Finder | Indicator | Marks engulfing (BU/BE), pin bars and dojis on closed bars with per-pattern counters. | Scan bars, wick ratio | Simple textbook patterns; markers only, not a strategy |
| 39 | QNE High Volume Alert | Indicator | Alert + arrow when a closed bar's tick volume exceeds X times the rolling average of the previous bars. | Avg bars, multiplier | Tick volume; one alert per bar |
| 40 | QNE Gap Detector | Indicator | Marks D1 open-vs-prior-close gaps above a pip threshold; largest/average/last gap statistics. | Min gap pips, days back | Weekend/session gaps on D1 only |
| 41 | QNE Spread History | Indicator | Samples spread per tick into 24 hourly buckets; shows hour and all-time avg/max; exports hour/avg/max/samples CSV. | None | Statistics only since load; resets on reload |
| 42 | QNE Trend Slope Meter | Indicator | SMA slope in pips per bar over N bars, ATR-normalized, with UP TREND / DOWN TREND / FLAT verdict. | MA period, slope bars | Descriptive trend metric |
| 43 | QNE Swing High Low | Indicator | Strength-N swing highs/lows drawn as dots with price labels; last swing range in pips. | Swings kept, strength | Rescans a 300-bar window on each new bar |
| 44 | QNE Currency Strength Lite | Indicator | D1 % change per currency from a USD-pair list; USD averaged from all pair legs; sorted strongest first. | Pair list, lookback | Lite model: one pair per currency, not the full 28-pair matrix |
| 45 | QNE Big Move Alert | Indicator | Alert + yellow star when a closed bar range >= X x ATR; hot-bar count inside a lookback window. | ATR period, multiplier | Live markers only, history not rescanned |
| 46 | QNE Trade Session Stats | EA | Per-session H1 bar count, average and max range from the last N days (UTC windows). | Session UTC hours, days back | H1 approximation; overlapping hours counted in both sessions |
| 47 | QNE History Equity Sketch | EA | Daily net P/L mini bar chart (profit+swap+commission) from closed deals; best/worst day and green-day count. | Days back | Closed deals only; manual REFRESH button |
| 48 | QNE Broker Time Mirror | EA | Server clock vs expected `TimeGMT + offset` clock every second; drift verdict SYNCED / MINOR DRIFT / SKEWED. | Broker GMT offset | Drift verdict depends on the offset input accuracy |
| 49 | QNE Risk Limits Panel | EA | Usage bars for open positions, total lots and daily loss (floating + realized) against user limits. | Limits | Monitoring only; blocks nothing |
| 50 | QNE Symbol Health Check | EA | Six read-only checks: trade mode, quotes, spread, stops level, freeze level, volume step sanity; PASS/WARN/FAIL rows. | Max spread pips | Reflects broker configuration at run time |

## Shared acceptance criteria (every tool)

1. Compiles in MetaEditor with 0 errors and 0 warnings.
2. No trade functions (`OrderSend`, `PositionModify`, etc.) anywhere.
3. Cleans up all its chart objects on removal (prefix-based delete).
4. Shows `n/a` gracefully when data is insufficient.
5. Works on any symbol: 2, 3, 4 and 5 digit quotes, forex, metals, indices, crypto.
6. No network access, no DLLs, no external files except optional CSV/PNG exports in `MQL5/Files/`.
