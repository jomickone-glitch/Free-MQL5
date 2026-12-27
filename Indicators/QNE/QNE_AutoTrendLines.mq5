//+------------------------------------------------------------------+
//|                                            QNE_AutoTrendLines.mq5|
//|                       Quantum Forex Engine - Free Tools Library   |
//| Tool 57 / 200 - Auto trend lines from recent swing highs and lows  |
//| Rules: READ-ONLY. No OrderSend. No proprietary QNE math.           |
//+------------------------------------------------------------------+
#property copyright "Quantum Forex Engine - Free Line"
#property link      "https://github.com/jomickone-glitch/Free-MQL5"
#property version   "1.00"
#property indicator_chart_window
#property indicator_buffers 0
#property indicator_plots   0

input int    InpLookback  = 120;   // Bars to analyze
input int    InpSwingBars = 4;     // Swing strength (bars each side)
input int    InpMinTouches = 2;    // Minimum touches to keep a line
input double InpTolerance = 0.10;  // Touch tolerance as fraction of line range
input color  InpUpColor   = clrLimeGreen;
input color  InpDnColor   = clrFireBrick;

//+------------------------------------------------------------------+
int OnInit()
  {
   if(InpSwingBars < 1 || InpLookback < 20)
     {
      Print("QNE AutoTrendLines: invalid inputs.");
      return(INIT_PARAMETERS_INCORRECT);
     }
   return(INIT_SUCCEEDED);
  }
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   ObjectsDeleteAll(0, "QNE_TL_");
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

   int last  = rates_total - 1;
   int from  = last - InpLookback;

   // Collect pivots
   int pH[]; int pL[];
   ArrayResize(pH, 0); ArrayResize(pL, 0);
   for(int i = from; i <= last - InpSwingBars; i++)
     {
      bool isH = true, isL = true;
      for(int k = 1; k <= InpSwingBars; k++)
        {
         if(high[i] <= high[i-k] || high[i] <= high[i+k]) isH = false;
         if(low[i]  >= low[i-k]  || low[i]  >= low[i+k])  isL = false;
         if(!isH && !isL) break;
        }
      if(isH) { int n = ArraySize(pH); ArrayResize(pH, n+1); pH[n] = i; }
      if(isL) { int n = ArraySize(pL); ArrayResize(pL, n+1); pL[n] = i; }
     }

   // Clean old objects, rebuild with fresh tag per bar count
   ObjectsDeleteAll(0, "QNE_TL_");

   BuildLine(high, time, pH, last, true);
   BuildLine(low, time, pL, last, false);
   ChartRedraw();
   return(rates_total);
  }
//+------------------------------------------------------------------+
//| Build the best regression-free line through two most recent pivots |
//+------------------------------------------------------------------+
void BuildLine(const double &price[], const datetime &time[],
               const int &pivots[], const int last, const bool isHigh)
  {
   int n = ArraySize(pivots);
   if(n < InpMinTouches)
      return;

   // Use the two most recent pivots
   int i2 = pivots[n-1];
   int i1 = pivots[n-2];
   if(i2 <= i1)
      return;

   double y1 = price[i1];
   double y2 = price[i2];
   double slope = (y2 - y1) / (double)(i2 - i1);
   if(slope == 0.0)
      return;

   double amp = MathAbs(y2 - y1) + SymbolInfoDouble(_Symbol, SYMBOL_POINT) * 10;
   double tol = amp * InpTolerance;

   // Count touches along the line
   int touches = 0;
   for(int i = i1; i <= last; i++)
     {
      double lineY = y1 + slope * (i - i1);
      if(isHigh && price[i] >= lineY - tol && price[i] <= lineY + tol)
         touches++;
      if(!isHigh && price[i] <= lineY + tol && price[i] >= lineY - tol)
         touches++;
     }
   if(touches < InpMinTouches)
      return;

   double yEnd = y1 + slope * (last - i1);
   string name = "QNE_TL_" + (isHigh ? "H" : "L") + (string)i1 + "_" + (string)i2;
   if(ObjectFind(0, name) < 0)
      ObjectCreate(0, name, OBJ_TREND, 0, time[i1], y1, time[last], yEnd);
   else
     {
      ObjectMove(0, name, 0, time[i1], y1);
      ObjectMove(0, name, 1, time[last], yEnd);
     }
   ObjectSetInteger(0, name, OBJPROP_COLOR, isHigh ? InpDnColor : InpUpColor);
   ObjectSetInteger(0, name, OBJPROP_WIDTH, 2);
   ObjectSetInteger(0, name, OBJPROP_RAY_RIGHT, true);
   ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
  }
//+------------------------------------------------------------------+
