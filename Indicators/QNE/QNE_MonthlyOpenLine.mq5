//+------------------------------------------------------------------+
//|                  QNE_MonthlyOpenLine.mq5                         |
//|              QNE Free Tools Factory - Free tool #36              |
//|       Monthly open price line with live pip distance label.      |
//|  Complements QNE Daily Open Line (daily) - this one is monthly.  |
//+------------------------------------------------------------------+
#property copyright   "QNE Free Tools Factory"
#property link        "https://github.com/jomickone-glitch/Free-MQL5"
#property version     "1.00"
#property description "Monthly open line: dotted cyan line at the current month open."
#property description "Read-only tool: never sends orders."
#property indicator_chart_window

#include <QNE/QNEPanel.mqh>

input bool InpShowPips       = true; // Show distance in pips
input int  InpLineExtendBars = 60;   // Label offset: bars to the right
input int  InpX              = 10;   // Panel X offset
input int  InpY              = 30;   // Panel Y offset

const string UID = "QNE_MOL_";

//--- state
bool g_lineReady = false;

//+------------------------------------------------------------------+
//| Remove the line and the chart label                               |
//+------------------------------------------------------------------+
void RemoveDrawing()
  {
   ObjectDelete(0, QNEName(UID, "mline"));
   ObjectDelete(0, QNEName(UID, "mlbl"));
   g_lineReady = false;
  }
//+------------------------------------------------------------------+
//| Draw or refresh the monthly open line and right-side label        |
//+------------------------------------------------------------------+
void DrawMonthLine(const double mopen, const datetime mstart)
  {
   datetime lastBar = (datetime)SeriesInfoInteger(_Symbol, PERIOD_CURRENT, SERIES_LASTBAR_DATE);
   if(lastBar <= 0)
      lastBar = TimeCurrent();
   int    sec = PeriodSeconds(PERIOD_CURRENT);
   if(sec <= 0)
      sec = 60;
   datetime tend = lastBar + (datetime)(InpLineExtendBars * sec);

   //--- dotted trend line across the monthly open price
   string ln = QNEName(UID, "mline");
   if(ObjectFind(0, ln) < 0)
      ObjectCreate(0, ln, OBJ_TREND, 0, mstart, mopen, tend, mopen);
   ObjectMove(0, ln, 0, mstart, mopen);
   ObjectMove(0, ln, 1, tend, mopen);
   ObjectSetInteger(0, ln, OBJPROP_COLOR, QNE_ACCENT);
   ObjectSetInteger(0, ln, OBJPROP_STYLE, STYLE_DOT);
   ObjectSetInteger(0, ln, OBJPROP_WIDTH, 1);
   ObjectSetInteger(0, ln, OBJPROP_RAY_RIGHT, true);
   ObjectSetInteger(0, ln, OBJPROP_BACK, true);
   ObjectSetInteger(0, ln, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, ln, OBJPROP_HIDDEN, true);

   //--- price label to the right of the chart
   double pip = QNEPipSize();
   double bid = SymbolInfoDouble(_Symbol, SYMBOL_BID);
   string dist = "n/a";
   if(pip > 0.0 && bid > 0.0)
     {
      double pips = (bid - mopen) / pip;
      string sign = (pips >= 0.0 ? "+" : "");
      dist = sign + DoubleToString(pips, 1) + "p";
     }
   string txt = "MONTH " + DoubleToString(mopen, _Digits) + "  " + dist;

   string lb = QNEName(UID, "mlbl");
   if(ObjectFind(0, lb) < 0)
      ObjectCreate(0, lb, OBJ_TEXT, 0, tend, mopen);
   ObjectMove(0, lb, 0, tend, mopen);
   ObjectSetString(0, lb, OBJPROP_TEXT, txt);
   ObjectSetString(0, lb, OBJPROP_FONT, QNE_FONT);
   ObjectSetInteger(0, lb, OBJPROP_FONTSIZE, 9);
   ObjectSetInteger(0, lb, OBJPROP_COLOR, QNE_ACCENT);
   ObjectSetInteger(0, lb, OBJPROP_ANCHOR, ANCHOR_LEFT);
   ObjectSetInteger(0, lb, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, lb, OBJPROP_HIDDEN, true);
   ObjectSetInteger(0, lb, OBJPROP_BACK, false);

   g_lineReady = true;
  }
//+------------------------------------------------------------------+
//| Panel layout                                                      |
//+------------------------------------------------------------------+
void BuildPanel()
  {
   int x = InpX, y = InpY, w = 230;
   QNEHeader(UID, x, y, w, "MONTH OPEN", "MONTH");
   QNERect(UID, "_body", x, y + 30, w, 108, QNE_PANEL, QNE_BORDER);

   int lx = x + 12, vx = x + 120, r = y + 42;
   QNELabel(UID, "t_open", lx, r,      "Month open", QNE_MUTED);
   QNELabel(UID, "v_open", vx, r,      "n/a",        QNE_ACCENT, 12);
   QNELabel(UID, "t_dst",  lx, r + 26, "Distance",   QNE_MUTED);
   QNELabel(UID, "v_dst",  vx, r + 26, "n/a");
   QNELabel(UID, "t_mon",  lx, r + 52, "Month start",QNE_MUTED);
   QNELabel(UID, "v_mon",  vx, r + 52, "n/a");
   QNELabel(UID, "t_st",   lx, r + 78, "Status",     QNE_MUTED);
   QNELabel(UID, "v_st",   vx, r + 78, "n/a",        QNE_YELLOW);
   QNERedraw();
  }
//+------------------------------------------------------------------+
//| Update panel text and drawing                                     |
//+------------------------------------------------------------------+
void Update()
  {
   double   mopen = iOpen(_Symbol, PERIOD_MN1, 0);
   datetime mstart = iTime(_Symbol, PERIOD_MN1, 0);

   if(mopen <= 0.0 || mstart <= 0)
     {
      //--- MN1 history missing: show n/a and clear any old drawing
      if(g_lineReady)
        {
         RemoveDrawing();
         ChartRedraw();
        }
      QNESetText(UID, "v_open", "n/a", QNE_MUTED);
      QNESetText(UID, "v_dst",  "n/a", QNE_MUTED);
      QNESetText(UID, "v_mon",  "n/a", QNE_MUTED);
      QNESetText(UID, "v_st",   "NO MN1 DATA", QNE_RED);
      QNERedraw();
      return;
     }

   DrawMonthLine(mopen, mstart);

   double pip  = QNEPipSize();
   double bid  = SymbolInfoDouble(_Symbol, SYMBOL_BID);
   string dist = "n/a";
   color  dc   = QNE_TEXT;
   if(pip > 0.0 && bid > 0.0)
     {
      double pips = (bid - mopen) / pip;
      dist = (pips >= 0.0 ? "+" : "") + DoubleToString(pips, 1) + "p";
      dc   = (pips >= 0.0 ? QNE_GREEN : QNE_RED);
     }

   QNESetText(UID, "v_open", DoubleToString(mopen, _Digits), QNE_ACCENT);
   QNESetText(UID, "v_dst",  InpShowPips ? dist : "n/a", dc);
   QNESetText(UID, "v_mon",  TimeToString(mstart, TIME_DATE), QNE_TEXT);
   QNESetText(UID, "v_st",   "ACTIVE", QNE_GREEN);
   QNERedraw();
  }
//+------------------------------------------------------------------+
int OnInit()
  {
   EventSetTimer(1);
   BuildPanel();
   Update();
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
   Update();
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
   Update();
   return(rates_total);
  }
//+------------------------------------------------------------------+
