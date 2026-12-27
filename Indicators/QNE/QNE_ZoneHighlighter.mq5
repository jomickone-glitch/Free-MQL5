//+------------------------------------------------------------------+
//|                                            QNE_ZoneHighlighter.mq5|
//|                       Quantum Forex Engine - Free Tools Library   |
//| Tool 60 / 200 - Supply / demand zones from strong candles +        |
//|                  follow-through, drawn as rectangles               |
//| Rules: READ-ONLY. No OrderSend. No proprietary QNE math.           |
//+------------------------------------------------------------------+
#property copyright "Quantum Forex Engine - Free Line"
#property link      "https://github.com/jomickone-glitch/Free-MQL5"
#property version   "1.00"
#property indicator_chart_window
#property indicator_buffers 0
#property indicator_plots   0

input int    InpLookback      = 300;  // Bars to scan
input double InpBodyFactor    = 1.8;  // Body >= ATR(20) * factor
input int    InpFollowBars    = 3;    // Bars of follow-through required
input int    InpMaxZones      = 8;    // Max zones kept (most recent)
input bool   InpHideBroken    = true; // Hide zones fully consumed
input color  InpSupplyColor   = clrCrimson;
input color  InpDemandColor   = clrSeaGreen;

int g_atrHandle = INVALID_HANDLE;

//+------------------------------------------------------------------+
int OnInit()
  {
   g_atrHandle = iATR(_Symbol, _Period, 20);
   if(g_atrHandle == INVALID_HANDLE)
     {
      Print("QNE ZoneHighlighter: ATR handle failed.");
      return(INIT_FAILED);
     }
   return(INIT_SUCCEEDED);
  }
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   if(g_atrHandle != INVALID_HANDLE)
      IndicatorRelease(g_atrHandle);
   ObjectsDeleteAll(0, "QNE_ZONE_");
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
   if(rates_total < InpLookback + 30)
      return(0);

   double atr[];
   if(CopyBuffer(g_atrHandle, 0, 0, rates_total, atr) <= 0)
      return(0);
   ArraySetAsSeries(atr, false);

   ObjectsDeleteAll(0, "QNE_ZONE_");

   int last   = rates_total - 1;
   int from   = last - InpLookback;
   int drawn  = 0;

   for(int i = last; i >= from && drawn < InpMaxZones; i--)
     {
      if(i < InpFollowBars + 1 || i - 1 < 0)
         continue;
      double a = atr[i-1];
      if(a <= 0.0)
         continue;
      double body = MathAbs(close[i] - open[i]);
      if(body < a * InpBodyFactor)
         continue;

      bool bull = close[i] > open[i];

      // follow-through: next N bars continue in the same direction
      bool follow = true;
      for(int k = 1; k <= InpFollowBars; k++)
        {
         if(bull && close[i+k] <= close[i+k-1]) { follow = false; break; }
         if(!bull && close[i+k] >= close[i+k-1]) { follow = false; break; }
        }
      if(!follow)
         continue;

      double zHi = bull ? low[i] : high[i];
      double zLo = bull ? MathMin(open[i], close[i]) : MathMax(open[i], close[i]);

      // skip broken zones (price traded fully through them afterwards)
      if(InpHideBroken)
        {
         bool broken = false;
         for(int k = i + InpFollowBars + 1; k <= last; k++)
           {
            if(bull && low[k] < zLo) { broken = true; break; }
            if(!bull && high[k] > zHi) { broken = true; break; }
           }
         if(broken)
            continue;
        }

      datetime tStart = time[i];
      datetime tEnd   = time[last];
      string name = "QNE_ZONE_" + (string)(int)tStart;
      ObjectCreate(0, name, OBJ_RECTANGLE, 0, tStart, zHi, tEnd, zLo);
      ObjectSetInteger(0, name, OBJPROP_COLOR, bull ? InpDemandColor : InpSupplyColor);
      ObjectSetInteger(0, name, OBJPROP_FILL, true);
      ObjectSetInteger(0, name, OBJPROP_BACK, true);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
      drawn++;
     }

   ChartRedraw();
   return(rates_total);
  }
//+------------------------------------------------------------------+
