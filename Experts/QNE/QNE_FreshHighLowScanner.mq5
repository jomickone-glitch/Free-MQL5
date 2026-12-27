//+------------------------------------------------------------------+
//|                                        QNE_FreshHighLowScanner.mq5|
//|                       Quantum Forex Engine - Free Tools Library   |
//| Tool 51 / 200 - Multi-symbol scanner: symbols making N-day highs   |
//|                        or N-day lows right now                     |
//| Rules: READ-ONLY. No OrderSend. No proprietary QNE math.           |
//+------------------------------------------------------------------+
#property copyright "Quantum Forex Engine - Free Line"
#property link      "https://github.com/jomickone-glitch/Free-MQL5"
#property version   "1.00"
#property description "Scans all Market Watch symbols and lists those making fresh N-day highs or lows."
#property description "Read-only panel. Alerts optional. MIT licensed."

#include <QNE\QNEPanel.mqh>

enum ENUM_FHL_MODE
  {
   FHL_MODE_BOTH = 0,   // Highs + Lows
   FHL_MODE_HIGH = 1,   // Highs only
   FHL_MODE_LOW  = 2    // Lows only
  };

input int             InpDays        = 20;      // Lookback (days)
input ENUM_FHL_MODE   InpMode        = FHL_MODE_BOTH; // What to scan
input bool            InpAlert       = false;   // Popup alert on new entry
input int             InpRefreshSec  = 30;      // Refresh interval (seconds)

CQNEPanel g_panel;
string    g_lastHit = "";
datetime  g_lastScan = 0;

//+------------------------------------------------------------------+
int OnInit()
  {
   if(InpDays < 1)
     {
      Print("QNE FreshHighLowScanner: lookback must be >= 1 day.");
      return(INIT_PARAMETERS_INCORRECT);
     }
   g_panel.Create("FHLScan", "Fresh High/Low Scanner", "", InpDays + "d");
   Scan();
   EventSetTimer(InpRefreshSec);
   return(INIT_SUCCEEDED);
  }
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   EventKillTimer();
   g_panel.Destroy();
  }
//+------------------------------------------------------------------+
void OnTimer()
  {
   Scan();
  }
//+------------------------------------------------------------------+
void Scan()
  {
   int total = SymbolsTotal(false);
   string highs = "";
   string lows  = "";
   int    nHigh = 0;
   int    nLow  = 0;

   for(int i = 0; i < total && !IsStopped(); i++)
     {
      string sym = SymbolName(i, false);
      if(sym == _Symbol)
         continue;
      if(!SymbolSelect(sym, true))
         continue;

      double hi = HighestCloseOrPrice(sym, true);
      double lo = HighestCloseOrPrice(sym, false);
      if(hi <= 0.0 || lo <= 0.0)
         continue;

      double bid = SymbolInfoDouble(sym, SYMBOL_BID);
      if(bid <= 0.0)
         continue;

      if((InpMode == FHL_MODE_BOTH || InpMode == FHL_MODE_HIGH) && bid >= hi)
        {
         highs += sym + "  @ " + DoubleToString(bid, (int)SymbolInfoInteger(sym, SYMBOL_DIGITS)) + "\n";
         nHigh++;
        }
      if((InpMode == FHL_MODE_BOTH || InpMode == FHL_MODE_LOW) && bid <= lo)
        {
         lows += sym + "  @ " + DoubleToString(bid, (int)SymbolInfoInteger(sym, SYMBOL_DIGITS)) + "\n";
         nLow++;
        }
     }

   string report = "Fresh " + (string)InpDays + "-day extremes";
   report += "\nNew highs: " + (string)nHigh;
   if(nHigh > 0)
      report += "\n" + highs;
   report += "\nNew lows: " + (string)nLow;
   if(nLow > 0)
      report += "\n" + lows;
   if(nHigh == 0 && nLow == 0)
      report += "\n(none right now)";
   report += "\nUpdated: " + TimeToString(TimeCurrent(), TIME_DATE|TIME_MINUTES);

   g_panel.SetInfo(report);

   string hit = (string)nHigh + "/" + (string)nLow;
   if(InpAlert && hit != g_lastHit && (nHigh > 0 || nLow > 0))
      Alert("QNE FreshHighLow: ", nHigh, " new highs, ", nLow, " new lows (", InpDays, "d)");
   g_lastHit = hit;
   g_lastScan = TimeCurrent();
  }
//+------------------------------------------------------------------+
//| Highest bid/close over the last N days for a symbol               |
//+------------------------------------------------------------------+
double HighestCloseOrPrice(const string sym, const bool wantHigh)
  {
   datetime from = TimeCurrent() - (datetime)InpDays * 86400;
   MqlRates rates[];
   int copied = CopyRates(sym, PERIOD_D1, from, TimeCurrent(), rates);
   if(copied <= 0)
      return(0.0);
   double v = wantHigh ? rates[0].high : rates[0].low;
   for(int i = 1; i < copied; i++)
     {
      if(wantHigh && rates[i].high > v)
         v = rates[i].high;
      if(!wantHigh && rates[i].low < v)
         v = rates[i].low;
     }
   return(v);
  }
//+------------------------------------------------------------------+
