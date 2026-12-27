//+------------------------------------------------------------------+
//|                                       QNE_RangeBreakoutDetector.mq5|
//|                       Quantum Forex Engine - Free Tools Library   |
//| Tool 52 / 200 - Session range box (Asia default) + breakout arrows |
//| Rules: READ-ONLY. No OrderSend. No proprietary QNE math.           |
//+------------------------------------------------------------------+
#property copyright "Quantum Forex Engine - Free Line"
#property link      "https://github.com/jomickone-glitch/Free-MQL5"
#property version   "1.00"
#property indicator_chart_window
#property indicator_buffers 2
#property indicator_plots   2
#property indicator_type1   DRAW_ARROW
#property indicator_color1  clrDeepSkyBlue
#property indicator_label1  "Range breakout UP"
#property indicator_type2   DRAW_ARROW
#property indicator_color2  clrOrangeRed
#property indicator_label2  "Range breakout DOWN"

input ENUM_TIMEFRAMES InpRangeTF      = PERIOD_H1;   // Bar size used to build range
input int             InpRangeStart   = 0;           // Range start hour (server time)
input int             InpRangeHours   = 8;           // Range duration (hours)
input bool            InpDrawBox      = true;        // Draw the range box
input color           InpBoxColor     = clrDodgerBlue;

double BufUp[];
double BufDn[];

//+------------------------------------------------------------------+
int OnInit()
  {
   SetIndexBuffer(0, BufUp, INDICATOR_DATA);
   SetIndexBuffer(1, BufDn, INDICATOR_DATA);
   PlotIndexSetInteger(0, PLOT_ARROW, 233);
   PlotIndexSetInteger(1, PLOT_ARROW, 234);
   PlotIndexSetDouble(0, PLOT_EMPTY_VALUE, EMPTY_VALUE);
   PlotIndexSetDouble(1, PLOT_EMPTY_VALUE, EMPTY_VALUE);
   if(InpRangeHours < 1)
     {
      Print("QNE RangeBreakoutDetector: range duration must be >= 1 hour.");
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
      ArrayInitialize(BufUp, EMPTY_VALUE);
      ArrayInitialize(BufDn, EMPTY_VALUE);
      start = 1;
     }

   for(int i = start; i < rates_total; i++)
     {
      BufUp[i] = EMPTY_VALUE;
      BufDn[i] = EMPTY_VALUE;
     }

   // Evaluate breakout state for each completed bar
   int first = start;
   if(prev_calculated > 0)
      first = rates_total - 1;

   for(int i = first; i < rates_total; i++)
     {
      double rHi = 0.0, rLo = 0.0;
      datetime rStart = 0, rEnd = 0;
      if(!BuildRange(time[i], rHi, rLo, rStart, rEnd))
         continue;

      // Only bars that close after the range window ends can be breakouts
      if(time[i] < rEnd)
         continue;

      if(close[i] > rHi)
         BufUp[i] = high[i] + RangePadding();
      else if(close[i] < rLo)
         BufDn[i] = low[i] - RangePadding();
     }

   if(InpDrawBox)
      DrawTodayBox();

   return(rates_total);
  }
//+------------------------------------------------------------------+
double RangePadding()
  {
   double pt = SymbolInfoDouble(_Symbol, SYMBOL_POINT);
   return(10.0 * pt);
  }
//+------------------------------------------------------------------+
//| Build the high/low of the session window preceding bar time       |
//+------------------------------------------------------------------+
bool BuildRange(const datetime barTime, double &rHi, double &rLo,
                datetime &rStart, datetime &rEnd)
  {
   MqlDateTime dt;
   TimeToStruct(barTime, dt);
   dt.hour = InpRangeStart;
   dt.min  = 0;
   dt.sec  = 0;
   rStart  = StructToTime(dt);
   rEnd    = rStart + (datetime)InpRangeHours * 3600;

   if(rEnd >= barTime)
     {
      // window belongs to the previous day
      rStart -= 86400;
      rEnd   -= 86400;
     }

   MqlRates rates[];
   int copied = CopyRates(_Symbol, InpRangeTF, rStart, rEnd, rates);
   if(copied <= 0)
      return(false);
   rHi = rates[0].high;
   rLo = rates[0].low;
   for(int i = 1; i < copied; i++)
     {
      if(rates[i].high > rHi)
         rHi = rates[i].high;
      if(rates[i].low < rLo)
         rLo = rates[i].low;
     }
   return(true);
  }
//+------------------------------------------------------------------+
//| Draw the current session box as a rectangle object                |
//+------------------------------------------------------------------+
void DrawTodayBox()
  {
   double rHi = 0.0, rLo = 0.0;
   datetime rStart = 0, rEnd = 0;
   datetime now = TimeCurrent();
   if(!BuildRange(now, rHi, rLo, rStart, rEnd))
      return;
   if(rEnd > now)  // window still forming: shift to previous complete window
     {
      rStart -= 86400;
      rEnd   -= 86400;
      if(!BuildRange(rStart, rHi, rLo, rStart, rEnd))
         return;
     }

   string name = "QNE_RB_Box";
   if(ObjectFind(0, name) < 0)
      ObjectCreate(0, name, OBJ_RECTANGLE, 0, rStart, rHi, rEnd, rLo);
   else
     {
      ObjectMove(0, name, 0, rStart, rHi);
      ObjectMove(0, name, 1, rEnd, rLo);
     }
   ObjectSetInteger(0, name, OBJPROP_COLOR, InpBoxColor);
   ObjectSetInteger(0, name, OBJPROP_STYLE, STYLE_DOT);
   ObjectSetInteger(0, name, OBJPROP_WIDTH, 1);
   ObjectSetInteger(0, name, OBJPROP_FILL, false);
   ObjectSetInteger(0, name, OBJPROP_BACK, true);
   ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
  }
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   ObjectDelete(0, "QNE_RB_Box");
   ChartRedraw();
  }
//+------------------------------------------------------------------+
