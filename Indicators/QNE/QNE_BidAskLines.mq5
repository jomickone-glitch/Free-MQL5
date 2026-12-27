//+------------------------------------------------------------------+
//|                                        QNE_BidAskLines.mq5     |
//|            QNE Free Tools Factory - Day 14                       |
//|  Live bid / ask lines with spread tag.                          |
//|  Read-only chart tool.                                          |
//+------------------------------------------------------------------+
#property copyright   "QNE Free Tools Factory"
#property link        "https://github.com/jomickone-glitch/Free-MQL5"
#property version     "1.00"
#property description "Bid / ask horizontal lines plus live spread."
#property description "Read-only tool: never sends orders."
#property indicator_chart_window

#include <QNE/QNEPanel.mqh>

input color InpBidColor = clrLime;   // Bid line color
input color InpAskColor = clrRed;    // Ask line color
input int    InpX       = 10;        // Panel X offset
input int    InpY       = 30;        // Panel Y offset

const string UID    = "QNE_BAL_";
const string LN_BID = "QNE_BAL_BID";
const string LN_ASK = "QNE_BAL_ASK";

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
   ObjectDelete(0, LN_BID);
   ObjectDelete(0, LN_ASK);
   ChartRedraw();
  }
//+------------------------------------------------------------------+
void MoveLine(const string name, const double price, const color clr)
  {
   if(price <= 0.0)
      return;
   if(ObjectFind(0, name) < 0)
      ObjectCreate(0, name, OBJ_HLINE, 0, 0, price);
   ObjectSetDouble(0, name, OBJPROP_PRICE, price);
   ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
   ObjectSetInteger(0, name, OBJPROP_STYLE, STYLE_DOT);
   ObjectSetInteger(0, name, OBJPROP_WIDTH, 1);
   ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, name, OBJPROP_BACK, true);
   ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
  }
//+------------------------------------------------------------------+
void BuildPanel()
  {
   int x = InpX, y = InpY, w = 240;
   QNEHeader(UID, x, y, w, "BID / ASK", "DAY 14 / FREE");
   QNERect(UID, "_body", x, y + 30, w, 110, QNE_PANEL, QNE_BORDER);

   int lx = x + 12, vx = x + 120, r = y + 42;
   QNELabel(UID, "t0", lx, r,      "Bid",    QNE_MUTED);
   QNELabel(UID, "v0", vx, r,      "n/a",    InpBidColor);
   QNELabel(UID, "t1", lx, r + 22, "Ask",    QNE_MUTED);
   QNELabel(UID, "v1", vx, r + 22, "n/a",    InpAskColor);
   QNELabel(UID, "t2", lx, r + 44, "Spread", QNE_MUTED);
   QNELabel(UID, "v2", vx, r + 44, "n/a",    QNE_ACCENT, 12);
   QNELabel(UID, "t3", lx, r + 66, "Mid",    QNE_MUTED);
   QNELabel(UID, "v3", vx, r + 66, "n/a");
   QNERedraw();
  }
//+------------------------------------------------------------------+
void Update()
  {
   MqlTick tick;
   if(!SymbolInfoTick(_Symbol, tick))
      return;

   int dg = (int)SymbolInfoInteger(_Symbol, SYMBOL_DIGITS);
   MoveLine(LN_BID, tick.bid, InpBidColor);
   MoveLine(LN_ASK, tick.ask, InpAskColor);

   double sprPips = QNEPipSize() > 0.0 ? (tick.ask - tick.bid) / QNEPipSize() : 0.0;
   QNESetText(UID, "v0", DoubleToString(tick.bid, dg));
   QNESetText(UID, "v1", DoubleToString(tick.ask, dg));
   QNESetText(UID, "v2", DoubleToString(sprPips, 1) + " pips",
              sprPips > 3.0 ? QNE_YELLOW : QNE_ACCENT);
   QNESetText(UID, "v3", DoubleToString((tick.bid + tick.ask) / 2.0, dg));
   QNERedraw();
  }
//+------------------------------------------------------------------+
void OnTimer() { Update(); }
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
