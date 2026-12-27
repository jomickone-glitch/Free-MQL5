//+------------------------------------------------------------------+
//|                  QNE_VolumeProfileLite.mq5                       |
//|              QNE Free Tools Factory - Free tool #37              |
//|     Lightweight tick-volume profile with POC line and panel.     |
//+------------------------------------------------------------------+
#property copyright   "QNE Free Tools Factory"
#property link        "https://github.com/jomickone-glitch/Free-MQL5"
#property version     "1.00"
#property description "Volume profile lite: tick-volume histogram by price bucket + POC."
#property description "Read-only tool: never sends orders."
#property indicator_chart_window

#include <QNE/QNEPanel.mqh>

input int  InpBars    = 200; // Bars to analyze
input int  InpBuckets = 24;  // Price buckets
input bool InpShowPOC = true; // Show POC line and label
input int  InpX       = 10;  // Panel X offset
input int  InpY       = 30;  // Panel Y offset

const string UID = "QNE_VPL_";

//--- state
datetime g_lastBarTime = 0;

#define VPL_DIM C'0,80,95' // dim bucket color

//+------------------------------------------------------------------+
//| Panel layout (recreated together with the profile)                |
//+------------------------------------------------------------------+
void BuildPanel(const string pocTxt, const string volTxt, const string statusTxt)
  {
   int x = InpX, y = InpY, w = 230;
   QNEHeader(UID, x, y, w, "VOL PROFILE", "PROFILE");
   QNERect(UID, "_body", x, y + 30, w, 108, QNE_PANEL, QNE_BORDER);

   int lx = x + 12, vx = x + 120, r = y + 42;
   QNELabel(UID, "t_poc", lx, r,      "POC price",  QNE_MUTED);
   QNELabel(UID, "v_poc", vx, r,      pocTxt,       QNE_YELLOW, 12);
   QNELabel(UID, "t_vol", lx, r + 26, "POC volume", QNE_MUTED);
   QNELabel(UID, "v_vol", vx, r + 26, volTxt);
   QNELabel(UID, "t_bar", lx, r + 52, "Bars / buckets", QNE_MUTED);
   QNELabel(UID, "v_bar", vx, r + 52, IntegerToString(InpBars) + " / " +
                      IntegerToString(InpBuckets));
   QNELabel(UID, "t_st",  lx, r + 78, "Status",     QNE_MUTED);
   QNELabel(UID, "v_st",  vx, r + 78, statusTxt,    QNE_GREEN);
   QNERedraw();
  }
