//+------------------------------------------------------------------+
//|                                           QNE_DivergenceSpotter.mq5|
//|                       Quantum Forex Engine - Free Tools Library   |
//| Tool 54 / 200 - Classic RSI divergence detector with chart labels  |
//| Rules: READ-ONLY. No OrderSend. No proprietary QNE math.           |
//+------------------------------------------------------------------+
#property copyright "Quantum Forex Engine - Free Line"
#property link      "https://github.com/jomickone-glitch/Free-MQL5"
#property version   "1.00"
#property indicator_chart_window
#property indicator_buffers 0
#property indicator_plots   0

input int      InpRSIPeriod    = 14;    // RSI period
input int      InpSwingBars    = 3;     // Bars each side for a swing pivot
input int      InpMaxBars      = 60;    // Max bars between two pivots
input double   InpMinDiv       = 5.0;   // Minimum RSI difference (points)
input bool     InpDrawLines    = true;  // Draw divergence lines
input color    InpBullColor    = clrLime;
input color    InpBearColor    = clrCrimson;
input bool     InpAlertPopup   = false; // Popup alert on new divergence

int    g_rsiHandle = INVALID_HANDLE;
datetime g_lastAlertBar = 0;
int      g_seenCount = 0;   // divergences already drawn (stability)

//+------------------------------------------------------------------+
int OnInit()
  {
   g_rsiHandle = iRSI(_Symbol, _Period, InpRSIPeriod, PRICE_CLOSE);
   if(g_rsiHandle == INVALID_HANDLE)
     {
      Print("QNE DivergenceSpotter: failed to create RSI handle.");
      return(INIT_FAILED);
     }
   if(InpSwingBars < 1 || InpMaxBars < 5)
     {
      Print("QNE DivergenceSpotter: invalid swing/max bars.");
      return(INIT_PARAMETERS_INCORRECT);
     }
   return(INIT_SUCCEEDED);
  }
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   if(g_rsiHandle != INVALID_HANDLE)
      IndicatorRelease(g_rsiHandle);
   ObjectsDeleteAll(0, "QNE_DIV_");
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
   if(rates_total < InpSwingBars * 2 + InpRSIPeriod + 2)
      return(0);

   double rsi[];
   int need = rates_total;
   if(CopyBuffer(g_rsiHandle, 0, 0, need, rsi) <= 0)
      return(0);
   ArraySetAsSeries(rsi, false);

   int scanFrom = rates_total - 2;              // last closed bar
   int back     = InpMaxBars + InpSwingBars * 2 + 10;
   int from     = MathMax(InpSwingBars, scanFrom - back);

   int found = 0;
   for(int i = scanFrom - 1; i >= from; i--)
     {
      // find swing low pivot centered at i (price) and swing high pivot
      if(!IsSwing(low, i, true) || !IsSwing(high, i, false))
         continue;

      // look back for previous swing of the same kind
      int prevLow = FindPrevSwing(low, i, true);
      int prevHigh = FindPrevSwing(high, i, false);

      // Bullish: price lower low, RSI higher low
      if(prevLow > 0 && low[i] < low[prevLow]
         && rsi[i] > rsi[prevLow] + InpMinDiv)
        {
         DrawDiv(i, prevLow, true, time, low);
         found++;
        }
      // Bearish: price higher high, RSI lower high
      if(prevHigh > 0 && high[i] > high[prevHigh]
         && rsi[i] < rsi[prevHigh] - InpMinDiv)
        {
         DrawDiv(i, prevHigh, false, time, high);
         found++;
        }
      if(found > 40)
         break;   // safety cap per pass
     }

   // alert once per new bar with a fresh bullish/bearish divergence near the end
   if(InpAlertPopup && time[rates_total-1] != g_lastAlertBar)
     {
      if(ObjectFind(0, "QNE_DIV_L" + (string)(rates_total-1)) >= 0)
         Alert("QNE Divergence: bearish RSI divergence on ", _Symbol, " ", EnumToString(_Period));
      else if(ObjectFind(0, "QNE_DIV_B" + (string)(rates_total-1)) >= 0)
         Alert("QNE Divergence: bullish RSI divergence on ", _Symbol, " ", EnumToString(_Period));
      g_lastAlertBar = time[rates_total-1];
     }

   return(rates_total);
  }
//+------------------------------------------------------------------+
bool IsSwing(const double &price[], const int idx, const bool isLow)
  {
   if(idx - InpSwingBars < 0 || idx + InpSwingBars >= ArraySize(price))
      return(false);
   for(int k = 1; k <= InpSwingBars; k++)
     {
      if(isLow && (price[idx] > price[idx-k] || price[idx] > price[idx+k]))
         return(false);
      if(!isLow && (price[idx] < price[idx-k] || price[idx] < price[idx+k]))
         return(false);
     }
   return(true);
  }
//+------------------------------------------------------------------+
int FindPrevSwing(const double &price[], const int idx, const bool isLow)
  {
   for(int j = idx - InpSwingBars - 1; j >= MathMax(InpSwingBars, idx - InpMaxBars); j--)
     {
      if(IsSwing(price, j, isLow))
         return(j);
     }
   return(-1);
  }
//+------------------------------------------------------------------+
void DrawDiv(const int idx, const int prevIdx, const bool bull,
             const datetime &time[], const double &price[])
  {
   string tag = bull ? "QNE_DIV_B" : "QNE_DIV_L";
   string name = tag + (string)prevIdx + "_" + (string)idx;
   if(ObjectFind(0, name) >= 0)
      return;   // already drawn

   string lname = name + "_ln";
   ObjectCreate(0, lname, OBJ_TREND, 0, time[prevIdx], price[prevIdx], time[idx], price[idx]);
   ObjectSetInteger(0, lname, OBJPROP_COLOR, bull ? InpBullColor : InpBearColor);
   ObjectSetInteger(0, lname, OBJPROP_WIDTH, 2);
   ObjectSetInteger(0, lname, OBJPROP_RAY_RIGHT, false);
   ObjectSetInteger(0, lname, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, lname, OBJPROP_HIDDEN, true);

   string tname = name + "_tx";
   ObjectCreate(0, tname, OBJ_TEXT, 0, time[idx], price[idx]);
   ObjectSetString(0, tname, OBJPROP_TEXT, bull ? "BullDiv" : "BearDiv");
   ObjectSetInteger(0, tname, OBJPROP_COLOR, bull ? InpBullColor : InpBearColor);
   ObjectSetInteger(0, tname, OBJPROP_FONTSIZE, 8);
   ObjectSetInteger(0, tname, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, tname, OBJPROP_HIDDEN, true);
   ChartRedraw();
  }
//+------------------------------------------------------------------+
