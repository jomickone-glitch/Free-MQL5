//+------------------------------------------------------------------+
//|                                         QNE_SwapRatesViewer.mq5 |
//|              QNE Free Tools Factory - Free tool #17              |
//|          Overnight swap rates viewer for the current symbol      |
//+------------------------------------------------------------------+
#property copyright "QNE Free Tools Factory"
#property link      "https://github.com/jomickone-glitch/Free-MQL5"
#property version   "1.00"
#property description "Shows swap long / swap short and the triple-swap day."
#property description "Read-only: displays broker data, never trades."

#define UID "QNE_SWAP_"
#define PX  12
#define PY  140
#define PW  210

int OnInit()
  {
   EventSetTimer(5);
   Draw();
   Update();
   return INIT_SUCCEEDED;
  }

void OnDeinit(const int reason)
  {
   EventKillTimer();
   QNEPrefixDelete(UID);
   ChartRedraw();
  }

void Draw()
  {
   QNEHeader(UID,PX,PY,PW,"Swap Rates","READ-ONLY");
   QNERect(UID,"_body",PX,PY+30,PW,150,QNE_PANEL);
   int y=PY+40;
   QNELabel(UID,"_l0",PX+10,y,"Swap long (pts)",QNE_MUTED,9);   y+=22;
   QNELabel(UID,"_l1",PX+10,y,"Swap short (pts)",QNE_MUTED,9); y+=22;
   QNELabel(UID,"_l2",PX+10,y,"Night cost long",QNE_MUTED,9);  y+=22;
   QNELabel(UID,"_l3",PX+10,y,"Night cost short",QNE_MUTED,9); y+=22;
   QNELabel(UID,"_l4",PX+10,y,"Triple-swap day",QNE_MUTED,9);  y+=22;
   QNELabel(UID,"_l5",PX+10,y,"Swap mode",QNE_MUTED,9);
   ChartRedraw();
  }

string SwapModeName(const int mode)
  {
   switch(mode)
     {
      case SYMBOL_SWAP_MODE_POINTS:      return "Points";
      case SYMBOL_SWAP_MODE_CURRENCY:    return "Currency";
      case SYMBOL_SWAP_MODE_INTEREST_CURRENT:
      case SYMBOL_SWAP_MODE_INTEREST_OPEN:  return "% interest";
      case SYMBOL_SWAP_MODE_DISABLED:    return "Disabled";
     }
   return "Other";
  }

string DayName(const int dow)
  {
   switch(dow)
     {
      case 1: return "Monday";
      case 2: return "Tuesday";
      case 3: return "Wednesday";
      case 4: return "Thursday";
      case 5: return "Friday";
      case 6: return "Saturday";
      case 0: return "Sunday";
     }
   return "?";
  }

void Update()
  {
   double swap_l=SymbolInfoDouble(_Symbol,SYMBOL_SWAP_LONG);
   double swap_s=SymbolInfoDouble(_Symbol,SYMBOL_SWAP_SHORT);
   int mode=(int)SymbolInfoInteger(_Symbol,SYMBOL_SWAP_MODE);
   int tday=(int)SymbolInfoInteger(_Symbol,SYMBOL_SWAP_ROLLOVER3DAYS);

   // Estimated nightly cost per 1.0 lot (points mode): swap points x tick value
   double tick_value=SymbolInfoDouble(_Symbol,SYMBOL_TRADE_TICK_VALUE);
   double cost_l=swap_l*tick_value;
   double cost_s=swap_s*tick_value;

   QNESetText(UID,"_v0",DoubleToString(swap_l,1),swap_l>=0?QNE_GREEN:QNE_RED);
   QNESetText(UID,"_v1",DoubleToString(swap_s,1),swap_s>=0?QNE_GREEN:QNE_RED);
   QNESetText(UID,"_v2",(mode==SYMBOL_SWAP_MODE_POINTS?DoubleToString(cost_l,2):"n/a"),QNE_TEXT);
   QNESetText(UID,"_v3",(mode==SYMBOL_SWAP_MODE_POINTS?DoubleToString(cost_s,2):"n/a"),QNE_TEXT);
   QNESetText(UID,"_v4",DayName(tday),QNE_ACCENT);
   QNESetText(UID,"_v5",SwapModeName(mode),QNE_TEXT);
   QNERedraw();
  }

void OnTimer()
  {
   Update();
  }

void OnTick()
  {
   Update();
  }
//+------------------------------------------------------------------+
