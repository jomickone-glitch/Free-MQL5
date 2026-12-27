//+------------------------------------------------------------------+
//|                                   QNE_AccountSnapshot.mq5       |
//|            QNE Free Tools Factory - Day 06                       |
//|  Account state: balance, equity, margin, exposure. Read-only.   |
//+------------------------------------------------------------------+
#property copyright   "QNE Free Tools Factory"
#property link        "https://github.com/jomickone-glitch/Free-MQL5"
#property version     "1.00"
#property description "Account snapshot: balance, equity, margin, exposure."
#property description "Read-only tool: never sends orders."

#include <QNE/QNEPanel.mqh>

input int InpRefreshSec = 1;  // Refresh (seconds)
input int InpX          = 10; // Panel X offset
input int InpY          = 30; // Panel Y offset

const string UID = "QNE_ASN_";

//+------------------------------------------------------------------+
int OnInit()
  {
   EventSetTimer(MathMax(1, InpRefreshSec));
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
   int x = InpX, y = InpY, w = 300;
   QNEHeader(UID, x, y, w, "ACCOUNT", "DAY 06 / FREE");
   QNERect(UID, "_body", x, y + 30, w, 220, QNE_PANEL, QNE_BORDER);

   int lx = x + 12, vx = x + 165, r = y + 42;
   QNELabel(UID, "t0", lx, r,      "Balance",       QNE_MUTED);
   QNELabel(UID, "v0", vx, r,      "n/a");
   QNELabel(UID, "t1", lx, r + 20, "Equity",        QNE_MUTED);
   QNELabel(UID, "v1", vx, r + 20, "n/a");
   QNELabel(UID, "t2", lx, r + 40, "Floating P/L",  QNE_MUTED);
   QNELabel(UID, "v2", vx, r + 40, "n/a");
   QNELabel(UID, "t3", lx, r + 60, "Margin used",   QNE_MUTED);
   QNELabel(UID, "v3", vx, r + 60, "n/a");
   QNELabel(UID, "t4", lx, r + 80, "Free margin",   QNE_MUTED);
   QNELabel(UID, "v4", vx, r + 80, "n/a");
   QNELabel(UID, "t5", lx, r + 100,"Margin level",  QNE_MUTED);
   QNELabel(UID, "v5", vx, r + 100,"n/a");
   QNELabel(UID, "t6", lx, r + 120,"Leverage",      QNE_MUTED);
   QNELabel(UID, "v6", vx, r + 120,"n/a");
   QNELabel(UID, "t7", lx, r + 140,"Open positions",QNE_MUTED);
   QNELabel(UID, "v7", vx, r + 140,"n/a");
   QNELabel(UID, "t8", lx, r + 160,"Buy / Sell lots",QNE_MUTED);
   QNELabel(UID, "v8", vx, r + 160,"n/a");
   QNELabel(UID, "t9", lx, r + 180,"Trade allowed", QNE_MUTED);
   QNELabel(UID, "v9", vx, r + 180,"n/a");
   QNERedraw();
  }
//+------------------------------------------------------------------+
void Update()
  {
   string cur = AccountInfoString(ACCOUNT_CURRENCY);
   double bal = AccountInfoDouble(ACCOUNT_BALANCE);
   double eq  = AccountInfoDouble(ACCOUNT_EQUITY);
   double fl  = AccountInfoDouble(ACCOUNT_PROFIT);
   double mg  = AccountInfoDouble(ACCOUNT_MARGIN);
   double fm  = AccountInfoDouble(ACCOUNT_MARGIN_FREE);
   double ml  = AccountInfoDouble(ACCOUNT_MARGIN_LEVEL);

   QNESetText(UID, "v0", DoubleToString(bal, 2) + " " + cur);
   QNESetText(UID, "v1", DoubleToString(eq, 2) + " " + cur);
   QNESetText(UID, "v2", DoubleToString(fl, 2) + " " + cur,
              fl > 0.0 ? QNE_GREEN : (fl < 0.0 ? QNE_RED : QNE_TEXT));
   QNESetText(UID, "v3", DoubleToString(mg, 2) + " " + cur);
   QNESetText(UID, "v4", DoubleToString(fm, 2) + " " + cur);
   QNESetText(UID, "v5", (mg > 0.0 ? DoubleToString(ml, 1) + " %" : "n/a"));
   QNESetText(UID, "v6", "1 : " + IntegerToString((int)AccountInfoInteger(ACCOUNT_LEVERAGE)));

   int    total = PositionsTotal();
   double buyLots = 0.0, sellLots = 0.0;
   for(int i = 0; i < total; i++)
     {
      ulong ticket = PositionGetTicket(i);
      if(ticket == 0)
         continue;
      if(PositionGetString(POSITION_SYMBOL) != _Symbol)
         continue;
      double v = PositionGetDouble(POSITION_VOLUME);
      if((ENUM_POSITION_TYPE)PositionGetInteger(POSITION_TYPE) == POSITION_TYPE_BUY)
         buyLots += v;
      else
         sellLots += v;
     }

   QNESetText(UID, "v7", IntegerToString(total));
   QNESetText(UID, "v8", DoubleToString(buyLots, 2) + " / " + DoubleToString(sellLots, 2) +
              "  (this symbol)");

   bool allowed = (bool)AccountInfoInteger(ACCOUNT_TRADE_ALLOWED) &&
                  (bool)TerminalInfoInteger(TERMINAL_TRADE_ALLOWED);
   QNESetText(UID, "v9", allowed ? "YES" : "NO",
              allowed ? QNE_GREEN : QNE_YELLOW);
   QNERedraw();
  }
//+------------------------------------------------------------------+
