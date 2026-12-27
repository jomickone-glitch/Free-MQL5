//+------------------------------------------------------------------+
//|                  QNE_SymbolCorrelationMeter.mq5                  |
//|              QNE Free Tools Factory - Free tool #34              |
//|       Pearson correlation meter between chart and second symbol  |
//+------------------------------------------------------------------+
#property copyright   "QNE Free Tools Factory"
#property link        "https://github.com/jomickone-glitch/Free-MQL5"
#property version     "1.00"
#property description "Correlation meter: Pearson r of chart symbol vs a second symbol."
#property description "Read-only analysis tool: never sends orders."

#include <QNE/QNEPanel.mqh>

#define UID "QNE_SCM_"

input string InpSecondSymbol = "GBPUSD"; // Second symbol
input int    InpBars         = 100;      // Default lookback bars
input int    InpX            = 12;       // Panel X offset
input int    InpY            = 140;      // Panel Y offset

#define PW    240
#define NLOOK 3

int    g_bars=100;
int    g_look[NLOOK]={50,100,200};

//+------------------------------------------------------------------+
//| Show n/a state on the value and verdict labels                   |
//+------------------------------------------------------------------+
void SetNA()
  {
   QNESetText(UID,"v_val","n/a",QNE_MUTED);
   QNESetText(UID,"v_verdict","-",QNE_MUTED);
   QNERedraw();
  }
//+------------------------------------------------------------------+
//| Compute Pearson correlation of the two close series              |
//+------------------------------------------------------------------+
void Compute()
  {
   string sym2=InpSecondSymbol;
   SymbolSelect(sym2,true);
   if(SymbolInfoDouble(_Symbol,SYMBOL_BID)<=0.0 ||
      SymbolInfoDouble(sym2,SYMBOL_BID)<=0.0)
     {
      SetNA();
      return;
     }
   double a[],b[];
   int na=CopyClose(_Symbol,PERIOD_CURRENT,0,g_bars,a);
   int nb=CopyClose(sym2,PERIOD_CURRENT,0,g_bars,b);
   if(na<g_bars || nb<g_bars || na!=nb || na<2)
     {
      SetNA();
      return;
     }
   double ma=0.0,mb=0.0;
   for(int i=0;i<na;i++)
     {
      ma+=a[i];
      mb+=b[i];
     }
   ma/=na;
   mb/=nb;
   double cov=0.0,va=0.0,vb=0.0;
   for(int i=0;i<na;i++)
     {
      double da=a[i]-ma;
      double db=b[i]-mb;
      cov+=da*db;
      va +=da*da;
      vb +=db*db;
     }
   if(va<=0.0 || vb<=0.0)
     {
      SetNA();
      return;
     }
   double r=cov/MathSqrt(va*vb);
   if(r>1.0)
      r=1.0;
   if(r<-1.0)
      r=-1.0;
   double ar   =MathAbs(r);
   color  c    =QNE_RED;
   string verd ="WEAK";
   if(ar>0.7)
     {
      c    =QNE_GREEN;
      verd =(r>0.0 ? "DIRECT" : "INVERSE");
     }
   else if(ar>=0.4)
     {
      c    =QNE_YELLOW;
      verd ="MIXED";
     }
   QNESetText(UID,"v_val",DoubleToString(r,2),c);
   QNESetText(UID,"v_verdict",verd,c);
   QNERedraw();
  }
//+------------------------------------------------------------------+
//| Build the static panel skeleton                                  |
//+------------------------------------------------------------------+
void BuildPanel()
  {
   int x=InpX,y=InpY;
   int bodyH=150;
   QNEHeader(UID,x,y,PW,"CORRELATION","PAIRS");
   QNERect(UID,"_body",x,y+30,PW,bodyH,QNE_PANEL);
   QNELabel(UID,"v_info",x+12,y+42,_Symbol+" vs "+InpSecondSymbol,QNE_MUTED,8);
   QNELabel(UID,"v_val",x+12,y+62,"n/a",QNE_ACCENT,18);
   QNELabel(UID,"v_verdict",x+150,y+70,"-",QNE_MUTED,11);
   QNELabel(UID,"t_lk",x+12,y+100,"LOOKBACK",QNE_MUTED,8);
   for(int i=0;i<NLOOK;i++)
      QNEButton(UID,"b"+(string)i,x+12+i*72,y+114,66,22,(string)g_look[i]);
   ChartRedraw();
  }
//+------------------------------------------------------------------+
//| Highlight the active lookback button                             |
//+------------------------------------------------------------------+
void SyncButtons()
  {
   for(int i=0;i<NLOOK;i++)
     {
      string nm=QNEName(UID,"b"+(string)i);
      ObjectSetInteger(0,nm,OBJPROP_BGCOLOR,(g_bars==g_look[i]?C'18,52,60':QNE_PANEL));
      ObjectSetInteger(0,nm,OBJPROP_COLOR,(g_bars==g_look[i]?QNE_ACCENT:QNE_MUTED));
      ObjectSetInteger(0,nm,OBJPROP_STATE,false);
     }
  }
//+------------------------------------------------------------------+
int OnInit()
  {
   g_bars=InpBars;
   bool known=false;
   for(int i=0;i<NLOOK;i++)
      if(g_bars==g_look[i])
         known=true;
   if(!known)
      g_bars=100;
   EventSetTimer(5);
   BuildPanel();
   SyncButtons();
   Compute();
   return(INIT_SUCCEEDED);
  }
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   EventKillTimer();
   QNEPrefixDelete(UID);
   ChartRedraw();
  }
//+------------------------------------------------------------------+
void OnTimer()
  {
   Compute();
  }
//+------------------------------------------------------------------+
void OnTick()
  {
  }
//+------------------------------------------------------------------+
void OnChartEvent(const int id,const long &lparam,
                  const double &dparam,const string &sparam)
  {
   for(int i=0;i<NLOOK;i++)
     {
      if(QNEClicked(UID,"b"+(string)i,id,sparam))
        {
         g_bars=g_look[i];
         SyncButtons();
         Compute();
         return;
        }
     }
  }
//+------------------------------------------------------------------+
