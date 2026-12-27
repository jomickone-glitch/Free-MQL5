//+------------------------------------------------------------------+
//|                  QNE_HighVolumeAlert.mq5                         |
//|              QNE Free Tools Factory - Free tool #39              |
//|    Alerts when the closed bar's tick volume spikes vs average.   |
//+------------------------------------------------------------------+
#property copyright   "QNE Free Tools Factory"
#property link        "https://github.com/jomickone-glitch/Free-MQL5"
#property version     "1.00"
#property description "High volume alert: closed bar tick volume vs rolling average."
#property description "Read-only tool: never sends orders."
#property indicator_chart_window

#include <QNE/QNEPanel.mqh>

input int    InpAvgBars    = 20;  // Bars for average volume
input double InpMultiplier = 2.0; // Volume spike multiplier
input bool   InpAlertOn    = true;// Fire Alert on spike
input int    InpX          = 10;  // Panel X offset
input int    InpY          = 30;  // Panel Y offset

const string UID = "QNE_HVA_";

//--- state
datetime g_lastBar    = 0;
datetime g_lastAlert  = 0;
double   g_lastRatio  = 0.0;
double   g_lastAvg    = 0.0;

//+------------------------------------------------------------------+
//| Panel layout                                                      |
//+------------------------------------------------------------------+
void BuildPanel()
  {
   int x = InpX, y = InpY, w = 230;
   QNEHeader(UID, x, y, w, "VOLUME ALERT", "VOLUME");
   QNERect(UID, "_body", x, y + 30, w, 108, QNE_PANEL, QNE_BORDER);

   int lx = x + 12, vx = x + 120, r = y + 42;
   QNELabel(UID, "t_rat", lx, r,      "Last ratio", QNE_MUTED);
   QNELabel(UID, "v_rat", vx, r,      "n/a",        QNE_ACCENT, 12);
   QNELabel(UID, "t_avg", lx, r + 26, "Avg volume",  QNE_MUTED);
   QNELabel(UID, "v_avg", vx, r + 26, "n/a");
   QNELabel(UID, "t_vol", lx, r + 52, "Bar volume",  QNE_MUTED);
   QNELabel(UID, "v_vol", vx, r + 52, "n/a");
   QNELabel(UID, "t_st",  lx, r + 78, "Status",     QNE_MUTED);
   QNELabel(UID, "v_st",  vx, r + 78, "NORMAL",     QNE_GREEN);
   QNERedraw();
  }
//+------------------------------------------------------------------+
//| Draw a spike marker under the bar: arrow + ratio text             |
//+------------------------------------------------------------------+
void DrawSpike(const MqlRates &r, const double ratio)
  {
   double off = QNEPipSize() * 2.0;

   string ar = QNEName(UID, "arw_" + IntegerToString((long)r.time));
   if(ObjectFind(0, ar) < 0)
      ObjectCreate(0, ar, OBJ_ARROW, 0, r.time, r.low - off);
   ObjectMove(0, ar, 0, r.time, r.low - off);
   ObjectSetInteger(0, ar, OBJPROP_ARROWCODE, 217); // up arrow
   ObjectSetInteger(0, ar, OBJPROP_COLOR, QNE_ACCENT);
   ObjectSetInteger(0, ar, OBJPROP_WIDTH, 1);
   ObjectSetInteger(0, ar, OBJPROP_ANCHOR, ANCHOR_TOP);
   ObjectSetInteger(0, ar, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, ar, OBJPROP_HIDDEN, true);
   ObjectSetInteger(0, ar, OBJPROP_BACK, false);

   string tx = QNEName(UID, "txt_" + IntegerToString((long)r.time));
   if(ObjectFind(0, tx) < 0)
      ObjectCreate(0, tx, OBJ_TEXT, 0, r.time, r.low - off * 3.5);
   ObjectMove(0, tx, 0, r.time, r.low - off * 3.5);
   ObjectSetString(0, tx, OBJPROP_TEXT, "x" + DoubleToString(ratio, 1));
   ObjectSetString(0, tx, OBJPROP_FONT, QNE_FONT);
   ObjectSetInteger(0, tx, OBJPROP_FONTSIZE, 8);
   ObjectSetInteger(0, tx, OBJPROP_COLOR, QNE_ACCENT);
   ObjectSetInteger(0, tx, OBJPROP_ANCHOR, ANCHOR_UPPER);
   ObjectSetInteger(0, tx, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, tx, OBJPROP_HIDDEN, true);
  }
//+------------------------------------------------------------------+
//| Check the last closed bar volume against the rolling average      |
//+------------------------------------------------------------------+
void CheckBar(const bool isNewBar)
  {
   int need = InpAvgBars + 2;
   MqlRates rates[];
   if(CopyRates(_Symbol, PERIOD_CURRENT, 0, need, rates) < need)
     {
      QNESetText(UID, "v_rat", "n/a", QNE_MUTED);
      QNESetText(UID, "v_st",  "NO DATA", QNE_RED);
      QNERedraw();
      return;
     }
   ArraySetAsSeries(rates, true);

   double vol = (double)rates[1].tick_volume; // last closed bar
   long   sum = 0;
   for(int i = 2; i < 2 + InpAvgBars; i++)
      sum += rates[i].tick_volume;
   double avg = (InpAvgBars > 0 ? (double)sum / (double)InpAvgBars : 0.0);

   double ratio = (avg > 0.0 ? vol / avg : 0.0);
   g_lastRatio  = ratio;
   g_lastAvg    = avg;

   bool hot = (avg > 0.0 && vol > InpMultiplier * avg);

   if(hot && isNewBar && rates[1].time != g_lastAlert)
     {
      //--- one alert per bar only
      g_lastAlert = rates[1].time;
      if(InpAlertOn)
         Alert("QNE Volume Alert: ", _Symbol,
               " volume ", IntegerToString(rates[1].tick_volume),
               " = x", DoubleToString(ratio, 1),
               " vs avg ", DoubleToString(avg, 1));
      DrawSpike(rates[1], ratio);
      ChartRedraw();
     }

   QNESetText(UID, "v_rat", "x" + DoubleToString(ratio, 2),
              (hot ? QNE_RED : QNE_ACCENT));
   QNESetText(UID, "v_avg", DoubleToString(avg, 1));
   QNESetText(UID, "v_vol", IntegerToString(rates[1].tick_volume));
   QNESetText(UID, "v_st",  (hot ? "HOT" : "NORMAL"),
              (hot ? QNE_YELLOW : QNE_GREEN));
   QNERedraw();
  }
//+------------------------------------------------------------------+
int OnInit()
  {
   EventSetTimer(1);
   BuildPanel();
   CheckBar(false); // initial refresh without alerting stale bars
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
void OnTimer()
  {
   CheckBar(false);
  }
//+------------------------------------------------------------------+
int OnCalculate(const int rates_total, const int prev_calculated,
                const datetime &time[], const double &open[],
                const double &high[], const double &low[],
                const double &close[], const long &tick_volume[],
                const long &volume[], const int &spread[])
  {
   if(rates_total < InpAvgBars + 2)
      return(rates_total);

   //--- new bar detection on the current bar time
   datetime cur = time[rates_total - 1];
   bool isNewBar = (cur != g_lastBar);
   g_lastBar = cur;

   CheckBar(isNewBar);
   return(rates_total);
  }
//+------------------------------------------------------------------+
