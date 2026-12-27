//+------------------------------------------------------------------+
//|                                         QNE_MTFSignalBoard.mq5    |
//|                       Quantum Forex Engine - Free Tools Library   |
//| Tool 55 / 200 - Multi-timeframe trend board (MA slope per TF)      |
//| Rules: READ-ONLY. No OrderSend. No proprietary QNE math.           |
//+------------------------------------------------------------------+
#property copyright "Quantum Forex Engine - Free Line"
#property link      "https://github.com/jomickone-glitch/Free-MQL5"
#property version   "1.00"
#property description "Panel showing MA-based trend direction on 6 timeframes for the current symbol."
#property description "Read-only. Simple MA comparison only. MIT licensed."

#include <QNE\QNEPanel.mqh>

input int    InpFastMA   = 20;    // Fast MA period
input int    InpSlowMA   = 50;    // Slow MA period
input int    InpRefreshSec = 10;  // Refresh interval (seconds)
input bool   InpIncludeW1MN = true; // Include W1 and MN1 rows

CQNEPanel g_panel;
int       g_fastH[6];
int       g_slowH[6];
ENUM_TIMEFRAMES g_tfs[6] = {PERIOD_M15, PERIOD_H1, PERIOD_H4, PERIOD_D1, PERIOD_W1, PERIOD_MN1};
string    g_tfNames[6] = {"M15", "H1", "H4", "D1", "W1", "MN1"};
int       g_rows = 6;

//+------------------------------------------------------------------+
int OnInit()
  {
   if(InpFastMA >= InpSlowMA)
     {
      Print("QNE MTFSignalBoard: fast MA must be smaller than slow MA.");
      return(INIT_PARAMETERS_INCORRECT);
     }
   g_rows = InpIncludeW1MN ? 6 : 4;
   for(int i = 0; i < g_rows; i++)
     {
      g_fastH[i] = iMA(_Symbol, g_tfs[i], InpFastMA, 0, MODE_SMA, PRICE_CLOSE);
      g_slowH[i] = iMA(_Symbol, g_tfs[i], InpSlowMA, 0, MODE_SMA, PRICE_CLOSE);
      if(g_fastH[i] == INVALID_HANDLE || g_slowH[i] == INVALID_HANDLE)
        {
         Print("QNE MTFSignalBoard: MA handle failed for ", g_tfNames[i]);
         return(INIT_FAILED);
        }
     }
   g_panel.Create("MTFBoard", "MTF Trend Board", _Symbol, "");
   Update();
   EventSetTimer(InpRefreshSec);
   return(INIT_SUCCEEDED);
  }
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   EventKillTimer();
   for(int i = 0; i < g_rows; i++)
     {
      if(g_fastH[i] != INVALID_HANDLE)
         IndicatorRelease(g_fastH[i]);
      if(g_slowH[i] != INVALID_HANDLE)
         IndicatorRelease(g_slowH[i]);
     }
   g_panel.Destroy();
  }
//+------------------------------------------------------------------+
void OnTimer()
  {
   Update();
  }
//+------------------------------------------------------------------+
void Update()
  {
   string txt = "";
   int up = 0, down = 0, flat = 0;
   for(int i = 0; i < g_rows; i++)
     {
      double f[], s[];
      if(CopyBuffer(g_fastH[i], 0, 0, 2, f) < 2 || CopyBuffer(g_slowH[i], 0, 0, 2, s) < 2)
        {
         txt += g_tfNames[i] + "  ...\n";
         continue;
        }
      ArraySetAsSeries(f, true);
      ArraySetAsSeries(s, true);

      bool fastAbove = f[0] > s[0];
      bool fastRising = f[0] > f[1];
      string dir;
      if(fastAbove && fastRising)      { dir = "UP";    up++; }
      else if(!fastAbove && !fastRising) { dir = "DOWN"; down++; }
      else                             { dir = "FLAT";  flat++; }

      txt += g_tfNames[i] + "  " + dir;
      txt += "   f=" + DoubleToString(f[0], _Digits) + " s=" + DoubleToString(s[0], _Digits);
      txt += "\n";
     }
   txt += "\nSummary: UP " + (string)up + " / FLAT " + (string)flat + " / DOWN " + (string)down;
   txt += "\nUpdated: " + TimeToString(TimeCurrent(), TIME_DATE|TIME_MINUTES);
   g_panel.SetInfo(txt);
  }
//+------------------------------------------------------------------+
