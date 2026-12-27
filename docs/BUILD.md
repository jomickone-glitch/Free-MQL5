# Building the EX5 files

MQL5 EX5 binaries can only be produced by the **MetaEditor** compiler that ships with MetaTrader 5 (Windows). There is no official cross-platform compiler, so binaries are intentionally not committed to this repository: each user (and the QNE release process) compiles the sources locally.

## Steps

1. Install MetaTrader 5 and open it.
2. `File > Open Data Folder` -> navigate to `MQL5/`.
3. Copy the repository folders into it:

   ```text
   repo/Include/QNE      -> MQL5/Include/QNE
   repo/Indicators/QNE   -> MQL5/Indicators/QNE
   repo/Experts/QNE      -> MQL5/Experts/QNE
   ```

   Keep the exact paths: every tool includes the shared framework with
   `#include <QNE\QNEPanel.mqh>`, which resolves against `MQL5/Include/QNE/QNEPanel.mqh`.

4. Open **MetaEditor** (`F4` inside MT5).
5. Compile everything:

   - Select the `QNE` folder in the Navigator, right-click -> **Compile** (batch compile of all files in the folder), or open each `.mq5` and press `F7`.

6. Expected result per file:

   ```text
   0 errors, 0 warnings
   ```

   The `.ex5` file appears next to the source file.

7. Attach to a chart from the Navigator (`Indicators > QNE > ...` or `Expert Advisors > QNE > ...`).

## Notes

- EAs are read-only utilities. They never call trade functions. You do **not** need to allow auto-trading for them to work, but MT5 still shows them under Expert Advisors.
- All file outputs (CSV exports, screenshots) are written to `MQL5/Files/` as required by the MQL5 sandbox. No file leaves the terminal.
- If a tool shows `n/a`, the terminal simply does not have enough data yet (for example no closed bar on the requested timeframe). Wait for data or switch symbol/timeframe.
- Before publishing any tool on the MQL5 Market, review the official rules:
  https://www.mql5.com/en/market/rules
