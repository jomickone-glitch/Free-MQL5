//+------------------------------------------------------------------+
//|                  QNE_VolatilityScanner.mq5                       |
//|              QNE Free Tools Factory - Free tool #31              |
//|       Daily volatility scanner: today vs 5-day average range     |
//+------------------------------------------------------------------+
#property copyright   "QNE Free Tools Factory"
#property link        "https://github.com/jomickone-glitch/Free-MQL5"
#property version     "1.00"
#property description "Volatility scanner: today D1 range vs 5-day average, ranked hot to quiet."
#property description "Read-only analysis tool: never sends orders."

#include <QNE/QNEPanel.mqh>

#define UID "QNE_VSC_"

input string InpSymbols    = "EURUSD,GBPUSD,USDJPY,GBPJPY,XAUUSD"; // Symbols (comma separated)
input int    InpRefreshSec = 5;    // Refresh interval (seconds)
input int    InpX          = 12;   // Panel X offset
input int    InpY          = 140;  // Panel Y offset

#define MAXROWS 6
#define MAXSYM  16
#define PW      340
#define ROWH    22

string g_list[MAXSYM];    // parsed symbol list
int    g_parsed  = 0;     // parsed count
string g_syms[MAXSYM];    // ranked rows (valid symbols only)
int    g_nrows   = 0;
double g_today[MAXSYM];
double g_avg[MAXSYM];
double g_ratio[MAXSYM];

//+------------------------------------------------------------------+
//| Pip size of an arbitrary symbol (10 points on 3/5 digit quotes)  |
//+------------------------------------------------------------------+
double SymPipSize(const string sym)
  {
   int    d =(int)SymbolInfoInteger(sym,SYMBOL_DIGITS);
   double pt=SymbolInfoDouble(sym,SYMBOL_POINT);
   if(pt<=0.0)
      return 0.0;
   if(d==3 || d==5)
      return pt*10.0;
   return pt;
  }
//+------------------------------------------------------------------+
//| Parse the comma separated symbol list                            |
//+------------------------------------------------------------------+
void ParseSymbols()
  {
   g_parsed=0;
   string parts[];
   int n=StringSplit(InpSymbols,',',parts);
   for(int i=0;i<n && g_parsed<MAXSYM;i++)
     {
      string s=parts[i];
      StringTrimLeft(s);
      StringTrimRight(s);
      if(StringLen(s)>0)
        {
         g_list[g_parsed]=s;
         g_parsed++;
        }
     }
  }
//+------------------------------------------------------------------+
//| Measure today D1 range and 5-day average range for one symbol    |
//+------------------------------------------------------------------+
bool Measure(const string sym,const double pip,double &today,double &avg5)
  {
   today=0.0;
   avg5 =0.0;
   if(pip<=0.0)
      return false;
   double hi=iHigh(sym,PERIOD_D1,0);
   double lo=iLow(sym,PERIOD_D1,0);
   if(hi<=0.0 || lo<=0.0 || hi<lo)
      return false;
   today=(hi-lo)/pip;
   double sum=0.0;
   int    ok =0;
   for(int d=1;d<=5;d++)
     {
      double h=iHigh(sym,PERIOD_D1,d);
      double l=iLow(sym,PERIOD_D1,d);
      if(h>0.0 && l>0.0 && h>=l)
        {
         sum+=(h-l)/pip;
         ok++;
        }
     }
   if(ok<=0)
      return false;
   avg5=sum/ok;
   return true;
  }
