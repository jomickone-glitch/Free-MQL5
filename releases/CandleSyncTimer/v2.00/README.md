# QNE Candle Sync Timer 2.00

A floating chart utility for MetaTrader 5. It shows the time left in the current candle and the expected close of every timeframe from M1 to MN1, so you can see when several candles close together.

* Floating widget: drag it, resize it, minimize, maximize, close (a small "QNE TMR" chip reopens it).
* Six tabs: 3D, Telemetry, Analysis, Replay, Events, Settings.
* Drawn in software with `CCanvas`: no DLL, no GPU, no DirectX, no web requests.
* Position, size, tab and camera are remembered per chart.
* English and Spanish.

It is a time utility. It gives no trading signals, places no orders and promises no results.

## Build
Put the four files of `source/` in the same folder (for example `MQL5/Indicators/QNE/`), open `QNE_CandleCountdown.mq5` in MetaEditor and compile. Expected: 0 errors, 0 warnings.

## Screenshots
The images in `screenshots/` were taken from a review build with a **simulated server clock** on `BTCUSD.q H1` in an offline terminal. They show the real interface; the countdown values are not live data.

## Verified / not verified
* Verified: compiles with 0 errors / 0 warnings; time logic tests (see `tests/`); all six tabs, drag, resize, minimize, maximize, close/reopen, Replay and "Reset all" with real mouse input in an isolated terminal; settings persist across a terminal restart.
* Not verified: behaviour with a live broker clock, alerts, several instances at once, reconnection, other symbols and timeframes.

License: MIT (see `LICENSE`).
