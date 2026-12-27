//+------------------------------------------------------------------+
//|                                 QNE_PositionSizeCalculator.mq5  |
//|            QNE Free Tools Factory - Day 01                       |
//|  Lot size from capital, risk % and stop distance. Read-only:    |
//|  this tool never sends or modifies orders.                       |
//+------------------------------------------------------------------+
#property copyright   "QNE Free Tools Factory"
#property link        "https://github.com/jomickone-glitch/Free-MQL5"
#property version     "1.00"
#property description "Position size from capital, risk % and stop distance."
#property description "Read-only tool: never sends orders."

#include <QNE/QNEPanel.mqh>

//--- inputs
input double InpRiskPercent = 1.0;  // Risk per trade (% of equity)
input int    InpStopPoints  = 300;  // Stop loss distance (points)
input double InpMaxLots     = 5.0;  // Hard cap on calculated lots
input int    InpX           = 10;   // Panel X offset
input int    InpY           = 30;   // Panel Y offset

const string UID = "QNE_PSC_";

//--- runtime state (adjustable with panel buttons)
double g_risk;
int    g_sl;

//+------------------------------------------------------------------+
int OnInit()
  {
   g_risk = InpRiskPercent;
   g_sl   = InpStopPoints;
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
void OnTick()  { Update(); }
void OnTimer() { Update(); }
//+------------------------------------------------------------------+
void BuildPanel()
  {
   int x = InpX, y = InpY, w = 310;
   QNEHeader(UID, x, y, w, "POSITION SIZE", "DAY 01 / FREE");
   QNERect(UID, "_body", x, y + 30, w, 244, QNE_PANEL, QNE_BORDER);

   int lx = x + 12, vx = x + 175, r = y + 42;
   QNELabel(UID, "h_l0", lx, r,      "Account equity",       QNE_MUTED);
   QNELabel(UID, "h_v0", vx, r,      "n/a");
   QNELabel(UID, "h_l1", lx, r + 20, "Risk per trade",        QNE_MUTED);
   QNELabel(UID, "h_v1", vx, r + 20, "");
   QNELabel(UID, "h_l2", lx, r + 40, "Risk money",            QNE_MUTED);
   QNELabel(UID, "h_v2", vx, r + 40, "");
   QNELabel(UID, "h_l3", lx, r + 60, "Stop distance",         QNE_MUTED);
   QNELabel(UID, "h_v3", vx, r + 60, "");
   QNELabel(UID, "h_l4", lx, r + 80, "Value / point / lot",   QNE_MUTED);
   QNELabel(UID, "h_v4", vx, r + 80, "");
   QNELabel(UID, "h_l5", lx, r + 100,"Loss per lot",          QNE_MUTED);
   QNELabel(UID, "h_v5", vx, r + 100,"n/a",                   QNE_RED);
   QNELabel(UID, "h_l6", lx, r + 128,"LOTS TO OPEN",          QNE_ACCENT, 10);
   QNELabel(UID, "h_v6", vx, r + 126,"n/a",                   QNE_ACCENT, 12);
   QNELabel(UID, "h_l7", lx, r + 152,"Margin for lots",       QNE_MUTED);
   QNELabel(UID, "h_v7", vx, r + 152,"n/a");
   QNELabel(UID, "h_l8", lx, r + 172,"Pip value / lot",       QNE_MUTED);
   QNELabel(UID, "h_v8", vx, r + 172,"n/a");

   QNEButton(UID, "b_slm", x + 12,  r + 200, 64, 26, "SL -10");
   QNEButton(UID, "b_slp", x + 82,  r + 200, 64, 26, "SL +10");
   QNEButton(UID, "b_rm",  x + 152, r + 200, 64, 26, "R -0.1");
   QNEButton(UID, "b_rp",  x + 222, r + 200, 64, 26, "R +0.1");
   QNERedraw();
  }
//+------------------------------------------------------------------+
void Update()
  {
   double equity = AccountInfoDouble(ACCOUNT_EQUITY);
   double point  = SymbolInfoDouble(_Symbol, SYMBOL_POINT);
   double tsize  = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_SIZE);
   double tval   = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_VALUE);
   string cur    = AccountInfoString(ACCOUNT_CURRENCY);

   if(equity <= 0.0 || point <= 0.0 || tsize <= 0.0 || tval <= 0.0)
     {
      QNESetText(UID, "h_v0", "n/a", QNE_MUTED);
      QNESetText(UID, "h_v6", "n/a", QNE_MUTED);
      QNERedraw();
      return;
     }

   double valuePerPointLot = tval * point / tsize;
   double lossPerLot       = g_sl * valuePerPointLot;
   double riskMoney        = equity * g_risk / 100.0;
   double lots             = (lossPerLot > 0.0) ? riskMoney / lossPerLot : 0.0;
   lots                    = MathMin(lots, InpMaxLots);
   lots                    = QNEClampVolume(lots);

   double price  = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
   double margin = 0.0;
   if(lots > 0.0 && price > 0.0)
      OrderCalcMargin(ORDER_TYPE_BUY, _Symbol, lots, price, margin);

   QNESetText(UID, "h_v0", DoubleToString(equity, 2) + " " + cur);
   QNESetText(UID, "h_v1", DoubleToString(g_risk, 2) + " %");
   QNESetText(UID, "h_v2", DoubleToString(riskMoney, 2) + " " + cur);
   QNESetText(UID, "h_v3", IntegerToString(g_sl) + " pts (" +
              DoubleToString(g_sl * point / QNEPipSize(), 1) + " pips)");
   QNESetText(UID, "h_v4", DoubleToString(valuePerPointLot, 2) + " " + cur);
   QNESetText(UID, "h_v5", DoubleToString(lossPerLot, 2) + " " + cur, QNE_RED);
   QNESetText(UID, "h_v6", DoubleToString(lots, 2) + " lots", QNE_ACCENT);
   QNESetText(UID, "h_v7", DoubleToString(margin, 2) + " " + cur);
   QNESetText(UID, "h_v8",
              DoubleToString(valuePerPointLot * QNEPipSize() / point, 2) + " " + cur);
   QNERedraw();
  }
//+------------------------------------------------------------------+
void OnChartEvent(const int id, const long &lparam,
                  const double &dparam, const string &sparam)
  {
   if(QNEClicked(UID, "b_slm", id, sparam)) { g_sl = MathMax(10, g_sl - 10); Update(); }
   else if(QNEClicked(UID, "b_slp", id, sparam)) { g_sl = g_sl + 10;          Update(); }
   else if(QNEClicked(UID, "b_rm",  id, sparam)) { g_risk = MathMax(0.1, g_risk - 0.1); Update(); }
   else if(QNEClicked(UID, "b_rp",  id, sparam)) { g_risk = g_risk + 0.1;     Update(); }
  }
//+------------------------------------------------------------------+
