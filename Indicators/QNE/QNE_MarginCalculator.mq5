//+------------------------------------------------------------------+
//|                                    QNE_MarginCalculator.mq5     |
//|            QNE Free Tools Factory - Day 09                       |
//|  Required margin for a volume and price, buy or sell side.      |
//|  Read-only chart tool.                                          |
//+------------------------------------------------------------------+
#property copyright   "QNE Free Tools Factory"
#property link        "https://github.com/jomickone-glitch/Free-MQL5"
#property version     "1.00"
#property description "Required margin estimate for lots and price."
#property description "Read-only tool: never sends orders."
#property indicator_chart_window

#include <QNE/QNEPanel.mqh>

input double InpLots  = 0.10; // Lots
input double InpPrice = 0.0;  // Price (0 = current market)
input bool   InpIsBuy = true; // Side: true = buy, false = sell
input int    InpX     = 10;    // Panel X offset
input int    InpY     = 30;    // Panel Y offset

const string UID = "QNE_MGC_";

bool g_isBuy;
double g_lots;

//+------------------------------------------------------------------+
int OnInit()
  {
   g_isBuy = InpIsBuy;
   g_lots  = InpLots;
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
void OnTimer() { Update(); }
//+------------------------------------------------------------------+
void BuildPanel()
  {
   int x = InpX, y = InpY, w = 280;
   QNEHeader(UID, x, y, w, "MARGIN", "DAY 09 / FREE");
   QNERect(UID, "_body", x, y + 30, w, 220, QNE_PANEL, QNE_BORDER);

   int lx = x + 12, vx = x + 155, r = y + 42;
   QNELabel(UID, "t0", lx, r,      "Side",           QNE_MUTED);
   QNELabel(UID, "v0", vx, r,      "n/a");
   QNELabel(UID, "t1", lx, r + 20, "Lots",           QNE_MUTED);
   QNELabel(UID, "v1", vx, r + 20, "n/a");
   QNELabel(UID, "t2", lx, r + 40, "Price",          QNE_MUTED);
   QNELabel(UID, "v2", vx, r + 40, "n/a");
   QNELabel(UID, "t3", lx, r + 66, "MARGIN REQUIRED", QNE_ACCENT, 10);
   QNELabel(UID, "v3", vx, r + 64, "n/a",            QNE_ACCENT, 12);
   QNELabel(UID, "t4", lx, r + 92, "Free margin now", QNE_MUTED);
   QNELabel(UID, "v4", vx, r + 92, "n/a");
   QNELabel(UID, "t5", lx, r + 112,"Free margin after", QNE_MUTED);
   QNELabel(UID, "v5", vx, r + 112,"n/a");
   QNELabel(UID, "t6", lx, r + 132,"% of equity",    QNE_MUTED);
   QNELabel(UID, "v6", vx, r + 132,"n/a");
   QNELabel(UID, "t7", lx, r + 156,"Leverage",       QNE_MUTED);
   QNELabel(UID, "v7", vx, r + 156,"n/a");

   QNEButton(UID, "b_lm", x + 12,  r + 182, 64, 26, "LOT -");
   QNEButton(UID, "b_lp", x + 82,  r + 182, 64, 26, "LOT +");
   QNEButton(UID, "b_sd", x + 152, r + 182, 104, 26, "SIDE: BUY");
   QNERedraw();
  }
//+------------------------------------------------------------------+
void Update()
  {
   g_lots = QNEClampVolume(g_lots);

   double price = (InpPrice > 0.0) ? InpPrice :
                  SymbolInfoDouble(_Symbol, g_isBuy ? SYMBOL_ASK : SYMBOL_BID);
   double freeM = AccountInfoDouble(ACCOUNT_MARGIN_FREE);
   double eq    = AccountInfoDouble(ACCOUNT_EQUITY);
   string cur   = AccountInfoString(ACCOUNT_CURRENCY);

   double margin = 0.0;
   bool ok = false;
   if(g_lots > 0.0 && price > 0.0)
      ok = OrderCalcMargin(g_isBuy ? ORDER_TYPE_BUY : ORDER_TYPE_SELL,
                           _Symbol, g_lots, price, margin);

   QNESetText(UID, "v0", g_isBuy ? "BUY" : "SELL", g_isBuy ? QNE_GREEN : QNE_RED);
   QNESetText(UID, "v1", DoubleToString(g_lots, 2));
   QNESetText(UID, "v2", price > 0.0 ? DoubleToString(price,
              (int)SymbolInfoInteger(_Symbol, SYMBOL_DIGITS)) : "n/a");

   if(ok && margin > 0.0)
     {
      QNESetText(UID, "v3", DoubleToString(margin, 2) + " " + cur, QNE_ACCENT);
      QNESetText(UID, "v4", DoubleToString(freeM, 2) + " " + cur);
      QNESetText(UID, "v5", DoubleToString(freeM - margin, 2) + " " + cur,
                 (freeM - margin) < 0.0 ? QNE_RED : QNE_TEXT);
      QNESetText(UID, "v6", eq > 0.0 ? DoubleToString(margin / eq * 100.0, 1) + " %" : "n/a");
     }
   else
     {
      QNESetText(UID, "v3", "n/a", QNE_MUTED);
      QNESetText(UID, "v4", DoubleToString(freeM, 2) + " " + cur);
      QNESetText(UID, "v5", "n/a", QNE_MUTED);
      QNESetText(UID, "v6", "n/a", QNE_MUTED);
     }
   QNESetText(UID, "v7", "1 : " + IntegerToString((int)AccountInfoInteger(ACCOUNT_LEVERAGE)));
   QNESetText(UID, "b_sd", "SIDE: " + (g_isBuy ? "BUY" : "SELL"),
              g_isBuy ? QNE_GREEN : QNE_RED);
   QNERedraw();
  }
//+------------------------------------------------------------------+
void OnChartEvent(const int id, const long &lparam,
                  const double &dparam, const string &sparam)
  {
   if(QNEClicked(UID, "b_lm", id, sparam))
      { g_lots = MathMax(0.01, g_lots - 0.01); Update(); }
   else if(QNEClicked(UID, "b_lp", id, sparam))
      { g_lots = g_lots + 0.01; Update(); }
   else if(QNEClicked(UID, "b_sd", id, sparam))
      { g_isBuy = !g_isBuy; Update(); }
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
