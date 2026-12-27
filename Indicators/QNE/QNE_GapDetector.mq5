//+------------------------------------------------------------------+
//|                  QNE_GapDetector.mq5                             |
//|              QNE Free Tools Factory - Free tool #40              |
//|      Marks D1 open/close gaps and reports gap statistics.        |
//+------------------------------------------------------------------+
#property copyright   "QNE Free Tools Factory"
#property link        "https://github.com/jomickone-glitch/Free-MQL5"
#property version     "1.00"
#property description "Gap detector: marks D1 open/close gaps above a pip threshold."
#property description "Read-only tool: never sends orders."
#property indicator_chart_window

#include <QNE/QNEPanel.mqh>

input double InpMinGapPips = 10.0; // Minimum gap to mark (pips)
input int    InpDaysBack   = 20;   // D1 bars to scan
input int    InpX          = 10;   // Panel X offset
input int    InpY          = 30;   // Panel Y offset

const string UID = "QNE_GPD_";

//--- state
datetime g_lastD1Bar = 0;

//+------------------------------------------------------------------+
//| Panel layout                                                      |
//+------------------------------------------------------------------+
void BuildPanel()
  {
   int x = InpX, y = InpY, w = 230;
   QNEHeader(UID, x, y, w, "GAP DETECTOR", "GAPS");
   QNERect(UID, "_body", x, y + 30, w, 134, QNE_PANEL, QNE_BORDER);

   int lx = x + 12, vx = x + 120, r = y + 42;
   QNELabel(UID, "t_big", lx, r,      "Largest gap", QNE_MUTED);
   QNELabel(UID, "v_big", vx, r,      "n/a",         QNE_YELLOW, 12);
   QNELabel(UID, "t_avg", lx, r + 26, "Average gap", QNE_MUTED);
   QNELabel(UID, "v_avg", vx, r + 26, "n/a");
   QNELabel(UID, "t_cnt", lx, r + 52, "Gaps >= min", QNE_MUTED);
   QNELabel(UID, "v_cnt", vx, r + 52, "0");
   QNELabel(UID, "t_lst", lx, r + 78, "Last gap",    QNE_MUTED);
   QNELabel(UID, "v_lst", vx, r + 78, "n/a");
   QNELabel(UID, "t_st",  lx, r + 104,"Status",      QNE_MUTED);
   QNELabel(UID, "v_st",  vx, r + 104,"n/a",         QNE_TEXT);
   QNERedraw();
  }
//+------------------------------------------------------------------+
//| Mark one gap with a rectangle between the two prices + label      |
//+------------------------------------------------------------------+
void MarkGap(const datetime t, const double pFrom, const double pTo,
             const bool gapUp, const double gapPips)
  {
   int sec = PeriodSeconds(PERIOD_D1);
   if(sec <= 0)
      sec = 86400;
   datetime t1 = t;
   datetime t2 = t + (datetime)sec;
   color    col = (gapUp ? QNE_GREEN : QNE_RED);

   string nm = QNEName(UID, "gap_" + IntegerToString((long)t));
   ObjectCreate(0, nm, OBJ_RECTANGLE, 0, t1, pFrom, t2, pTo);
   ObjectSetInteger(0, nm, OBJPROP_COLOR, col);
   ObjectSetInteger(0, nm, OBJPROP_STYLE, STYLE_DOT);
   ObjectSetInteger(0, nm, OBJPROP_FILL, false);
   ObjectSetInteger(0, nm, OBJPROP_BACK, true);
   ObjectSetInteger(0, nm, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, nm, OBJPROP_HIDDEN, true);

   string lb = QNEName(UID, "glbl_" + IntegerToString((long)t));
   ObjectCreate(0, lb, OBJ_TEXT, 0, t1, (pFrom + pTo) / 2.0);
   ObjectSetString(0, lb, OBJPROP_TEXT, "GAP " + DoubleToString(gapPips, 1) + "p");
   ObjectSetString(0, lb, OBJPROP_FONT, QNE_FONT);
   ObjectSetInteger(0, lb, OBJPROP_FONTSIZE, 8);
   ObjectSetInteger(0, lb, OBJPROP_COLOR, col);
   ObjectSetInteger(0, lb, OBJPROP_ANCHOR, ANCHOR_LEFT);
   ObjectSetInteger(0, lb, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, lb, OBJPROP_HIDDEN, true);
  }
