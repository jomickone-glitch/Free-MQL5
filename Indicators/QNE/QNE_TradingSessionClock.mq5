//+------------------------------------------------------------------+
//|                                   QNE_TradingSessionClock.mq5   |
//|            QNE Free Tools Factory - Day 02                       |
//|  Server time plus Sydney / Tokyo / London / New York sessions.  |
//|  Read-only chart tool.                                          |
//+------------------------------------------------------------------+
#property copyright   "QNE Free Tools Factory"
#property link        "https://github.com/jomickone-glitch/Free-MQL5"
#property version     "1.00"
#property description "Trading sessions clock: Sydney, Tokyo, London, New York."
#property description "Read-only tool: never sends orders."
#property indicator_chart_window

#include <QNE/QNEPanel.mqh>

//--- session windows in UTC hours
input int InpSydneyOpen  = 21;  // Sydney open (UTC hour)
input int InpSydneyClose = 6;   // Sydney close (UTC hour)
input int InpTokyoOpen   = 0;   // Tokyo open (UTC hour)
input int InpTokyoClose  = 9;   // Tokyo close (UTC hour)
input int InpLondonOpen  = 7;   // London open (UTC hour)
input int InpLondonClose = 16;  // London close (UTC hour)
input int InpNYOpen      = 12;  // New York open (UTC hour)
input int InpNYClose     = 21;  // New York close (UTC hour)
input int InpX           = 10;  // Panel X offset
input int InpY           = 30;  // Panel Y offset

const string UID = "QNE_TSC_";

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
   QNEHeader(UID, x, y, w, "SESSIONS", "DAY 02 / FREE");
   QNERect(UID, "_body", x, y + 30, w, 186, QNE_PANEL, QNE_BORDER);

   int lx = x + 12, vx = x + 110, r = y + 42;
   QNELabel(UID, "t_srv", lx, r,      "SERVER",   QNE_MUTED);
   QNELabel(UID, "v_srv", vx, r,      "n/a");
   QNELabel(UID, "t_gmt", lx, r + 20, "GMT",      QNE_MUTED);
   QNELabel(UID, "v_gmt", vx, r + 20, "n/a");

   string names[4] = {"SYDNEY", "TOKYO", "LONDON", "NEW YORK"};
   for(int i = 0; i < 4; i++)
     {
      QNELabel(UID, "t_s" + IntegerToString(i), lx, r + 48 + i * 24, names[i], QNE_MUTED);
      QNELabel(UID, "v_s" + IntegerToString(i), vx, r + 48 + i * 24, "n/a");
      QNERect(UID, "d_s" + IntegerToString(i), x + w - 22, r + 52 + i * 24, 8, 8,
              QNE_BORDER, QNE_BORDER);
     }
   QNERedraw();
  }
//+------------------------------------------------------------------+
bool SessionOpen(const int openH, const int closeH, const int h)
  {
   if(openH == closeH)
      return true;
   if(openH < closeH)
      return (h >= openH && h < closeH);
   return (h >= openH || h < closeH);
  }
//+------------------------------------------------------------------+
void Update()
  {
   QNESetText(UID, "v_srv", TimeToString(TimeTradeServer(), TIME_SECONDS));
   QNESetText(UID, "v_gmt", TimeToString(TimeGMT(), TIME_SECONDS));

   MqlDateTime g;
   TimeToStruct(TimeGMT(), g);
   int h = g.hour;

   int opens[4], closes[4];
   opens[0] = InpSydneyOpen;  closes[0] = InpSydneyClose;
   opens[1] = InpTokyoOpen;   closes[1] = InpTokyoClose;
   opens[2] = InpLondonOpen;  closes[2] = InpLondonClose;
   opens[3] = InpNYOpen;      closes[3] = InpNYClose;

   for(int i = 0; i < 4; i++)
     {
      string id = IntegerToString(i);
      if(SessionOpen(opens[i], closes[i], h))
        {
         QNESetText(UID, "v_s" + id, "OPEN - closes " + IntegerToString(closes[i]) + " UTC",
                    QNE_GREEN);
         ObjectSetInteger(0, QNEName(UID, "d_s" + id), OBJPROP_BGCOLOR, QNE_GREEN);
         ObjectSetInteger(0, QNEName(UID, "d_s" + id), OBJPROP_COLOR, QNE_GREEN);
        }
      else
        {
         QNESetText(UID, "v_s" + id, "CLOSED - opens " + IntegerToString(opens[i]) + " UTC",
                    QNE_MUTED);
         ObjectSetInteger(0, QNEName(UID, "d_s" + id), OBJPROP_BGCOLOR, QNE_BORDER);
         ObjectSetInteger(0, QNEName(UID, "d_s" + id), OBJPROP_COLOR, QNE_BORDER);
        }
     }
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
