//+------------------------------------------------------------------+
//|                                   QNE_PreviousHighLow.mq5       |
//|            QNE Free Tools Factory - Day 10                       |
//|  Previous day / week / month high and low levels.               |
//|  Read-only chart tool.                                          |
//+------------------------------------------------------------------+
#property copyright   "QNE Free Tools Factory"
#property link        "https://github.com/jomickone-glitch/Free-MQL5"
#property version     "1.00"
#property description "Previous day / week / month high and low lines."
#property description "Read-only tool: never sends orders."
#property indicator_chart_window

#include <QNE/QNEPanel.mqh>

input bool InpShowDay   = true; // Show previous day H/L
input bool InpShowWeek  = true; // Show previous week H/L
input bool InpShowMonth = true; // Show previous month H/L
input int  InpX         = 10;   // Panel X offset
input int  InpY         = 30;   // Panel Y offset

const string UID  = "QNE_PHL_";
const string LN_DH = "QNE_PHL_DAY_H";
const string LN_DL = "QNE_PHL_DAY_L";
const string LN_WH = "QNE_PHL_WEEK_H";
const string LN_WL = "QNE_PHL_WEEK_L";
const string LN_MH = "QNE_PHL_MONTH_H";
const string LN_ML = "QNE_PHL_MONTH_L";

//+------------------------------------------------------------------+
int OnInit()
  {
   EventSetTimer(1);
   BuildPanel();
   DrawLines();
   Update();
   return(INIT_SUCCEEDED);
  }
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   EventKillTimer();
   QNEPrefixDelete(UID);
   ObjectDelete(0, LN_DH);
   ObjectDelete(0, LN_DL);
   ObjectDelete(0, LN_WH);
   ObjectDelete(0, LN_WL);
   ObjectDelete(0, LN_MH);
   ObjectDelete(0, LN_ML);
   ChartRedraw();
  }
//+------------------------------------------------------------------+
void MakeLine(const string name, const double price, const color clr,
              const ENUM_LINE_STYLE style)
  {
   if(price <= 0.0)
      return;
   if(ObjectFind(0, name) < 0)
      ObjectCreate(0, name, OBJ_HLINE, 0, 0, price);
   ObjectSetDouble(0, name, OBJPROP_PRICE, price);
   ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
   ObjectSetInteger(0, name, OBJPROP_STYLE, style);
   ObjectSetInteger(0, name, OBJPROP_WIDTH, 1);
   ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, name, OBJPROP_BACK, true);
   ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
  }
//+------------------------------------------------------------------+
void DrawLines()
  {
   if(InpShowDay)
     {
      MakeLine(LN_DH, iHigh(_Symbol, PERIOD_D1, 1), QNE_ACCENT, STYLE_SOLID);
      MakeLine(LN_DL, iLow(_Symbol, PERIOD_D1, 1),  QNE_ACCENT, STYLE_SOLID);
     }
   if(InpShowWeek)
     {
      MakeLine(LN_WH, iHigh(_Symbol, PERIOD_W1, 1), QNE_YELLOW, STYLE_DASH);
      MakeLine(LN_WL, iLow(_Symbol, PERIOD_W1, 1),  QNE_YELLOW, STYLE_DASH);
     }
   if(InpShowMonth)
     {
      MakeLine(LN_MH, iHigh(_Symbol, PERIOD_MN1, 1), QNE_MUTED, STYLE_DOT);
      MakeLine(LN_ML, iLow(_Symbol, PERIOD_MN1, 1),  QNE_MUTED, STYLE_DOT);
     }
  }
//+------------------------------------------------------------------+
void BuildPanel()
  {
   int x = InpX, y = InpY, w = 280;
   QNEHeader(UID, x, y, w, "PREV HIGH / LOW", "DAY 10 / FREE");
   QNERect(UID, "_body", x, y + 30, w, 180, QNE_PANEL, QNE_BORDER);

   int lx = x + 12, vx = x + 130, dx = x + 215, r = y + 42;
   QNELabel(UID, "t0", lx, r,      "Day high",   QNE_MUTED);
   QNELabel(UID, "v0", vx, r,      "n/a");
   QNELabel(UID, "d0", dx, r,      "",           QNE_ACCENT);
   QNELabel(UID, "t1", lx, r + 20, "Day low",    QNE_MUTED);
   QNELabel(UID, "v1", vx, r + 20, "n/a");
   QNELabel(UID, "d1", dx, r + 20, "",           QNE_ACCENT);
   QNELabel(UID, "t2", lx, r + 44, "Week high",  QNE_MUTED);
   QNELabel(UID, "v2", vx, r + 44, "n/a", QNE_YELLOW);
   QNELabel(UID, "t3", lx, r + 64, "Week low",   QNE_MUTED);
   QNELabel(UID, "v3", vx, r + 64, "n/a", QNE_YELLOW);
   QNELabel(UID, "t4", lx, r + 88, "Month high", QNE_MUTED);
   QNELabel(UID, "v4", vx, r + 88, "n/a");
   QNELabel(UID, "t5", lx, r + 108,"Month low",  QNE_MUTED);
   QNELabel(UID, "v5", vx, r + 108,"n/a");
   QNERedraw();
  }
//+------------------------------------------------------------------+
double DistPips(const double price)
  {
   double bid = SymbolInfoDouble(_Symbol, SYMBOL_BID);
   if(bid <= 0.0 || price <= 0.0 || QNEPipSize() <= 0.0)
      return 0.0;
   return (bid - price) / QNEPipSize();
  }
//+------------------------------------------------------------------+
void Update()
  {
   int dg = (int)SymbolInfoInteger(_Symbol, SYMBOL_DIGITS);

   double dh = iHigh(_Symbol, PERIOD_D1, 1);
   double dl = iLow(_Symbol, PERIOD_D1, 1);
   QNESetText(UID, "v0", dh > 0.0 ? DoubleToString(dh, dg) : "n/a");
   QNESetText(UID, "d0", dh > 0.0 ? (DistPips(dh) >= 0.0 ? "+" : "") +
              DoubleToString(DistPips(dh), 1) + "p" : "");
   QNESetText(UID, "v1", dl > 0.0 ? DoubleToString(dl, dg) : "n/a");
   QNESetText(UID, "d1", dl > 0.0 ? (DistPips(dl) >= 0.0 ? "+" : "") +
              DoubleToString(DistPips(dl), 1) + "p" : "");

   double wh = iHigh(_Symbol, PERIOD_W1, 1);
   double wl = iLow(_Symbol, PERIOD_W1, 1);
   QNESetText(UID, "v2", wh > 0.0 ? DoubleToString(wh, dg) : "n/a", QNE_YELLOW);
   QNESetText(UID, "v3", wl > 0.0 ? DoubleToString(wl, dg) : "n/a", QNE_YELLOW);

   double mh = iHigh(_Symbol, PERIOD_MN1, 1);
   double ml = iLow(_Symbol, PERIOD_MN1, 1);
   QNESetText(UID, "v4", mh > 0.0 ? DoubleToString(mh, dg) : "n/a");
   QNESetText(UID, "v5", ml > 0.0 ? DoubleToString(ml, dg) : "n/a");
   QNERedraw();
  }
//+------------------------------------------------------------------+
void OnTimer()
  {
   DrawLines();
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