//+------------------------------------------------------------------+
//| Scan D1 history for gaps and refresh panel + marks                |
//+------------------------------------------------------------------+
void ScanGaps()
  {
   QNEPrefixDelete(UID); // wipe old marks + panel before rescan
   BuildPanel();

   int need = InpDaysBack + 1;
   MqlRates rates[];
   int copied = CopyRates(_Symbol, PERIOD_D1, 0, need, rates);
   if(copied < 2)
     {
      QNESetText(UID, "v_st", "NO D1 DATA", QNE_RED);
      QNESetText(UID, "v_big", "n/a", QNE_MUTED);
      QNESetText(UID, "v_avg", "n/a", QNE_MUTED);
      QNESetText(UID, "v_lst", "n/a", QNE_MUTED);
      QNERedraw();
      return;
     }
   ArraySetAsSeries(rates, true);

   double pip = QNEPipSize();
   if(pip <= 0.0)
     {
      QNESetText(UID, "v_st", "BAD PIP SIZE", QNE_RED);
      QNERedraw();
      return;
     }

   double biggest = 0.0, sum = 0.0, lastGap = 0.0;
   int    counted = 0, above = 0;
   bool   lastUp  = true;

   //--- i from copied-2 down to 0: gap of bar i vs close of bar i+1
   for(int i = copied - 2; i >= 0; i--)
     {
      double gapPts = MathAbs(rates[i].open - rates[i + 1].close);
      double gapPips = gapPts / pip;
      sum += gapPips;
      counted++;
      if(gapPips > biggest)
         biggest = gapPips;
      lastGap = gapPips;
      lastUp  = (rates[i].open > rates[i + 1].close);
      if(gapPips >= InpMinGapPips)
        {
         above++;
         MarkGap(rates[i].time, rates[i + 1].close, rates[i].open,
                 lastUp, gapPips);
        }
     }

   double avgGap = (counted > 0 ? sum / counted : 0.0);

   QNESetText(UID, "v_big", DoubleToString(biggest, 1) + "p", QNE_YELLOW);
   QNESetText(UID, "v_avg", DoubleToString(avgGap, 1) + "p");
   QNESetText(UID, "v_cnt", IntegerToString(above) + " / " + IntegerToString(counted));
   QNESetText(UID, "v_lst", DoubleToString(lastGap, 1) + "p",
              (lastUp ? QNE_GREEN : QNE_RED));
   QNESetText(UID, "v_st", "READY", QNE_GREEN);
   QNERedraw();
  }
//+------------------------------------------------------------------+
int OnInit()
  {
   EventSetTimer(1);
   BuildPanel();
   g_lastD1Bar = 0; // force first scan in OnTimer when history is ready
   return(INIT_SUCCEEDED);
  }
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   EventKillTimer();
   QNEPrefixDelete(UID);
   ChartRedraw();
  }
//+------------------------------------------------------------------+
void OnTimer()
  {
   //--- rescan when a new D1 bar appears (or on the first ready moment)
   datetime cur = iTime(_Symbol, PERIOD_D1, 0);
   if(cur <= 0)
      return;
   if(cur != g_lastD1Bar)
     {
      g_lastD1Bar = cur;
      ScanGaps();
     }
  }
//+------------------------------------------------------------------+
int OnCalculate(const int rates_total, const int prev_calculated,
                const datetime &time[], const double &open[],
                const double &high[], const double &low[],
                const double &close[], const long &tick_volume[],
                const long &volume[], const int &spread[])
  {
   if(rates_total <= 0)
      return(rates_total);
   return(rates_total);
  }
//+------------------------------------------------------------------+
