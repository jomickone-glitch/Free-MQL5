//+------------------------------------------------------------------+
//|                                    QNE_CandleCountdown.mq5      |
//|            QNE Free Tools Factory - Day 03                       |
//|  Time left until the current bar closes (big) plus M1..D1 rows. |
//|  Read-only chart tool.                                          |
//+------------------------------------------------------------------+
#property copyright   "QNE Free Tools Factory"
#property link        "https://github.com/jomickone-glitch/Free-MQL5"
#property version     "1.00"
#property description "Candle close countdown for current TF and M1..D1."
#property description "Read-only tool: never sends orders."
#property indicator_chart_window

#include <QNE/QNEPanel.mqh>

input bool InpShowMultiTF = true;  // Show M1..D1 list
input int  InpX           = 10;    // Panel X offset
input int  InpY           = 30;    // Panel Y offset

const string UID = "QNE_CCD_";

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
string TFName(const ENUM_TIMEFRAMES tf)
  {
   return StringSubstr(EnumToString(tf), 7);
  }
//+------------------------------------------------------------------+
string TimeLeftString(const int seconds)
  {
   if(seconds < 0)
      return "00:00";
   int h = seconds / 3600;
   int m = (seconds % 3600) / 60;
   int s = seconds % 60;
   if(h > 0)
      return StringFormat("%d:%02d:%02d", h, m, s);
   return StringFormat("%02d:%02d", m, s);
  }
//+------------------------------------------------------------------+
int SecondsLeft(const ENUM_TIMEFRAMES tf)
  {
   datetime t0 = iTime(_Symbol, tf, 0);
   if(t0 <= 0)
      return -1;
   int left = PeriodSeconds(tf) - (int)(TimeCurrent() - t0);
   return left;
  }
//+------------------------------------------------------------------+
void BuildPanel()
  {
   int x = InpX, y = InpY, w = 240;
   int h = InpShowMultiTF ? 216 : 96;
   QNEHeader(UID, x, y, w, "CANDLE COUNTDOWN", "DAY 03 / FREE");
   QNERect(UID, "_body", x, y + 30, w, h, QNE_PANEL, QNE_BORDER);

   QNELabel(UID, "t_cur", x + 12, y + 42, TFName(_Period), QNE_MUTED, 10);
   QNELabel(UID, "v_cur", x + 90, y + 38, "n/a", QNE_ACCENT, 16);

   if(InpShowMultiTF)
     {
      ENUM_TIMEFRAMES tfs[6] = {PERIOD_M1, PERIOD_M5, PERIOD_M15,
                                PERIOD_H1, PERIOD_H4, PERIOD_D1};
      for(int i = 0; i < 6; i++)
        {
         string id = IntegerToString(i);
         QNELabel(UID, "t_f" + id, x + 12, y + 78 + i * 22, TFName(tfs[i]), QNE_MUTED);
         QNELabel(UID, "v_f" + id, x + 90, y + 78 + i * 22, "n/a");
        }
     }
   QNERedraw();
  }
//+------------------------------------------------------------------+
void Update()
  {
   QNESetText(UID, "v_cur", TimeLeftString(SecondsLeft(_Period)), QNE_ACCENT);

   if(InpShowMultiTF)
     {
      ENUM_TIMEFRAMES tfs[6] = {PERIOD_M1, PERIOD_M5, PERIOD_M15,
                                PERIOD_H1, PERIOD_H4, PERIOD_D1};
      for(int i = 0; i < 6; i++)
        {
         string id  = IntegerToString(i);
         int    sec = SecondsLeft(tfs[i]);
         if(sec < 0)
            QNESetText(UID, "v_f" + id, "n/a", QNE_MUTED);
         else
            QNESetText(UID, "v_f" + id, TimeLeftString(sec));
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
