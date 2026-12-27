//+------------------------------------------------------------------+
//|                                   QNE_SymbolSpecifications.mq5  |
//|              QNE Free Tools Factory - Free tool #18              |
//|      Full symbol contract specifications in a compact panel      |
//+------------------------------------------------------------------+
#property copyright "QNE Free Tools Factory"
#property link      "https://github.com/jomickone-glitch/Free-MQL5"
#property version   "1.00"
#property description "Displays contract size, lot limits, stop levels, margin."
#property description "Read-only: queries symbol data, never trades."

#define UID "QNE_SPEC_"
#define PX  12
#define PY  140
#define PW  220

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
   QNEHeader(UID,PX,PY,PW,"Symbol Specs","READ-ONLY");
   QNERect(UID,"_body",PX,PY+30,PW,206,QNE_PANEL);
   int y=PY+40;
   QNELabel(UID,"_l0",PX+10,y,"Digits / Point",QNE_MUTED,9);      y+=20;
   QNELabel(UID,"_l1",PX+10,y,"Spread (pts)",QNE_MUTED,9);        y+=20;
   QNELabel(UID,"_l2",PX+10,y,"Contract size",QNE_MUTED,9);       y+=20;
   QNELabel(UID,"_l3",PX+10,y,"Lot min / step",QNE_MUTED,9);      y+=20;
   QNELabel(UID,"_l4",PX+10,y,"Lot max",QNE_MUTED,9);             y+=20;
   QNELabel(UID,"_l5",PX+10,y,"Stop level",QNE_MUTED,9);          y+=20;
   QNELabel(UID,"_l6",PX+10,y,"Freeze level",QNE_MUTED,9);        y+=20;
   QNELabel(UID,"_l7",PX+10,y,"Margin 1 lot",QNE_MUTED,9);        y+=20;
   QNELabel(UID,"_l8",PX+10,y,"Tick value / size",QNE_MUTED,9);   y+=20;
   QNELabel(UID,"_l9",PX+10,y,"Trading mode",QNE_MUTED,9);
   ChartRedraw();
  }

string TradingModeName(const int m)
  {
   switch(m)
     {
      case SYMBOL_TRADE_MODE_FULL:        return "Full";
      case SYMBOL_TRADE_MODE_DISABLED:    return "Disabled";
      case SYMBOL_TRADE_MODE_LONGONLY:    return "Long only";
      case SYMBOL_TRADE_MODE_SHORTONLY:   return "Short only";
      case SYMBOL_TRADE_MODE_CLOSEONLY:   return "Close only";
     }
   return "?";
  }

void Update()
  {
   int    d=(int)SymbolInfoInteger(_Symbol,SYMBOL_DIGITS);
   double pt=SymbolInfoDouble(_Symbol,SYMBOL_POINT);
   long   spread=SymbolInfoInteger(_Symbol,SYMBOL_SPREAD);
   double contract=SymbolInfoDouble(_Symbol,SYMBOL_TRADE_CONTRACT_SIZE);
   double vmin=SymbolInfoDouble(_Symbol,SYMBOL_VOLUME_MIN);
   double vstep=SymbolInfoDouble(_Symbol,SYMBOL_VOLUME_STEP);
   double vmax=SymbolInfoDouble(_Symbol,SYMBOL_VOLUME_MAX);
   long   stop=SymbolInfoInteger(_Symbol,SYMBOL_TRADE_STOPS_LEVEL);
   long   freeze=SymbolInfoInteger(_Symbol,SYMBOL_TRADE_FREEZE_LEVEL);
   double tv=SymbolInfoDouble(_Symbol,SYMBOL_TRADE_TICK_VALUE);
   double ts=SymbolInfoDouble(_Symbol,SYMBOL_TRADE_TICK_SIZE);
   int    mode=(int)SymbolInfoInteger(_Symbol,SYMBOL_TRADE_MODE);

   double margin=0.0;
   if(!OrderCalcMargin(ORDER_TYPE_BUY,_Symbol,1.0,SymbolInfoDouble(_Symbol,SYMBOL_ASK),margin))
      margin=0.0;

   QNESetText(UID,"_v0",string(d)+" / "+DoubleToString(pt,d),QNE_TEXT);
   QNESetText(UID,"_v1",string(spread),QNE_ACCENT);
   QNESetText(UID,"_v2",DoubleToString(contract,0),QNE_TEXT);
   QNESetText(UID,"_v3",DoubleToString(vmin,2)+" / "+DoubleToString(vstep,2),QNE_TEXT);
   QNESetText(UID,"_v4",DoubleToString(vmax,2),QNE_TEXT);
   QNESetText(UID,"_v5",string(stop)+" pts",QNE_TEXT);
   QNESetText(UID,"_v6",string(freeze)+" pts",QNE_TEXT);
   QNESetText(UID,"_v7",(margin>0?DoubleToString(margin,2):"n/a"),QNE_TEXT);
   QNESetText(UID,"_v8",DoubleToString(tv,2)+" / "+DoubleToString(ts,d),QNE_TEXT);
   QNESetText(UID,"_v9",TradingModeName(mode),QNE_ACCENT);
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
