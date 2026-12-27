//+------------------------------------------------------------------+
//|                                       QNE_MarketWatchSnapshot.mq5 |
//|              QNE Free Tools Factory - Free tool #30              |
//|   Live scanner of Market Watch: spread + status of all symbols   |
//+------------------------------------------------------------------+
#property copyright "QNE Free Tools Factory"
#property link      "https://github.com/jomickone-glitch/Free-MQL5"
#property version   "1.00"
#property description "Scans every Market Watch symbol and ranks them by spread."
#property description "Read-only detector: shows data, never trades."

#define UID "QNE_MWS_"
#define PX  12
#define PY  140
#define PW  260
#define MAXROW 8

int OnInit()
  {
   EventSetTimer(3);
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
   QNEHeader(UID,PX,PY,PW,"MarketWatch Scan","DETECTOR");
   QNERect(UID,"_body",PX,PY+30,PW,30+MAXROW*18+18,QNE_PANEL);
   QNELabel(UID,"_h",PX+10,PY+38,"SYMBOL            SPREAD    BID",QNE_MUTED,8);
   for(int i=0;i<MAXROW;i++)
      QNELabel(UID,"_r"+string(i),PX+10,PY+56+i*18,"",QNE_TEXT,8);
   QNELabel(UID,"_f",PX+10,PY+56+MAXROW*18,"",QNE_MUTED,8);
   ChartRedraw();
  }

int OnCompare(const void &i,const void &j)
  {
   return 0;   // placeholder; real sort done with a simple insertion below
  }

void Update()
  {
   int total=SymbolsTotal(true);
   if(total<=0)
      return;

   // gather spreads (insertion sort keeps small arrays cheap)
   string syms[];
   long   spr[];
   double bids[];
   ArrayResize(syms,total);
   ArrayResize(spr,total);
   ArrayResize(bids,total);

   int n=0;
   for(int i=0;i<total;i++)
     {
      string s=SymbolName(i,true);
      long   sp=SymbolInfoInteger(s,SYMBOL_SPREAD);
      double bid=SymbolInfoDouble(s,SYMBOL_BID);
      if(bid<=0.0)
         continue;                 // not quoted -> skip
      // insertion sort by spread
      int k=n-1;
      while(k>=0 && spr[k]>sp)
        {
         syms[k+1]=syms[k]; spr[k+1]=spr[k]; bids[k+1]=bids[k];
         k--;
        }
      syms[k+1]=s; spr[k+1]=sp; bids[k+1]=bid;
      n++;
     }

   for(int i=0;i<MAXROW;i++)
     {
      string txt="";
      if(i<n)
         txt=StringFormat("%-12s %6d  %s",syms[i],spr[i],
                          DoubleToString(bids[i],SymbolInfoInteger(syms[i],SYMBOL_DIGITS)));
      color c=(i==0 && n>0)?QNE_GREEN:QNE_TEXT;
      QNESetText(UID,"_r"+string(i),txt,c);
     }
   QNESetText(UID,"_f",string(n)+" symbols quoted | best spread first",QNE_MUTED);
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
