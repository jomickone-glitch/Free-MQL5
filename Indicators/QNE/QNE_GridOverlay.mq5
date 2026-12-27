//+------------------------------------------------------------------+
//|                                               QNE_GridOverlay.mq5 |
//|                       Quantum Forex Engine - Free Tools Library   |
//| Tool 58 / 200 - Percentage grid overlay from a reference price     |
//| Rules: READ-ONLY. No OrderSend. No proprietary QNE math.           |
//+------------------------------------------------------------------+
#property copyright "Quantum Forex Engine - Free Line"
#property link      "https://github.com/jomickone-glitch/Free-MQL5"
#property version   "1.00"
#property indicator_chart_window
#property indicator_buffers 0
#property indicator_plots   0

enum ENUM_GRID_REF
  {
   GRID_REF_CURRENT = 0,   // Current price
   GRID_REF_DAILY   = 1,   // Daily open
   GRID_REF_MANUAL  = 2    // Manual price
  };

input ENUM_GRID_REF InpRef     = GRID_REF_CURRENT; // Reference price
input double        InpManual  = 0.0;              // Manual price (if manual ref)
input double        InpStepPct = 0.50;             // Grid step (%)
input int           InpLinesUp = 6;                // Lines above reference
input int           InpLinesDn = 6;                // Lines below reference
input color         InpColor   = clrSlateGray;
input bool          InpShowPct = true;             // Label lines with %

//+------------------------------------------------------------------+
int OnInit()
  {
   if(InpStepPct <= 0.0 || (InpLinesUp + InpLinesDn) > 30)
     {
      Print("QNE GridOverlay: step must be > 0 and total lines <= 30.");
      return(INIT_PARAMETERS_INCORRECT);
     }
   return(INIT_SUCCEEDED);
  }
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   ObjectsDeleteAll(0, "QNE_GRID_");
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
   if(rates_total < 2)
      return(0);

   double ref = 0.0;
   switch(InpRef)
     {
      case GRID_REF_CURRENT: ref = close[rates_total-1]; break;
      case GRID_REF_DAILY:
        {
         MqlRates r[];
         if(CopyRates(_Symbol, PERIOD_D1, 0, 1, r) == 1)
            ref = r[0].open;
         break;
        }
      case GRID_REF_MANUAL: ref = InpManual; break;
     }
   if(ref <= 0.0)
      return(0);

   datetime t1 = time[0];
   datetime t2 = time[rates_total-1];

   for(int k = -InpLinesDn; k <= InpLinesUp; k++)
     {
      if(k == 0)
         continue;
      double pct = InpStepPct * k;
      double price = ref * (1.0 + pct / 100.0);
      string name = "QNE_GRID_" + (string)k;
      if(ObjectFind(0, name) < 0)
         ObjectCreate(0, name, OBJ_TREND, 0, t1, price, t2, price);
      else
        {
         ObjectMove(0, name, 0, t1, price);
         ObjectMove(0, name, 1, t2, price);
        }
      ObjectSetInteger(0, name, OBJPROP_COLOR, InpColor);
      ObjectSetInteger(0, name, OBJPROP_STYLE, STYLE_DOT);
      ObjectSetInteger(0, name, OBJPROP_RAY_RIGHT, true);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);

      if(InpShowPct)
        {
         string tx = name + "_t";
         if(ObjectFind(0, tx) < 0)
            ObjectCreate(0, tx, OBJ_TEXT, 0, t2, price);
         ObjectSetString(0, tx, OBJPROP_TEXT, (pct > 0 ? "+" : "") + DoubleToString(pct, 2) + "%");
         ObjectSetInteger(0, tx, OBJPROP_COLOR, InpColor);
         ObjectSetInteger(0, tx, OBJPROP_FONTSIZE, 7);
         ObjectSetInteger(0, tx, OBJPROP_SELECTABLE, false);
         ObjectSetInteger(0, tx, OBJPROP_HIDDEN, true);
        }
     }
   return(rates_total);
  }
//+------------------------------------------------------------------+
