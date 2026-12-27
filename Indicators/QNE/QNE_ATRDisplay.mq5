//+------------------------------------------------------------------+
//|                                          QNE_ATRDisplay.mq5    |
//|            QNE Free Tools Factory - Day 15                       |
//|  ATR(14) per timeframe in price and pips.                       |
//|  Read-only chart tool.                                          |
//+------------------------------------------------------------------+
#property copyright   "QNE Free Tools Factory"
#property link        "https://github.com/jomickone-glitch/Free-MQL5"
#property version     "1.00"
#property description "ATR per timeframe (M5 to D1) in price and pips."
#property description "Read-only tool: never sends orders."
#property indicator_chart_window

#include <QNE/QNEPanel.mqh>

input int InpATRPeriod = 14; // ATR period
input int InpX         = 10; // Panel X offset
input int InpY         = 30; // Panel Y offset

const string UID = "QNE_ATD_";

#define TF_COUNT 5
int g_handles[TF_COUNT];

//+------------------------------------------------------------------+
int OnInit()
  {
   ENUM_TIMEFRAMES tfs[TF_COUNT] = {PERIOD_M5, PERIOD_M15, PERIOD_H1,
                                    PERIOD_H4, PERIOD_D1};
   for(int i = 0; i < TF_COUNT; i++)
      g_handles[i] = iATR(_Symbol, tfs[i], InpATRPeriod);

   EventSetTimer(1);
   BuildPanel(tfs);
   Update(tfs);
   return(INIT_SUCCEEDED);
  }
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   EventKillTimer();
   for(int i = 0; i < TF_COUNT; i++)
      if(g_handles[i] != INVALID_HANDLE)
         IndicatorRelease(g_handles[i]);
   QNEPrefixDelete(UID);
   ChartRedraw();
  }
//+------------------------------------------------------------------+
string TFName(const ENUM_TIMEFRAMES tf)
  {
   return StringSubstr(EnumToString(tf), 7);
  }
//+------------------------------------------------------------------+
void BuildPanel(const ENUM_TIMEFRAMES &tfs[])
  {
   int x = InpX, y = InpY, w = 260;
   QNEHeader(UID, x, y, w, "ATR " + IntegerToString(InpATRPeriod), "DAY 15 / FREE");
   QNERect(UID, "_body", x, y + 30, w, 170, QNE_PANEL, QNE_BORDER);

   int lx = x + 12, vx = x + 80, dx = x + 190, r = y + 42;
   for(int i = 0; i < TF_COUNT; i++)
     {
      string id = IntegerToString(i);
      QNELabel(UID, "t" + id, lx, r + i * 26, TFName(tfs[i]), QNE_MUTED);
      QNELabel(UID, "v" + id, vx, r + i * 26, "n/a");
      QNELabel(UID, "d" + id, dx, r + i * 26, "");
     }
   QNERedraw();
  }
//+------------------------------------------------------------------+
void Update(const ENUM_TIMEFRAMES &tfs[])
  {
   double pip = QNEPipSize();
   if(pip <= 0.0)
      return;

   for(int i = 0; i < TF_COUNT; i++)
     {
      string id = IntegerToString(i);
      if(g_handles[i] == INVALID_HANDLE)
        {
         QNESetText(UID, "v" + id, "n/a", QNE_MUTED);
         continue;
        }
      double buf[1];
      ArraySetAsSeries(buf, true);
      if(CopyBuffer(g_handles[i], 0, 0, 1, buf) != 1 || buf[0] <= 0.0)
        {
         QNESetText(UID, "v" + id, "n/a", QNE_MUTED);
         continue;
        }
      QNESetText(UID, "v" + id, DoubleToString(buf[0],
                 (int)SymbolInfoInteger(_Symbol, SYMBOL_DIGITS)));
      QNESetText(UID, "d" + id, DoubleToString(buf[0] / pip, 1) + "p", QNE_ACCENT);
     }
   QNERedraw();
  }
//+------------------------------------------------------------------+
void OnTimer()
  {
   ENUM_TIMEFRAMES tfs[TF_COUNT] = {PERIOD_M5, PERIOD_M15, PERIOD_H1,
                                    PERIOD_H4, PERIOD_D1};
   Update(tfs);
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
