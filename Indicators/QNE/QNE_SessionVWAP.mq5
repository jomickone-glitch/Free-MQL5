//+------------------------------------------------------------------+
//|                                              QNE_SessionVWAP.mq5  |
//|                       Quantum Forex Engine - Free Tools Library   |
//| Tool 59 / 200 - Session VWAP line (tick-volume weighted)           |
//| Rules: READ-ONLY. No OrderSend. No proprietary QNE math.           |
//+------------------------------------------------------------------+
#property copyright "Quantum Forex Engine - Free Line"
#property link      "https://github.com/jomickone-glitch/Free-MQL5"
#property version   "1.00"
#property indicator_chart_window
#property indicator_buffers 1
#property indicator_plots   1
#property indicator_type1   DRAW_LINE
#property indicator_color1  clrMagenta
#property indicator_width1  2
#property indicator_label1  "Session VWAP"

input int InpSessionHours = 24;  // Session length (hours, server time)

double BufVWAP[];

//+------------------------------------------------------------------+
int OnInit()
  {
   SetIndexBuffer(0, BufVWAP, INDICATOR_DATA);
   PlotIndexSetDouble(0, PLOT_EMPTY_VALUE, EMPTY_VALUE);
   if(InpSessionHours < 1)
     {
      Print("QNE SessionVWAP: session must be >= 1 hour.");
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
      ArrayInitialize(BufVWAP, EMPTY_VALUE);
      start = 1;
     }

   datetime sessionStart = 0;
   for(int i = start; i < rates_total; i++)
     {
      // session reset: hour boundary based on session length
      if(!InSession(time[i], sessionStart) || BufVWAP[i-1] == EMPTY_VALUE)
        {
         sessionStart = time[i] - ((datetime)InpSessionHours * 3600 - 1);
         // approximate: session begins at the start of this bar window
         sessionStart = time[i];
         BufVWAP[i] = close[i];   // first bar of session: plain close
         continue;
        }
      BufVWAP[i] = EMPTY_VALUE;
     }

   // second pass: cumulative VWAP within session
   double cumPV = 0.0, cumV = 0.0;
   for(int i = 1; i < rates_total; i++)
     {
      double tp = (high[i] + low[i] + close[i]) / 3.0;
      double v  = (double)tick_volume[i];
      if(BufVWAP[i] == close[i] && (BufVWAP[i-1] == EMPTY_VALUE || i == 1))
        {
         // session start bar
         cumPV = tp * v;
         cumV  = v;
         BufVWAP[i] = (cumV > 0.0) ? cumPV / cumV : tp;
         continue;
        }
      if(v <= 0.0)
        {
         BufVWAP[i] = (cumV > 0.0) ? cumPV / cumV : tp;
         continue;
        }
      cumPV += tp * v;
      cumV  += v;
      BufVWAP[i] = cumPV / cumV;

      // reset at session boundary (hour multiple of session length)
      MqlDateTime dt;
      TimeToStruct(time[i], dt);
      if(dt.hour % InpSessionHours == 0 && dt.min == 0)
        {
         cumPV = tp * v;
         cumV  = v;
         BufVWAP[i] = cumPV / cumV;
        }
     }

   return(rates_total);
  }
//+------------------------------------------------------------------+
bool InSession(const datetime t, const datetime sessionStart)
  {
   if(sessionStart == 0)
      return(false);
   return(t - sessionStart < (datetime)InpSessionHours * 3600);
  }
//+------------------------------------------------------------------+
