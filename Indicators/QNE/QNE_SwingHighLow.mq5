//+------------------------------------------------------------------+
//|                  QNE_SwingHighLow.mq5                            |
//|              QNE Free Tools Factory - Free tool #43              |
//|       Marks swing highs/lows and reports the last swing range.   |
//+------------------------------------------------------------------+
#property copyright   "QNE Free Tools Factory"
#property link        "https://github.com/jomickone-glitch/Free-MQL5"
#property version     "1.00"
#property description "Swing high/low markers with tracked range statistics."
#property description "Read-only tool: never sends orders."
#property indicator_chart_window

#include <QNE/QNEPanel.mqh>

input int  InpSwingCount = 6;    // Max swings kept per side
input int  InpStrength   = 2;    // Bars on each side of a swing
input bool InpShowLabels = true; // Show price text labels
input int  InpX          = 10;   // Panel X offset
input int  InpY          = 30;   // Panel Y offset

const string UID = "QNE_SHL_";

#define SCAN_BARS  300
#define SWING_CAP  50

datetime g_lastBar   = 0;
double   g_lastHigh  = 0.0;
double   g_lastLow   = 0.0;
int      g_nHigh     = 0;
int      g_nLow      = 0;

//+------------------------------------------------------------------+
int OnInit()
  {
   if(InpStrength < 1 || InpSwingCount < 1)
      return(INIT_PARAMETERS_INCORRECT);
   EventSetTimer(1);
   BuildPanel();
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
   if(IsNewBar())
      Scan();
  }
//+------------------------------------------------------------------+
void BuildPanel()
  {
   int x = InpX, y = InpY, w = 260;
   QNEHeader(UID, x, y, w, "SWINGS", "SWINGS");
   QNERect(UID, "_body", x, y + 30, w, 140, QNE_PANEL, QNE_BORDER);

   int lx = x + 12, vx = x + 105, r = y + 42;
   QNELabel(UID, "t_hi",  lx, r,       "Last swing high", QNE_MUTED);
   QNELabel(UID, "v_hi",  vx, r,       "n/a",             QNE_RED);
   QNELabel(UID, "t_lo",  lx, r + 26,  "Last swing low",  QNE_MUTED);
   QNELabel(UID, "v_lo",  vx, r + 26,  "n/a",             QNE_GREEN);
   QNELabel(UID, "t_cnt", lx, r + 52,  "Tracked",         QNE_MUTED);
   QNELabel(UID, "v_cnt", vx, r + 52,  "n/a");
   QNELabel(UID, "t_rng", lx, r + 78,  "Range",           QNE_MUTED);
   QNELabel(UID, "v_rng", vx, r + 78,  "n/a",             QNE_ACCENT);
   QNERedraw();
  }
//+------------------------------------------------------------------+
bool IsNewBar()
  {
   datetime t = iTime(_Symbol, PERIOD_CURRENT, 0);
   if(t > 0 && t != g_lastBar)
     {
      g_lastBar = t;
      return(true);
     }
   return(false);
  }
//+------------------------------------------------------------------+
//| Delete every chart mark drawn by this tool                       |
//+------------------------------------------------------------------+
void DeleteMarks()
  {
   int total = ObjectsTotal(0, -1, -1);
   for(int i = total - 1; i >= 0; i--)
     {
      string nm = ObjectName(0, i, -1, -1);
      if(StringFind(nm, UID + "M_") == 0)
         ObjectDelete(0, nm);
     }
  }
//+------------------------------------------------------------------+
bool IsSwingHigh(const double &high[], const int i, const int s)
  {
   int size = ArraySize(high);
   for(int j = i - s; j <= i + s; j++)
     {
      if(j == i || j < 0 || j >= size)
         continue;
      if(high[j] >= high[i])
         return(false);
     }
   return(true);
  }
//+------------------------------------------------------------------+
bool IsSwingLow(const double &low[], const int i, const int s)
  {
   int size = ArraySize(low);
   for(int j = i - s; j <= i + s; j++)
     {
      if(j == i || j < 0 || j >= size)
         continue;
      if(low[j] <= low[i])
         return(false);
     }
   return(true);
  }
//+------------------------------------------------------------------+
//| Draw one swing marker (dot + optional price text)                |
//+------------------------------------------------------------------+
void DrawMark(const datetime t, const double price, const bool isHigh,
              const double pip)
  {
   string nm = UID + "M_" + (isHigh ? "H" : "L") + "_" + IntegerToString((long)t);
   if(ObjectFind(0, nm) < 0)
      ObjectCreate(0, nm, OBJ_ARROW, 0, t, price);
   ObjectSetInteger(0, nm, OBJPROP_ARROWCODE, 159);
   ObjectSetInteger(0, nm, OBJPROP_COLOR, isHigh ? QNE_RED : QNE_GREEN);
   ObjectSetInteger(0, nm, OBJPROP_WIDTH, 1);
   ObjectSetInteger(0, nm, OBJPROP_ANCHOR, isHigh ? ANCHOR_BOTTOM : ANCHOR_TOP);
   ObjectSetInteger(0, nm, OBJPROP_BACK, false);
   ObjectSetInteger(0, nm, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, nm, OBJPROP_HIDDEN, true);

   if(InpShowLabels)
     {
      string tn = nm + "_T";
      double off = (pip > 0.0 ? pip * 2.0 : 0.0);
      double tp  = (isHigh ? price + off : price - off);
      if(ObjectFind(0, tn) < 0)
         ObjectCreate(0, tn, OBJ_TEXT, 0, t, tp);
      ObjectSetString(0, tn, OBJPROP_TEXT, DoubleToString(price, _Digits));
      ObjectSetString(0, tn, OBJPROP_FONT, QNE_FONT);
      ObjectSetInteger(0, tn, OBJPROP_FONTSIZE, 8);
      ObjectSetInteger(0, tn, OBJPROP_COLOR, isHigh ? QNE_RED : QNE_GREEN);
      ObjectSetInteger(0, tn, OBJPROP_ANCHOR, isHigh ? ANCHOR_LEFT_LOWER : ANCHOR_LEFT_UPPER);
      ObjectSetInteger(0, tn, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, tn, OBJPROP_HIDDEN, true);
     }
  }
