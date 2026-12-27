//+------------------------------------------------------------------+
//|                                     QNE_DailyOpenLine.mq5      |
//|            QNE Free Tools Factory - Day 11                       |
//|  Daily open price line with live distance.                      |
//|  Read-only chart tool.                                          |
//+------------------------------------------------------------------+
#property copyright   "QNE Free Tools Factory"
#property link        "https://github.com/jomickone-glitch/Free-MQL5"
#property version     "1.00"
#property description "Daily open line plus live distance in pips."
#property description "Read-only tool: never sends orders."
#property indicator_chart_window

#include <QNE/QNEPanel.mqh>

input int InpX = 10;  // Panel X offset
input int InpY = 30;  // Panel Y offset

const string UID     = "QNE_DOL_";
const string LN_OPEN = "QNE_DOL_LINE";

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
   ObjectDelete(0, LN_OPEN);
   ChartRedraw();
  }
//+------------------------------------------------------------------+
void BuildPanel()
  {
   int x = InpX, y = InpY, w = 260;
   QNEHeader(UID, x, y, w, "DAILY OPEN", "DAY 11 / FREE");
   QNERect(UID, "_body", x, y + 30, w, 130, QNE_PANEL, QNE_BORDER);

   int lx = x + 12, vx = x + 145, r = y + 42;
   QNELabel(UID, "t0", lx, r,      "Daily open",  QNE_MUTED);
   QNELabel(UID, "v0", vx, r,      "n/a");
   QNELabel(UID, "t1", lx, r + 24, "Current",     QNE_MUTED);
   QNELabel(UID, "v1", vx, r + 24, "n/a");
   QNELabel(UID, "t2", lx, r + 48, "Distance",    QNE_MUTED);
   QNELabel(UID, "v2", vx, r + 48, "n/a", QNE_ACCENT, 12);
   QNELabel(UID, "t3", lx, r + 72, "Position",    QNE_MUTED);
   QNELabel(UID, "v3", vx, r + 72, "n/a");
   QNERedraw();
  }
//+------------------------------------------------------------------+
void Update()
  {
   double open = iOpen(_Symbol, PERIOD_D1, 0);
   if(open > 0.0)
     {
      if(ObjectFind(0, LN_OPEN) < 0)
         ObjectCreate(0, LN_OPEN, OBJ_HLINE, 0, 0, open);
      ObjectSetDouble(0, LN_OPEN, OBJPROP_PRICE, open);
      ObjectSetInteger(0, LN_OPEN, OBJPROP_COLOR, QNE_ACCENT);
      ObjectSetInteger(0, LN_OPEN, OBJPROP_STYLE, STYLE_DASH);
      ObjectSetInteger(0, LN_OPEN, OBJPROP_WIDTH, 1);
      ObjectSetInteger(0, LN_OPEN, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, LN_OPEN, OBJPROP_BACK, true);
      ObjectSetInteger(0, LN_OPEN, OBJPROP_HIDDEN, true);
     }

   int dg    = (int)SymbolInfoInteger(_Symbol, SYMBOL_DIGITS);
   double bid = SymbolInfoDouble(_Symbol, SYMBOL_BID);

   QNESetText(UID, "v0", open > 0.0 ? DoubleToString(open, dg) : "n/a");
   QNESetText(UID, "v1", bid > 0.0 ? DoubleToString(bid, dg) : "n/a");

   if(open > 0.0 && bid > 0.0 && QNEPipSize() > 0.0)
     {
      double dist = (bid - open) / QNEPipSize();
      string s    = (dist >= 0.0 ? "+" : "") + DoubleToString(dist, 1) + " pips";
      QNESetText(UID, "v2", s, dist >= 0.0 ? QNE_GREEN : QNE_RED);
      QNESetText(UID, "v3", dist >= 0.0 ? "ABOVE open" : "BELOW open",
                 dist >= 0.0 ? QNE_GREEN : QNE_RED);
     }
   else
      QNESetText(UID, "v2", "n/a", QNE_MUTED);
   QNERedraw();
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
   return(rates_total);
  }
//+------------------------------------------------------------------+
