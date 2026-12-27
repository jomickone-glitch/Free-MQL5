//+------------------------------------------------------------------+
//|                                               QNE_PLCalculator.mq5 |
//|              QNE Free Tools Factory - Free tool #20              |
//|      Floating P/L of all open positions in money and pips        |
//+------------------------------------------------------------------+
#property copyright "QNE Free Tools Factory"
#property link      "https://github.com/jomickone-glitch/Free-MQL5"
#property version   "1.00"
#property description "Aggregates floating profit, pips and margin of open positions."
#property description "Read-only: never opens or closes trades."

#define UID "QNE_PL_"
#define PX  12
#define PY  140
#define PW  210

int OnInit()
  {
   EventSetTimer(1);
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
   QNEHeader(UID,PX,PY,PW,"Floating P/L","READ-ONLY");
   QNERect(UID,"_body",PX,PY+30,PW,150,QNE_PANEL);
   int y=PY+40;
   QNELabel(UID,"_l0",PX+10,y,"Open positions",QNE_MUTED,9); y+=22;
   QNELabel(UID,"_l1",PX+10,y,"Total lots",QNE_MUTED,9);     y+=22;
   QNELabel(UID,"_l2",PX+10,y,"Floating P/L",QNE_MUTED,9);   y+=22;
   QNELabel(UID,"_l3",PX+10,y,"Avg pips",QNE_MUTED,9);       y+=22;
   QNELabel(UID,"_l4",PX+10,y,"Margin used",QNE_MUTED,9);    y+=22;
   QNELabel(UID,"_l5",PX+10,y,"Free margin",QNE_MUTED,9);
   ChartRedraw();
  }

void Update()
  {
   int    n=PositionsTotal();
   int    count=0;
   double lots=0.0,profit=0.0,pips=0.0;

   for(int i=0;i<n;i++)
     {
      ulong ticket=PositionGetTicket(i);
      if(ticket==0)
         continue;
      string sym=PositionGetString(POSITION_SYMBOL);
      if(sym!=_Symbol && _Symbol!="")   // optionally filter to current symbol
         continue;
      count++;
      lots+=PositionGetDouble(POSITION_VOLUME);
      profit+=PositionGetDouble(POSITION_PROFIT)
             +PositionGetDouble(POSITION_SWAP);

      double open=PositionGetDouble(POSITION_PRICE_OPEN);
      double cur =(PositionGetInteger(POSITION_TYPE)==POSITION_TYPE_BUY)
                  ?SymbolInfoDouble(sym,SYMBOL_BID)
                  :SymbolInfoDouble(sym,SYMBOL_ASK);
      long   type=PositionGetInteger(POSITION_TYPE);
      double dist=(type==POSITION_TYPE_BUY)?cur-open:open-cur;
      double pip=QNEPipSize();
      if(pip>0.0)
         pips+=(type==POSITION_TYPE_BUY?dist:dist)/pip*PositionGetDouble(POSITION_VOLUME);
     }

   double margin=AccountInfoDouble(ACCOUNT_MARGIN);
   double free_m=AccountInfoDouble(ACCOUNT_MARGIN_FREE);
   double cur=AccountInfoDouble(ACCOUNT_CURRENCY);

   QNESetText(UID,"_v0",(count>0?string(count):"0"),QNE_TEXT);
   QNESetText(UID,"_v1",DoubleToString(lots,2),QNE_TEXT);
   QNESetText(UID,"_v2",DoubleToString(profit,2)+" "+cur,
              profit>0?QNE_GREEN:(profit<0?QNE_RED:QNE_TEXT));
   QNESetText(UID,"_v3",(count>0?DoubleToString(pips/count,1)+" p":"--"),QNE_ACCENT);
   QNESetText(UID,"_v4",DoubleToString(margin,2),QNE_TEXT);
   QNESetText(UID,"_v5",DoubleToString(free_m,2),QNE_TEXT);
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