//+------------------------------------------------------------------+
//| Rescan closed bars and rebuild markers + panel                   |
//+------------------------------------------------------------------+
void Scan()
  {
   int max = SCAN_BARS + InpStrength + 2;
   int bars = Bars(_Symbol, PERIOD_CURRENT);
   if(bars < max)
      max = bars;
   if(max < InpStrength * 2 + 3)
      return;

   double   high[], low[];
   datetime tm[];
   ArraySetAsSeries(high, true);
   ArraySetAsSeries(low, true);
   ArraySetAsSeries(tm, true);
   if(CopyHigh(_Symbol, PERIOD_CURRENT, 0, max, high) < max)
      return;
   if(CopyLow(_Symbol, PERIOD_CURRENT, 0, max, low) < max)
      return;
   if(CopyTime(_Symbol, PERIOD_CURRENT, 0, max, tm) < max)
      return;

   double   hiPrice[SWING_CAP], loPrice[SWING_CAP];
   datetime hiTime[SWING_CAP],  loTime[SWING_CAP];
   int      nH = 0, nL = 0;
   int      keep = MathMin(InpSwingCount, SWING_CAP);

   DeleteMarks();
   double pip = QNEPipSize();

   // newest first: the first swings found are the ones we keep
   for(int i = 1 + InpStrength; i < max - InpStrength; i++)
     {
      if(nH < keep && IsSwingHigh(high, i, InpStrength))
        {
         hiPrice[nH] = high[i];
         hiTime[nH]  = tm[i];
         nH++;
         DrawMark(tm[i], high[i], true, pip);
        }
      if(nL < keep && IsSwingLow(low, i, InpStrength))
        {
         loPrice[nL] = low[i];
         loTime[nL]  = tm[i];
         nL++;
         DrawMark(tm[i], low[i], false, pip);
        }
      if(nH >= keep && nL >= keep)
         break;
     }

   g_lastHigh = (nH > 0 ? hiPrice[0] : 0.0);
   g_lastLow  = (nL > 0 ? loPrice[0] : 0.0);
   UpdatePanel(nH, nL);
  }
//+------------------------------------------------------------------+
void UpdatePanel(const int nH, const int nL)
  {
   g_nHigh = nH;
   g_nLow = nL;
   MqlTick tick;
   bool   haveTick = SymbolInfoTick(_Symbol, tick);
   double pip      = QNEPipSize();

   if(nH > 0 && g_lastHigh > 0.0)
     {
      string s = DoubleToString(g_lastHigh, _Digits);
      if(haveTick && pip > 0.0 && g_lastHigh > tick.bid)
         s += StringFormat(" (+%.1f pips)", (g_lastHigh - tick.bid) / pip);
      QNESetText(UID, "v_hi", s, QNE_RED);
     }
   else
      QNESetText(UID, "v_hi", "n/a", QNE_MUTED);

   if(nL > 0 && g_lastLow > 0.0)
     {
      string s = DoubleToString(g_lastLow, _Digits);
      if(haveTick && pip > 0.0 && tick.bid > g_lastLow)
         s += StringFormat(" (-%.1f pips)", (tick.bid - g_lastLow) / pip);
      QNESetText(UID, "v_lo", s, QNE_GREEN);
     }
   else
      QNESetText(UID, "v_lo", "n/a", QNE_MUTED);

   QNESetText(UID, "v_cnt", StringFormat("%d high / %d low", nH, nL), QNE_TEXT);

   if(nH > 0 && nL > 0 && g_lastHigh > g_lastLow && pip > 0.0)
      QNESetText(UID, "v_rng", DoubleToString((g_lastHigh - g_lastLow) / pip, 1) + " pips",
                 QNE_ACCENT);
   else
      QNESetText(UID, "v_rng", "n/a", QNE_MUTED);
   QNERedraw();
  }
//+------------------------------------------------------------------+
int OnCalculate(const int rates_total, const int prev_calculated,
                const datetime &time[], const double &open[],
                const double &high[], const double &low[],
                const double &close[], const long &tick_volume[],
                const long &volume[], const int &spread[])
  {
   if(IsNewBar())
      Scan();
   return(rates_total);
  }
//+------------------------------------------------------------------+
