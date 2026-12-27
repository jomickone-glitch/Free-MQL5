//+------------------------------------------------------------------+
//|                    QNE_TradeSessionStats.mq5                     |
//|              QNE Free Tools Factory - Free tool #46              |
//|       Session activity statistics from H1 bars (approximate)     |
//+------------------------------------------------------------------+
#property copyright "QNE Free Tools Factory"
#property link      "https://github.com/jomickone-glitch/Free-MQL5"
#property version   "1.00"
#property description "Trading session statistics: H1 bar count, average and max range per session."
#property description "Read-only analysis tool: never sends orders. Approximate statistics based on H1 bars."

#include <QNE\QNEPanel.mqh>

#define UID "QNE_TSS_"

//--- session windows in UTC hours (open hour inclusive, close hour exclusive)
input int InpSydneyOpen       = 22;   // Sydney open (UTC hour)
input int InpSydneyClose      = 7;    // Sydney close (UTC hour)
input int InpTokyoOpen        = 0;    // Tokyo open (UTC hour)
input int InpTokyoClose       = 9;    // Tokyo close (UTC hour)
input int InpLondonOpen       = 7;    // London open (UTC hour)
input int InpLondonClose      = 16;   // London close (UTC hour)
input int InpNewYorkOpen      = 12;   // New York open (UTC hour)
input int InpNewYorkClose     = 21;   // New York close (UTC hour)
input int InpDaysBack         = 10;   // days of H1 history to scan
input int InpServerGMTOffset  = 0;    // server time = UTC + offset hours
input int InpX                = 12;   // panel X
input int InpY                = 40;   // panel Y

#define PW    300
#define ROWS  4

string g_names[ROWS];
int    g_open[ROWS];
int    g_close[ROWS];
int    g_bars[ROWS];
double g_avg[ROWS];
double g_max[ROWS];
double g_overall_avg=0.0;
bool   g_valid=false;

//+------------------------------------------------------------------+
//| Is a UTC hour inside a session window (handles midnight wrap)?    |
//+------------------------------------------------------------------+
bool InSession(const int hour,const int open,const int close)
  {
   if(open==close)
      return false;
   if(open<close)
      return (hour>=open && hour<close);
   return (hour>=open || hour<close);
  }
//+------------------------------------------------------------------+
//| Recompute per-session statistics from H1 history                  |
//+------------------------------------------------------------------+
void Compute()
  {
   g_valid=false;
   g_overall_avg=0.0;
   for(int i=0;i<ROWS;i++)
     {
      g_bars[i]=0;
      g_avg[i]=0.0;
      g_max[i]=0.0;
     }
   int need=MathMax(1,InpDaysBack)*24;
   MqlRates rates[];
   int copied=CopyRates(_Symbol,PERIOD_H1,TimeCurrent()-need*3600,TimeCurrent()+60,rates);
   if(copied<=0)
      return;
   double pip=QNEPipSize();
   if(pip<=0.0)
      return;
   double sum=0.0;
   int    total=0;
   for(int b=0;b<copied;b++)
     {
      MqlDateTime dt;
      TimeToStruct(rates[b].time,dt);
      int utc=(dt.hour-InpServerGMTOffset)%24;
      if(utc<0)
         utc+=24;
      double rng=(rates[b].high-rates[b].low)/pip;
      sum+=rng;
      total++;
      for(int s=0;s<ROWS;s++)
        {
         if(InSession(utc,g_open[s],g_close[s]))
           {
            g_bars[s]++;
            g_avg[s]+=rng;
            if(rng>g_max[s])
               g_max[s]=rng;
           }
        }
     }
   for(int s=0;s<ROWS;s++)
     {
      if(g_bars[s]>0)
         g_avg[s]/=g_bars[s];
      else
         g_avg[s]=0.0;
     }
   if(total>0)
      g_overall_avg=sum/total;
   g_valid=true;
  }
//+------------------------------------------------------------------+
//| Static panel skeleton                                             |
//+------------------------------------------------------------------+
void Draw()
  {
   int ph=30+16+ROWS*26+12;
   QNEHeader(UID,InpX,InpY,PW,"SESSION STATS","STATS");
   QNERect(UID,"_body",InpX,InpY+30,PW,ph-30,QNE_PANEL);
   QNELabel(UID,"_h1",InpX+10,InpY+36,"SESSION",QNE_MUTED,7);
   QNELabel(UID,"_h2",InpX+120,InpY+36,"BARS",QNE_MUTED,7);
   QNELabel(UID,"_h3",InpX+162,InpY+36,"AVG P",QNE_MUTED,7);
   QNELabel(UID,"_h4",InpX+228,InpY+36,"MAX P",QNE_MUTED,7);
   int y=InpY+52;
   for(int i=0;i<ROWS;i++)
     {
      QNELabel(UID,"_nm"+string(i),InpX+10,y,g_names[i],QNE_MUTED,9);
      QNELabel(UID,"_br"+string(i),InpX+120,y,"-",QNE_TEXT,9);
      QNELabel(UID,"_av"+string(i),InpX+162,y,"-",QNE_MUTED,9);
      QNELabel(UID,"_mx"+string(i),InpX+228,y,"-",QNE_YELLOW,9);
      y+=26;
     }
   QNELabel(UID,"_note",InpX+10,y+2,"H1 approximation, last "+string(InpDaysBack)+" days",QNE_MUTED,7);
   ChartRedraw();
  }
//+------------------------------------------------------------------+
//| Push computed values into the row labels                          |
//+------------------------------------------------------------------+
void RefreshRows()
  {
   for(int i=0;i<ROWS;i++)
     {
      string br=(g_valid && g_bars[i]>0)?string(g_bars[i]):"n/a";
      QNESetText(UID,"_br"+string(i),br,QNE_TEXT);
      string av=(g_valid && g_bars[i]>0)?DoubleToString(g_avg[i],1):"n/a";
      color avc=(g_valid && g_bars[i]>0 && g_overall_avg>0.0 && g_avg[i]>g_overall_avg)
                ?QNE_GREEN:QNE_MUTED;
      QNESetText(UID,"_av"+string(i),av,avc);
      string mx=(g_valid && g_bars[i]>0)?DoubleToString(g_max[i],1):"n/a";
      QNESetText(UID,"_mx"+string(i),mx,QNE_YELLOW);
     }
   QNERedraw();
  }
//+------------------------------------------------------------------+
int OnInit()
  {
   g_names[0]="SYDNEY";  g_open[0]=InpSydneyOpen;  g_close[0]=InpSydneyClose;
   g_names[1]="TOKYO";   g_open[1]=InpTokyoOpen;   g_close[1]=InpTokyoClose;
   g_names[2]="LONDON";  g_open[2]=InpLondonOpen;  g_close[2]=InpLondonClose;
   g_names[3]="NEW YORK";g_open[3]=InpNewYorkOpen; g_close[3]=InpNewYorkClose;
   Draw();
   Compute();
   RefreshRows();
   EventSetTimer(1);
   return INIT_SUCCEEDED;
  }
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   EventKillTimer();
   QNEPrefixDelete(UID);
   ChartRedraw();
  }
//+------------------------------------------------------------------+
//| Refresh statistics once a minute (H1 data moves slowly)           |
//+------------------------------------------------------------------+
void OnTimer()
  {
   static int tick=0;
   tick++;
   if(tick%60!=0)
      return;
   Compute();
   RefreshRows();
  }
//+------------------------------------------------------------------+
void OnTick()
  {
  }
//+------------------------------------------------------------------+
