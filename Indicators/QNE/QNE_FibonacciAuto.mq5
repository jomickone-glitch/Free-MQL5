//+------------------------------------------------------------------+
//|                                              QNE_FibonacciAuto.mq5|
//|                       Quantum Forex Engine - Free Tools Library   |
//| Tool 56 / 200 - Auto Fibonacci retracement from last major swing   |
//| Rules: READ-ONLY. No OrderSend. No proprietary QNE math.           |
//+------------------------------------------------------------------+
#property copyright "Quantum Forex Engine - Free Line"
#property link      "https://github.com/jomickone-glitch/Free-MQL5"
#property version   "1.00"
#property indicator_chart_window
#property indicator_buffers 0
#property indicator_plots   0

input int    InpLookback    = 150;   // Bars to search for swing
input int    InpSwingBars   = 5;     // Strength: bars each side
input double InpLevels[7]   = {0.0, 0.236, 0.382, 0.5, 0.618, 0.786, 1.0}; // Levels
input color  InpColor       = clrDarkOrange;
input bool   InpShowLabels  = true;

//+------------------------------------------------------------------+
int OnInit()
  {
   if(InpLookback < 20)
     {
      Print("QNE FibonacciAuto: lookback must be >= 20 bars.");
      return(INIT_PARAMETERS_INCORRECT);
     }
   return(INIT_SUCCEEDED);
  }
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   ObjectsDeleteAll(0, "QNE_FIB_");
   ChartRedraw();
  }
//+------------------------------------------------------------------+
int OnCalculate(const int rates_total,
                const int prev_calculated,
                const datetime &time[],
                const double &open[],
                const double &high[],
                const double &low[],
                const double &close[],
                const long &tick_volume[],
                const long &volume[],
                const int &spread[])
  {
   if(rates_total < InpLookback + InpSwingBars * 2)
      return(0);

   // Search the last major swing in the lookback window
   int last = rates_total - 1;
   int from = last - InpLookback;
   if(from < InpSwingBars)
      return(0);

   int hIdx = -1, lIdx = -1;
   double hVal = -DBL_MAX, lVal = DBL_MAX;
   for(int i = from; i <= last; i++)
     {
      if(high[i] > hVal) { hVal = high[i]; hIdx = i; }
      if(low[i]  < lVal) { lVal = low[i];  lIdx = i; }
     }
   if(hIdx < 0 || lIdx < 0)
      return(0);

   // Uptrend swing if the low came first; downtrend if the high came first
   bool uptrend = (lIdx < hIdx);
   double p1 = uptrend ? lVal : hVal;
   double p2 = uptrend ? hVal : lVal;

   string tag = "QNE_FIB_" + (string)time[hIdx];
   // remove old groups with a different tag
   int objs = ObjectsTotal(0, 0, -1);
   for(int i = objs - 1; i >= 0; i--)
     {
      string nm = ObjectName(0, i, 0, -1);
      if(StringFind(nm, "QNE_FIB_") == 0 && StringFind(nm, tag) != 0)
         ObjectDelete(0, nm);
     }

   double range = p2 - p1;
   for(int k = 0; k < 7; k++)
     {
      double price = p2 - range * InpLevels[k];
      string ln = tag + "_L" + (string)k;
      if(ObjectFind(0, ln) < 0)
         ObjectCreate(0, ln, OBJ_TREND, 0, time[from], price, time[last], price);
      else
        {
         ObjectMove(0, ln, 0, time[from], price);
         ObjectMove(0, ln, 1, time[last], price);
        }
      ObjectSetInteger(0, ln, OBJPROP_COLOR, InpColor);
      ObjectSetInteger(0, ln, OBJPROP_STYLE, (InpLevels[k] == 0.5) ? STYLE_SOLID : STYLE_DOT);
      ObjectSetInteger(0, ln, OBJPROP_RAY_RIGHT, true);
      ObjectSetInteger(0, ln, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, ln, OBJPROP_HIDDEN, true);

      if(InpShowLabels)
        {
         string tx = tag + "_T" + (string)k;
         if(ObjectFind(0, tx) < 0)
            ObjectCreate(0, tx, OBJ_TEXT, 0, time[last], price);
         ObjectSetString(0, tx, OBJPROP_TEXT, "Fib " + DoubleToString(InpLevels[k] * 100.0, 1) + "%");
         ObjectSetInteger(0, tx, OBJPROP_COLOR, InpColor);
         ObjectSetInteger(0, tx, OBJPROP_FONTSIZE, 8);
         ObjectSetInteger(0, tx, OBJPROP_SELECTABLE, false);
         ObjectSetInteger(0, tx, OBJPROP_HIDDEN, true);
        }
     }
   ChartRedraw();
   return(rates_total);
  }
//+------------------------------------------------------------------+
