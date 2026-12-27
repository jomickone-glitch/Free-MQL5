//+------------------------------------------------------------------+
//| Candle Sync Timer - logic tests with synthetic server clocks      |
//| Writes MQL5/Files/QNE_CST_TESTS.csv. Reads nothing from the market|
//+------------------------------------------------------------------+
#property script_show_inputs
#property strict
#include <QNE\QNECandleTimer.mqh>

int g_pass = 0, g_fail = 0, g_f = INVALID_HANDLE;

void Check(const string name, const string expected, const string actual)
  {
   bool ok = (expected == actual);
   if(ok) g_pass++; else g_fail++;
   FileWrite(g_f, name, expected, actual, ok ? "PASS" : "FAIL");
  }
string L(const long v) { return IntegerToString(v); }
datetime D(const string s) { return StringToTime(s); }

void OnStart()
  {
   g_f = FileOpen("QNE_CST_TESTS.csv", FILE_WRITE | FILE_CSV | FILE_ANSI, ';');
   FileWrite(g_f, "test", "expected", "actual", "result");
   CST_Calc c;
   //--- every timeframe: at open, mid-bar and one second before the close
   ENUM_TIMEFRAMES tfs[9] = {PERIOD_M1, PERIOD_M5, PERIOD_M15, PERIOD_M30, PERIOD_H1, PERIOD_H4, PERIOD_D1, PERIOD_W1, PERIOD_MN1};
   datetime opens[9];
   opens[0] = D("2026.12.28 10:07:00"); opens[1] = D("2026.12.28 10:05:00"); opens[2] = D("2026.12.28 10:00:00");
   opens[3] = D("2026.12.28 10:00:00"); opens[4] = D("2026.12.28 10:00:00"); opens[5] = D("2026.12.28 08:00:00");
   opens[6] = D("2026.12.28 00:00:00"); opens[7] = D("2026.12.27 00:00:00"); opens[8] = D("2026.12.01 00:00:00");
   for(int i = 0; i < 9; i++)
     {
      string tn = StringSubstr(EnumToString(tfs[i]), 7);
      datetime close = CST_BarClose(opens[i], tfs[i]);
      long dur = (long)(close - opens[i]);
      CST_Compute(opens[i], opens[i], tfs[i], c);
      Check(tn + " at open: remaining = duration", L(dur), L(c.remaining));
      Check(tn + " at open: progress 0", "0.00", DoubleToString(c.progress, 2));
      CST_Compute(opens[i] + dur / 2, opens[i], tfs[i], c);
      Check(tn + " mid-bar: progress 50", "50.00", DoubleToString(c.progress, 2));
      Check(tn + " mid-bar: elapsed+remaining = duration", L(dur), L(c.elapsed + c.remaining));
      CST_Compute(close - 1, opens[i], tfs[i], c);
      Check(tn + " last second: remaining 1", "1", L(c.remaining));
      CST_Compute(close, opens[i], tfs[i], c);
      Check(tn + " at close: remaining 0 and past_close", "0|true", L(c.remaining) + "|" + (c.past_close ? "true" : "false"));
      Check(tn + " at close: progress 100", "100.00", DoubleToString(c.progress, 2));
      CST_Compute(close + 7200, opens[i], tfs[i], c);
      Check(tn + " 2 h after close: remaining stays 0, progress 100", "0|100.00", L(c.remaining) + "|" + DoubleToString(c.progress, 2));
     }
   CST_Compute(D("2026.12.28 10:07:30"), D("2026.12.28 10:05:00"), PERIOD_M5, c);
   Check("known: M5 mid 150 s left", "150", L(c.remaining));
   //--- variable month length (MN1)
   string mo[8] = {"2026.01.01", "2026.02.01", "2028.02.01", "2026.04.01", "2026.12.01", "2026.07.01", "2100.02.01", "2000.02.01"};
   long   md[8] = {31, 28, 29, 30, 31, 31, 28, 29};
   for(int i = 0; i < 8; i++)
     {
      CST_Compute(D(mo[i] + " 00:00:00"), D(mo[i] + " 00:00:00"), PERIOD_MN1, c);
      Check("MN1 length " + mo[i], L(md[i] * 86400), L(c.duration));
     }
   Check("MN1 Dec -> Jan rollover", "2027.01.01 00:00:00", TimeToString(CST_BarClose(D("2026.12.01 00:00:00"), PERIOD_MN1), TIME_DATE | TIME_SECONDS));
   //--- clock earlier than the open of the bar (skew), unknown open, no clock
   CST_Compute(D("2026.12.28 09:59:00"), D("2026.12.28 10:00:00"), PERIOD_H1, c);
   Check("skew: flag set, progress 0, remaining <= duration", "true|0.00|true", (c.skew ? "true" : "false") + "|" + DoubleToString(c.progress, 2) + "|" + (c.remaining <= c.duration ? "true" : "false"));
   CST_Compute(D("2026.12.28 10:00:00"), 0, PERIOD_H1, c);
   Check("open = 0 -> not valid", "false", c.valid ? "true" : "false");
   CST_Compute(0, D("2026.12.28 10:00:00"), PERIOD_H1, c);
   Check("now = 0 -> not valid", "false", c.valid ? "true" : "false");
   //--- weekend: Friday D1/H1 bar, clock on Saturday
   CST_Compute(D("2026.12.26 12:00:00"), D("2026.12.25 21:00:00"), PERIOD_H1, c);
   Check("weekend: past close", "true", c.past_close ? "true" : "false");
   //--- progress monotonic over a whole H1 bar, every 7 seconds
   bool mono = true; double last = -1.0; datetime o = D("2026.12.28 10:00:00");
   for(datetime t = o; t <= o + 3600; t += 7)
     {
      CST_Compute(t, o, PERIOD_H1, c);
      if(c.progress < last || c.progress < 0 || c.progress > 100) mono = false;
      last = c.progress;
     }
   Check("H1: progress monotonic and bounded 0..100", "true", mono ? "true" : "false");
   //--- new bar restarts the timer
   CST_Compute(D("2026.12.28 10:59:59"), D("2026.12.28 10:00:00"), PERIOD_H1, c);
   long before = c.remaining;
   CST_Compute(D("2026.12.28 11:00:00"), D("2026.12.28 11:00:00"), PERIOD_H1, c);
   Check("new bar restarts: 1 s then 3600 s", "1|3600", L(before) + "|" + L(c.remaining));
   //--- text format
   Check("fmt 59 s", "00:59", CST_FormatLeft(59));
   Check("fmt 3600 s", "1:00:00", CST_FormatLeft(3600));
   Check("fmt 99:59:59", "99:59:59", CST_FormatLeft(359999));
   Check("fmt 100 h", "4d 04h", CST_FormatLeft(360000));
   Check("fmt unknown", "--:--", CST_FormatLeft(-1));
   //--- state table
   CST_Compute(D("2026.12.28 10:30:00"), D("2026.12.28 10:00:00"), PERIOD_H1, c);
   Check("state live", "0", L(CST_State(true, c, 1)));
   Check("state live, session unknown", "0", L(CST_State(true, c, -1)));
   Check("state market closed inside bar", "3", L(CST_State(true, c, 0)));
   Check("state disconnected", "2", L(CST_State(false, c, 1)));
   CST_Compute(D("2026.12.28 11:05:00"), D("2026.12.28 10:00:00"), PERIOD_H1, c);
   Check("state wait for next bar (session open)", "4", L(CST_State(true, c, 1)));
   Check("state market closed after the last bar of the week", "3", L(CST_State(true, c, 0)));
   Check("state disconnected beats closed", "2", L(CST_State(false, c, 0)));
   CST_Compute(D("2026.12.28 10:00:00"), 0, PERIOD_H1, c);
   Check("state no data", "1", L(CST_State(true, c, 1)));
   CST_Compute(D("2026.12.28 09:00:00"), D("2026.12.28 10:00:00"), PERIOD_H1, c);
   Check("state clock skew", "5", L(CST_State(true, c, 1)));
   //--- session lookup on the symbols of this terminal (information only)
   string syms[] = {"EURUSD.q", "GBPUSD.q", "USDJPY.q", "XAUUSD.q", "BTCUSD.q", "ETHUSD.q", "NAS100S.q", "US30S.q"};
   for(int i = 0; i < ArraySize(syms); i++)
     {
      if(!SymbolSelect(syms[i], true)) { FileWrite(g_f, "session " + syms[i], "info", "symbol not available", "INFO"); continue; }
      FileWrite(g_f, "session " + syms[i], "info", "open=" + IntegerToString(CST_SessionOpen(syms[i], D("2026.12.28 10:00:00"))) + " sat=" + IntegerToString(CST_SessionOpen(syms[i], D("2026.12.26 12:00:00"))), "INFO");
     }
   FileWrite(g_f, "TOTAL", "pass=" + IntegerToString(g_pass), "fail=" + IntegerToString(g_fail), g_fail == 0 ? "PASS" : "FAIL");
   FileClose(g_f);
   Print("QNECST tests pass=", g_pass, " fail=", g_fail);
  }