//+------------------------------------------------------------------+
//| Build the whole profile: buckets, POC line and label              |
//+------------------------------------------------------------------+
void BuildProfile()
  {
   QNEPrefixDelete(UID); // wipe old buckets + panel before rebuilding

   MqlRates rates[];
   int copied = CopyRates(_Symbol, PERIOD_CURRENT, 0, InpBars, rates);
   if(copied < 10 || InpBuckets <= 0)
     {
      BuildPanel("n/a", "n/a", "NO DATA");
      return;
     }

   double minL = rates[0].low, maxH = rates[0].high;
   for(int i = 1; i < copied; i++)
     {
      if(rates[i].low  < minL) minL = rates[i].low;
      if(rates[i].high > maxH) maxH = rates[i].high;
     }
   double range = maxH - minL;
   if(range <= 0.0)
     {
      BuildPanel("n/a", "n/a", "FLAT RANGE");
      return;
     }

   double step = range / InpBuckets;
   long   vols[];
   ArrayResize(vols, InpBuckets);
   ArrayInitialize(vols, 0);

   //--- accumulate tick volume per price bucket (typical price)
   for(int i = 0; i < copied; i++)
     {
      double tp = (rates[i].high + rates[i].low + rates[i].close) / 3.0;
      int idx = (int)((tp - minL) / step);
      if(idx < 0) idx = 0;
      if(idx >= InpBuckets) idx = InpBuckets - 1;
      vols[idx] += rates[i].tick_volume;
     }

   //--- find POC bucket
   int poc = 0;
   for(int i = 1; i < InpBuckets; i++)
      if(vols[i] > vols[poc])
         poc = i;
   double pocPrice = minL + (poc + 0.5) * step;
   double maxVol   = (double)vols[poc];
   if(maxVol <= 0.0)
     {
      BuildPanel("n/a", "n/a", "NO VOLUME");
      return;
     }

   //--- geometry: histogram grows leftwards from chart right side
   int sec = PeriodSeconds(PERIOD_CURRENT);
   if(sec <= 0)
      sec = 60;
   datetime rightT  = rates[copied - 1].time + (datetime)(2 * sec);
   int      maxBars = MathMax(10, InpBars / 5);

   for(int i = 0; i < InpBuckets; i++)
     {
      if(vols[i] <= 0)
         continue;
      int wBars = (int)MathRound((double)vols[i] / maxVol * maxBars);
      if(wBars < 1) wBars = 1;
      datetime leftT = rightT - (datetime)(wBars * sec);
      double   p1 = minL + i * step;
      double   p2 = p1 + step;

      string nm = QNEName(UID, "bkt_" + IntegerToString(i));
      ObjectCreate(0, nm, OBJ_RECTANGLE, 0, leftT, p1, rightT, p2);
      ObjectSetInteger(0, nm, OBJPROP_COLOR, (i == poc ? QNE_ACCENT : VPL_DIM));
      ObjectSetInteger(0, nm, OBJPROP_FILL, true);
      ObjectSetInteger(0, nm, OBJPROP_BACK, true);
      ObjectSetInteger(0, nm, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, nm, OBJPROP_HIDDEN, true);
     }

   //--- POC dashed line + text label
   if(InpShowPOC)
     {
      string ln = QNEName(UID, "pocline");
      ObjectCreate(0, ln, OBJ_TREND, 0, rightT - (datetime)(maxBars * sec), pocPrice,
                   rightT, pocPrice);
      ObjectSetInteger(0, ln, OBJPROP_COLOR, QNE_YELLOW);
      ObjectSetInteger(0, ln, OBJPROP_STYLE, STYLE_DASH);
      ObjectSetInteger(0, ln, OBJPROP_WIDTH, 1);
      ObjectSetInteger(0, ln, OBJPROP_RAY_RIGHT, false);
      ObjectSetInteger(0, ln, OBJPROP_BACK, true);
      ObjectSetInteger(0, ln, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, ln, OBJPROP_HIDDEN, true);

      string tx = QNEName(UID, "poctxt");
      ObjectCreate(0, tx, OBJ_TEXT, 0, rightT, pocPrice);
      ObjectSetString(0, tx, OBJPROP_TEXT, "POC");
      ObjectSetString(0, tx, OBJPROP_FONT, QNE_FONT);
      ObjectSetInteger(0, tx, OBJPROP_FONTSIZE, 9);
      ObjectSetInteger(0, tx, OBJPROP_COLOR, QNE_YELLOW);
      ObjectSetInteger(0, tx, OBJPROP_ANCHOR, ANCHOR_LEFT);
      ObjectSetInteger(0, tx, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, tx, OBJPROP_HIDDEN, true);
     }

   long total = 0;
   for(int i = 0; i < InpBuckets; i++)
      total += vols[i];
   double pocShare = (total > 0 ? 100.0 * (double)vols[poc] / (double)total : 0.0);

   BuildPanel(DoubleToString(pocPrice, _Digits),
              IntegerToString(vols[poc]) + " (" + DoubleToString(pocShare, 1) + "%)",
              "READY");
  }
//+------------------------------------------------------------------+
int OnInit()
  {
   EventSetTimer(2);
   g_lastBarTime = 0;
   BuildProfile();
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
   //--- safety net when no ticks arrive (quiet market / weekend)
   datetime cur = (datetime)SeriesInfoInteger(_Symbol, PERIOD_CURRENT, SERIES_LASTBAR_DATE);
   if(cur > 0 && cur != g_lastBarTime)
     {
      g_lastBarTime = cur;
      BuildProfile();
     }
  }
//+------------------------------------------------------------------+
int OnCalculate(const int rates_total, const int prev_calculated,
                const datetime &time[], const double &open[],
                const double &high[], const double &low[],
                const double &close[], const long &tick_volume[],
                const long &volume[], const int &spread[])
  {
   if(rates_total < 10)
      return(rates_total);

   //--- rebuild only on each new bar (compare time of the current bar)
   datetime cur = time[rates_total - 1];
   if(cur != g_lastBarTime)
     {
      g_lastBarTime = cur;
      BuildProfile();
     }
   return(rates_total);
  }
//+------------------------------------------------------------------+
