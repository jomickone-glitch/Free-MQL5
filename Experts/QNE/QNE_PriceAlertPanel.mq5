//+------------------------------------------------------------------+
//|                                     QNE_PriceAlertPanel.mq5     |
//|            QNE Free Tools Factory - Day 07                       |
//|  Local price level alerts with one-click add and live distance. |
//|  Fires MT5 Alert popup only. Read-only: never sends orders.     |
//+------------------------------------------------------------------+
#property copyright   "QNE Free Tools Factory"
#property link        "https://github.com/jomickone-glitch/Free-MQL5"
#property version     "1.00"
#property description "Price level alerts: add at current bid, live distance,"
#property description "Alert() popup on cross. Read-only, local only."

#include <QNE/QNEPanel.mqh>

input int    InpMaxAlerts        = 10;   // Max stored alerts
input double InpInitialAlerts    = 0.0;  // Extra alerts (ignored, use buttons)
input bool   InpDeleteOnTrigger  = true; // Remove alert after it fires
input int    InpX                = 10;   // Panel X offset
input int    InpY                = 30;   // Panel Y offset

const string UID = "QNE_PAP_";

double g_levels[];
int    g_count    = 0;
double g_prevBid  = 0.0;

//+------------------------------------------------------------------+
int OnInit()
  {
   ArrayResize(g_levels, InpMaxAlerts);
   EventSetTimer(1);
   BuildPanel();
   Render();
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
void OnTick()
  {
   MqlTick tick;
   if(!SymbolInfoTick(_Symbol, tick))
      return;

   double bid = tick.bid;
   if(g_prevBid > 0.0 && bid != g_prevBid)
     {
      for(int i = g_count - 1; i >= 0; i--)
        {
         double L = g_levels[i];
         bool crossed = (g_prevBid < L && bid >= L) || (g_prevBid > L && bid <= L);
         if(crossed)
           {
            Alert("QNE Alert: ", _Symbol, " crossed ", DoubleToString(L,
                  (int)SymbolInfoInteger(_Symbol, SYMBOL_DIGITS)));
            if(InpDeleteOnTrigger)
              {
               RemoveAlert(i);
               Render();
              }
           }
        }
     }
   g_prevBid = bid;
   Render();
  }
//+------------------------------------------------------------------+
void OnTimer()
  {
   Render();
  }
//+------------------------------------------------------------------+
void AddAlert(const double price)
  {
   if(price <= 0.0 || g_count >= InpMaxAlerts)
      return;
   double pip = QNEPipSize();
   for(int i = 0; i < g_count; i++)
      if(pip > 0.0 && MathAbs(g_levels[i] - price) < pip)
         return;
   g_levels[g_count] = price;
   g_count++;
   Render();
  }
//+------------------------------------------------------------------+
void RemoveAlert(const int index)
  {
   if(index < 0 || index >= g_count)
      return;
   for(int i = index; i < g_count - 1; i++)
      g_levels[i] = g_levels[i + 1];
   g_count--;
  }
//+------------------------------------------------------------------+
void BuildPanel()
  {
   int x = InpX, y = InpY, w = 300;
   QNEHeader(UID, x, y, w, "PRICE ALERTS", "DAY 07 / FREE");
   QNERect(UID, "_body", x, y + 30, w, 330, QNE_PANEL, QNE_BORDER);
   QNEButton(UID, "b_add", x + 12, y + 40, 90, 26, "ADD BID");
   QNEButton(UID, "b_clr", x + 110, y + 40, 90, 26, "CLEAR ALL");
   QNELabel(UID, "v_cnt", x + 210, y + 46, "0 / " + IntegerToString(InpMaxAlerts), QNE_MUTED);
   for(int i = 0; i < InpMaxAlerts; i++)
     {
      string id = IntegerToString(i);
      QNELabel(UID, "r_l" + id, x + 12, y + 76 + i * 24, "-", QNE_MUTED);
      QNELabel(UID, "r_d" + id, x + 150, y + 76 + i * 24, "", QNE_TEXT);
      QNEButton(UID, "r_x" + id, x + 258, y + 72 + i * 24, 30, 20, "x", QNE_CARD, QNE_RED, 8);
     }
   QNERedraw();
  }
//+------------------------------------------------------------------+
void Render()
  {
   MqlTick tick;
   double bid = 0.0;
   if(SymbolInfoTick(_Symbol, tick))
      bid = tick.bid;

   QNESetText(UID, "v_cnt", IntegerToString(g_count) + " / " + IntegerToString(InpMaxAlerts));

   for(int i = 0; i < InpMaxAlerts; i++)
     {
      string id = IntegerToString(i);
      if(i < g_count && bid > 0.0)
        {
         double dist = (bid - g_levels[i]) / QNEPipSize();
         string ds   = (dist >= 0.0 ? "+" : "") + DoubleToString(dist, 1) + " pips";
         QNESetText(UID, "r_l" + id,
                    DoubleToString(g_levels[i], (int)SymbolInfoInteger(_Symbol, SYMBOL_DIGITS)));
         QNESetText(UID, "r_d" + id, ds, dist >= 0.0 ? QNE_GREEN : QNE_RED);
        }
      else if(i < g_count)
        {
         QNESetText(UID, "r_l" + id, DoubleToString(g_levels[i], 5));
         QNESetText(UID, "r_d" + id, "");
        }
      else
        {
         QNESetText(UID, "r_l" + id, "-", QNE_MUTED);
         QNESetText(UID, "r_d" + id, "");
        }
     }
   QNERedraw();
  }
//+------------------------------------------------------------------+
void OnChartEvent(const int id, const long &lparam,
                  const double &dparam, const string &sparam)
  {
   if(QNEClicked(UID, "b_add", id, sparam))
     {
      MqlTick tick;
      if(SymbolInfoTick(_Symbol, tick))
         AddAlert(tick.bid);
     }
   else if(QNEClicked(UID, "b_clr", id, sparam))
     {
      g_count = 0;
      Render();
     }
   else
     {
      for(int i = 0; i < InpMaxAlerts; i++)
         if(QNEClicked(UID, "r_x" + IntegerToString(i), id, sparam))
           {
            RemoveAlert(i);
            Render();
            break;
           }
     }
  }
//+------------------------------------------------------------------+
