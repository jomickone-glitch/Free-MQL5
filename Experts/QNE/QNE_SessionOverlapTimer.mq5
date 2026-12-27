//+------------------------------------------------------------------+
//|                  QNE_SessionOverlapTimer.mq5                     |
//|              QNE Free Tools Factory - Free tool #32              |
//|       Session open/closed board + London-New York overlap timer  |
//+------------------------------------------------------------------+
#property copyright   "QNE Free Tools Factory"
#property link        "https://github.com/jomickone-glitch/Free-MQL5"
#property version     "1.00"
#property description "Session clock: Sydney/Tokyo/London/New York status and overlap countdown."
#property description "Read-only analysis tool: never sends orders."

#include <QNE/QNEPanel.mqh>

#define UID "QNE_SOT_"

input int InpSydneyOpen  = 22;  // Sydney open hour (UTC)
input int InpSydneyClose = 7;   // Sydney close hour (UTC)
input int InpTokyoOpen   = 0;   // Tokyo open hour (UTC)
input int InpTokyoClose  = 9;   // Tokyo close hour (UTC)
input int InpLondonOpen  = 7;   // London open hour (UTC)
input int InpLondonClose = 16;  // London close hour (UTC)
input int InpNYOpen      = 12;  // New York open hour (UTC)
input int InpNYClose     = 21;  // New York close hour (UTC)
input int InpX           = 12;  // Panel X offset
input int InpY           = 140; // Panel Y offset

#define NSESS 4
#define PW    250

string g_name[NSESS]={"SYDNEY","TOKYO","LONDON","NEW YORK"};
int    g_open[NSESS];
int    g_close[NSESS];

//+------------------------------------------------------------------+
//| Normalize an hour value into 0..23                               |
//+------------------------------------------------------------------+
int ClampHour(const int h)
  {
   return ((h%24)+24)%24;
  }
//+------------------------------------------------------------------+
//| Is a session open at a given hour (handles wrap-around)?         |
//+------------------------------------------------------------------+
bool IsSessionOpen(const int hour,const int openH,const int closeH)
  {
   int o=ClampHour(openH);
   int c=ClampHour(closeH);
   if(o==c)
      return false;
   if(o<c)
      return (hour>=o && hour<c);
   return (hour>=o || hour<c);
  }
//+------------------------------------------------------------------+
//| Are London (idx 2) AND New York (idx 3) both open?               |
//+------------------------------------------------------------------+
bool BothOverlap(const int hour)
  {
   return (IsSessionOpen(hour,g_open[2],g_close[2]) &&
           IsSessionOpen(hour,g_open[3],g_close[3]));
  }
//+------------------------------------------------------------------+
//| Seconds until London AND New York are both open simultaneously   |
//| Returns -1 when the overlap is active right now, -2 if none      |
//+------------------------------------------------------------------+
int NextOverlapSeconds(const int hour,const int minute,const int sec)
  {
   if(BothOverlap(hour))
      return -1;
   int nowMin=hour*60+minute;
   for(int m=1;m<=1440;m++)
     {
      int t=(nowMin+m)%1440;
      if(BothOverlap(t/60))
         return m*60-sec;
     }
   return -2;
  }
//+------------------------------------------------------------------+
//| Format a second count as HH:MM:SS                                |
//+------------------------------------------------------------------+
string FormatHMS(const int total)
  {
   if(total<0)
      return "00:00:00";
   int h=total/3600;
   int m=(total%3600)/60;
   int s=total%60;
   return StringFormat("%02d:%02d:%02d",h,m,s);
  }
//+------------------------------------------------------------------+
//| Build the static panel skeleton                                  |
//+------------------------------------------------------------------+
void BuildPanel()
  {
   int x=InpX,y=InpY;
   int bodyH=NSESS*26+96;
   QNEHeader(UID,x,y,PW,"SESSIONS","OVERLAP");
   QNERect(UID,"_body",x,y+30,PW,bodyH,QNE_PANEL);
   int ry=y+44;
   for(int i=0;i<NSESS;i++)
     {
      QNELabel(UID,"s_name"+(string)i,x+12,ry,g_name[i],QNE_TEXT);
      QNELabel(UID,"s_stat"+(string)i,x+130,ry,"-",QNE_MUTED);
      ry+=26;
     }
   QNELabel(UID,"t_gmt",x+12,ry+6,"UTC",QNE_MUTED,8);
   QNELabel(UID,"v_gmt",x+130,ry+6,"n/a",QNE_MUTED,9);
   QNELabel(UID,"t_ovl",x+12,ry+30,"NEXT OVERLAP",QNE_MUTED,8);
   QNELabel(UID,"v_ovl",x+12,ry+46,"n/a",QNE_ACCENT,12);
   ChartRedraw();
  }
//+------------------------------------------------------------------+
//| Refresh session status and the overlap countdown                 |
//+------------------------------------------------------------------+
void Update()
  {
   datetime gmt=TimeGMT();
   MqlDateTime dt;
   TimeToStruct(gmt,dt);
   for(int i=0;i<NSESS;i++)
     {
      if(IsSessionOpen(dt.hour,g_open[i],g_close[i]))
         QNESetText(UID,"s_stat"+(string)i,"OPEN",QNE_GREEN);
      else
         QNESetText(UID,"s_stat"+(string)i,"CLOSED",QNE_RED);
     }
   QNESetText(UID,"v_gmt",StringFormat("%02d:%02d:%02d",dt.hour,dt.min,dt.sec),QNE_TEXT);
   int cd=NextOverlapSeconds(dt.hour,dt.min,dt.sec);
   if(cd==-1)
      QNESetText(UID,"v_ovl","ACTIVE NOW",QNE_ACCENT);
   else if(cd==-2 || cd<0)
      QNESetText(UID,"v_ovl","n/a",QNE_MUTED);
   else
      QNESetText(UID,"v_ovl",FormatHMS(cd),QNE_YELLOW);
   QNERedraw();
  }
//+------------------------------------------------------------------+
int OnInit()
  {
   g_open[0]=InpSydneyOpen;  g_close[0]=InpSydneyClose;
   g_open[1]=InpTokyoOpen;   g_close[1]=InpTokyoClose;
   g_open[2]=InpLondonOpen;  g_close[2]=InpLondonClose;
   g_open[3]=InpNYOpen;      g_close[3]=InpNYClose;
   EventSetTimer(1);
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
