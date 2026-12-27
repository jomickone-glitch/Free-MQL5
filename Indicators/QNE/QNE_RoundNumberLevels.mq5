//+------------------------------------------------------------------+
//|                                  QNE_RoundNumberLevels.mq5     |
//|            QNE Free Tools Factory - Day 12                       |
//|  Psychological round-number grid around current price.          |
//|  Read-only chart tool.                                          |
//+------------------------------------------------------------------+
#property copyright   "QNE Free Tools Factory"
#property link        "https://github.com/jomickone-glitch/Free-MQL5"
#property version     "1.00"
#property description "Round-number levels above and below price."
#property description "Read-only tool: never sends orders."
#property indicator_chart_window

#include <QNE/QNEPanel.mqh>

input double InpStepPips  = 0.0;  // Level step in pips (0 = auto)
input double InpRangePips = 300;  // Total grid range in pips
input int    InpX         = 10;   // Panel X offset
input int    InpY         = 30;   // Panel Y offset

const string UID = "QNE_RNL_";
const int    LINES = 7;         // 3 below, price level, 3 above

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
double StepPrice()
  {
   double pip = QNEPipSize();
   if(pip <= 0.0)
      return 0.0;
   if(InpStepPips > 0.0)
      return InpStepPips * pip;
   //--- auto: 50 pips on forex quotes, 100 points on others
   int d = (int)SymbolInfoInteger(_Symbol, SYMBOL_DIGITS);
   return (d == 3 || d == 5) ? 50.0 * pip : 100.0 * pip;
  }
//+------------------------------------------------------------------+
void BuildPanel()
  {
   int x = InpX, y = InpY, w = 250;
   QNEHeader(UID, x, y, w, "ROUND NUMBERS", "DAY 12 / FREE");
   QNERect(UID, "_body", x, y + 30, w, 130, QNE_PANEL, QNE_BORDER);

   int lx = x + 12, vx = x + 150, r = y + 42;
   QNELabel(UID, "t0", lx, r,      "Step used",       QNE_MUTED);
   QNELabel(UID, "v0", vx, r,      "n/a");
   QNELabel(UID, "t1", lx, r + 24, "Next above",      QNE_MUTED);
   QNELabel(UID, "v1", vx, r + 24, "n/a");
   QNELabel(UID, "t2", lx, r + 48, "Next below",      QNE_MUTED);
   QNELabel(UID, "v2", vx, r + 48, "n/a");
   QNELabel(UID, "t3", lx, r + 72, "Current price",   QNE_MUTED);
   QNELabel(UID, "v3", vx, r + 72, "n/a");
   QNERedraw();
  }
//+------------------------------------------------------------------+
void Update()
  {
   double step = StepPrice();
   double bid  = SymbolInfoDouble(_Symbol, SYMBOL_BID);
   if(step <= 0.0 || bid <= 0.0)
      return;

   int dg    = (int)SymbolInfoInteger(_Symbol, SYMBOL_DIGITS);
   double base = MathFloor(bid / step) * step;

   for(int i = 0; i < LINES; i++)
     {
      string nm = QNEName(UID, "ln" + IntegerToString(i));
      double price = base + (i - (LINES - 1) / 2) * step;
      bool major = (MathAbs(MathMod(price, step * 5.0)) < step * 0.01);

      if(ObjectFind(0, nm) < 0)
         ObjectCreate(0, nm, OBJ_HLINE, 0, 0, price);
      ObjectSetDouble(0, nm, OBJPROP_PRICE, price);
      ObjectSetInteger(0, nm, OBJPROP_COLOR, major ? QNE_ACCENT : QNE_BORDER);
      ObjectSetInteger(0, nm, OBJPROP_STYLE, major ? STYLE_SOLID : STYLE_DOT);
      ObjectSetInteger(0, nm, OBJPROP_WIDTH, major ? 1 : 1);
      ObjectSetInteger(0, nm, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, nm, OBJPROP_BACK, true);
      ObjectSetInteger(0, nm, OBJPROP_HIDDEN, true);
     }

   QNESetText(UID, "v0", DoubleToString(step / QNEPipSize(), 0) + " pips");
   QNESetText(UID, "v1", DoubleToString(base + step, dg));
   QNESetText(UID, "v2", DoubleToString(base, dg));
   QNESetText(UID, "v3", DoubleToString(bid, dg));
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
