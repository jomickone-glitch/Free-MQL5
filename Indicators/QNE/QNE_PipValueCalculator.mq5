//+------------------------------------------------------------------+
//|                                  QNE_PipValueCalculator.mq5     |
//|            QNE Free Tools Factory - Day 08                       |
//|  Monetary value of pip / tick per symbol and lot size.          |
//|  Read-only chart tool.                                          |
//+------------------------------------------------------------------+
#property copyright   "QNE Free Tools Factory"
#property link        "https://github.com/jomickone-glitch/Free-MQL5"
#property version     "1.00"
#property description "Pip / tick monetary value for 1.0, 0.1 and 0.01 lots."
#property description "Read-only tool: never sends orders."
#property indicator_chart_window

#include <QNE/QNEPanel.mqh>

input int InpX = 10;  // Panel X offset
input int InpY = 30;  // Panel Y offset

const string UID = "QNE_PVC_";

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
void OnTimer() { Update(); }
//+------------------------------------------------------------------+
void BuildPanel()
  {
   int x = InpX, y = InpY, w = 280;
   QNEHeader(UID, x, y, w, "PIP VALUE", "DAY 08 / FREE");
   QNERect(UID, "_body", x, y + 30, w, 200, QNE_PANEL, QNE_BORDER);

   int lx = x + 12, vx = x + 155, r = y + 42;
   QNELabel(UID, "t0", lx, r,      "Point",        QNE_MUTED);
   QNELabel(UID, "v0", vx, r,      "n/a");
   QNELabel(UID, "t1", lx, r + 20, "Tick size",     QNE_MUTED);
   QNELabel(UID, "v1", vx, r + 20, "n/a");
   QNELabel(UID, "t2", lx, r + 40, "Tick value",    QNE_MUTED);
   QNELabel(UID, "v2", vx, r + 40, "n/a");
   QNELabel(UID, "t3", lx, r + 60, "Pip size",      QNE_MUTED);
   QNELabel(UID, "v3", vx, r + 60, "n/a");
   QNELabel(UID, "t4", lx, r + 86, "Pip value 1.00 lot", QNE_ACCENT, 10);
   QNELabel(UID, "v4", vx, r + 84, "n/a",           QNE_ACCENT, 12);
   QNELabel(UID, "t5", lx, r + 112,"Pip value 0.10 lot", QNE_MUTED);
   QNELabel(UID, "v5", vx, r + 112,"n/a");
   QNELabel(UID, "t6", lx, r + 132,"Pip value 0.01 lot", QNE_MUTED);
   QNELabel(UID, "v6", vx, r + 132,"n/a");
   QNELabel(UID, "t7", lx, r + 156,"Currency",      QNE_MUTED);
   QNELabel(UID, "v7", vx, r + 156,"n/a");
   QNERedraw();
  }
//+------------------------------------------------------------------+
void Update()
  {
   double point   = SymbolInfoDouble(_Symbol, SYMBOL_POINT);
   double tsize   = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_SIZE);
   double tval    = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_VALUE);
   double pip     = QNEPipSize();
   string cur     = AccountInfoString(ACCOUNT_CURRENCY);

   if(point <= 0.0 || tsize <= 0.0 || tval <= 0.0 || pip <= 0.0)
     {
      QNERedraw();
      return;
     }

   double pipValuePerLot = tval * pip / tsize;

   QNESetText(UID, "v0", DoubleToString(point, 8));
   QNESetText(UID, "v1", DoubleToString(tsize, 8));
   QNESetText(UID, "v2", DoubleToString(tval, 2) + " " + cur);
   QNESetText(UID, "v3", DoubleToString(pip, 8));
   QNESetText(UID, "v4", DoubleToString(pipValuePerLot, 2) + " " + cur, QNE_ACCENT);
   QNESetText(UID, "v5", DoubleToString(pipValuePerLot * 0.10, 2) + " " + cur);
   QNESetText(UID, "v6", DoubleToString(pipValuePerLot * 0.01, 2) + " " + cur);
   QNESetText(UID, "v7", cur);
   QNERedraw();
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