//+------------------------------------------------------------------+
//| Scan every symbol, rank by today range descending                |
//+------------------------------------------------------------------+
void Compute()
  {
   g_nrows=0;
   string names[MAXSYM];
   double tod[MAXSYM];
   double avg[MAXSYM];
   for(int i=0;i<g_parsed;i++)
     {
      string sym=g_list[i];
      if(!SymbolSelect(sym,true))
         continue;
      if(SymbolInfoDouble(sym,SYMBOL_BID)<=0.0)
         continue;
      double pip=SymPipSize(sym);
      double t=0.0,a5=0.0;
      if(!Measure(sym,pip,t,a5))
         continue;
      names[g_nrows]=sym;
      tod[g_nrows]  =t;
      avg[g_nrows]  =a5;
      g_nrows++;
     }
   //--- selection sort by today range descending
   for(int i=0;i<g_nrows-1;i++)
     {
      int best=i;
      for(int j=i+1;j<g_nrows;j++)
         if(tod[j]>tod[best])
            best=j;
      if(best!=i)
        {
         string tn=names[i]; names[i]=names[best]; names[best]=tn;
         double td=tod[i];   tod[i]=tod[best];     tod[best]=td;
         double ta=avg[i];   avg[i]=avg[best];     avg[best]=ta;
        }
     }
   for(int i=0;i<g_nrows;i++)
     {
      g_syms[i] =names[i];
      g_today[i]=tod[i];
      g_avg[i]  =avg[i];
      g_ratio[i]=(avg[i]>0.0 ? tod[i]/avg[i] : 0.0);
     }
  }
//+------------------------------------------------------------------+
//| Build the static panel skeleton                                  |
//+------------------------------------------------------------------+
void BuildPanel()
  {
   int x=InpX,y=InpY;
   int bodyH=MAXROWS*ROWH+36;
   QNEHeader(UID,x,y,PW,"VOL SCANNER","SCANNER");
   QNERect(UID,"_body",x,y+30,PW,bodyH,QNE_PANEL);
   int hy=y+38;
   QNELabel(UID,"h_sym",x+12,hy,"SYMBOL",QNE_MUTED,8);
   QNELabel(UID,"h_today",x+112,hy,"TODAY",QNE_MUTED,8);
   QNELabel(UID,"h_avg",x+192,hy,"AVG-5D",QNE_MUTED,8);
   QNELabel(UID,"h_ratio",x+272,hy,"RATIO",QNE_MUTED,8);
   int ry=hy+16;
   for(int i=0;i<MAXROWS;i++)
     {
      int ryi=ry+i*ROWH;
      QNELabel(UID,"r_sym"+(string)i,x+12,ryi,"-",QNE_MUTED);
      QNELabel(UID,"r_today"+(string)i,x+112,ryi,"-",QNE_MUTED);
      QNELabel(UID,"r_avg"+(string)i,x+192,ryi,"-",QNE_MUTED);
      QNELabel(UID,"r_ratio"+(string)i,x+272,ryi,"-",QNE_MUTED);
     }
   ChartRedraw();
  }
//+------------------------------------------------------------------+
//| Refresh the ranked rows                                          |
//+------------------------------------------------------------------+
void Update()
  {
   Compute();
   for(int i=0;i<MAXROWS;i++)
     {
      string s_i=(string)i;
      if(i<g_nrows)
        {
         color c=QNE_MUTED;
         if(g_ratio[i]>1.5)
            c=QNE_GREEN;
         else if(g_ratio[i]<0.7)
            c=QNE_RED;
         QNESetText(UID,"r_sym"+s_i,g_syms[i],c);
         QNESetText(UID,"r_today"+s_i,DoubleToString(g_today[i],1),c);
         QNESetText(UID,"r_avg"+s_i,DoubleToString(g_avg[i],1),c);
         QNESetText(UID,"r_ratio"+s_i,DoubleToString(g_ratio[i],2),c);
        }
      else
        {
         QNESetText(UID,"r_sym"+s_i,"-",QNE_MUTED);
         QNESetText(UID,"r_today"+s_i,"-",QNE_MUTED);
         QNESetText(UID,"r_avg"+s_i,"-",QNE_MUTED);
         QNESetText(UID,"r_ratio"+s_i,"-",QNE_MUTED);
        }
     }
   QNERedraw();
  }
//+------------------------------------------------------------------+
int OnInit()
  {
   ParseSymbols();
   int sec=InpRefreshSec;
   if(sec<1)
      sec=1;
   EventSetTimer(sec);
   BuildPanel();
   Update();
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
   Update();
  }
//+------------------------------------------------------------------+
void OnTick()
  {
  }
//+------------------------------------------------------------------+
void OnChartEvent(const int id,const long &lparam,
                  const double &dparam,const string &sparam)
  {
  }
//+------------------------------------------------------------------+
