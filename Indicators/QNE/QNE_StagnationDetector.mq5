//+------------------------------------------------------------------+
//|                                          QNE_StagnationDetector.mq5|
//|                       Quantum Forex Engine - Free Tools Library   |
//| Tool 53 / 200 - Flags narrow consolidation: NR7 bars and low       |
//|                  range vs ATR ratio                                |
//| Rules: READ-ONLY. No OrderSend. No proprietary QNE math.           |
//+------------------------------------------------------------------+
#property copyright "Quantum Forex Engine - Free Line"
#property link      "https://github.com/jomickone-glitch/Free-MQL5"
#property version   "1.00"
#property indicator_chart_window
#property indicator_buffers 1
#property indicator_plots   1
#property indicator_type1   DRAW_ARROW
#property indicator_color1  clrGold
#property indicator_label1  "Stagnation (NR / low ATR ratio)"

input int    InpNRPeriod    = 7;     // NR period (smallest range of last N bars)
input int    InpATRPeriod   = 14;    // ATR period for ratio
input double InpATRratio    = 0.5;   // Bar range < ATR * ratio
input bool   InpRequireBoth = true;  // Require NR AND low ratio

double BufFlag[];

//+------------------------------------------------------------------+
int OnInit()
  {
   SetIndexBuffer(0, BufFlag, INDICATOR_DATA);
   PlotIndexSetInteger(0, PLOT_ARROW, 159);
   PlotIndexSetDouble(0, PLOT_EMPTY_VALUE, EMPTY_VALUE);
   if(InpNRPeriod < 2 || InpATRPeriod < 2)
     {
      Print("QNE StagnationDetector: periods must be >= 2.");
      return(INIT_PARAMETERS_INCORRECT);
     }
   return(INIT_SUCCEEDED);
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
   int start = prev_calculated;
   if(start == 0)
     {
      ArrayInitialize(BufFlag, EMPTY_VALUE);
      start = InpNRPeriod;
     }

   double atrMul = InpATRratio;

   for(int i = MathMax(start, InpNRPeriod); i < rates_total; i++)
     {
      BufFlag[i] = EMPTY_VALUE;

      // NR: current bar range is the smallest of the last N bars
      double cur = high[i] - low[i];
      bool isNR = true;
      for(int k = 1; k < InpNRPeriod; k++)
        {
         if(high[i-k] - low[i-k] <= cur)
           {
            isNR = false;
            break;
           }
        }

      // ATR ratio: current range vs simple mean of previous ranges
      double sum = 0.0;
      for(int k = 1; k <= InpATRPeriod; k++)
         sum += (high[i-k] - low[i-k]);
      double avgRange = sum / InpATRPeriod;
      bool isLow = (avgRange > 0.0 && cur < avgRange * atrMul);

      bool flag = InpRequireBoth ? (isNR && isLow) : (isNR || isLow);
      if(flag)
         BufFlag[i] = low[i] - (high[i] - low[i]) * 0.5 - 2.0 * SymbolInfoDouble(_Symbol, SYMBOL_POINT);
     }

   return(rates_total);
  }
//+------------------------------------------------------------------+
