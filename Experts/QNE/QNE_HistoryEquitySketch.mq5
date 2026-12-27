//+------------------------------------------------------------------+
//|                  QNE_HistoryEquitySketch.mq5                     |
//|              QNE Free Tools Factory - Free tool #47              |
//|       Daily net P/L bar sketch from closed deal history          |
//+------------------------------------------------------------------+
#property copyright "QNE Free Tools Factory"
#property link      "https://github.com/jomickone-glitch/Free-MQL5"
#property version   "1.00"
#property description "Sketches daily net P/L (profit+swap+commission) from recent closed deals."
#property description "Read-only analysis tool: never sends orders."

#include <QNE\QNEPanel.mqh>

#define UID "QNE_HES_"

input int InpDaysBack = 14;  // calendar days of history to scan
input int InpX        = 12;  // panel X
input int InpY        = 40;  // panel Y

#define PW       260
#define PH       190
#define MAXBARS  14

double g_pnl[MAXBARS];    // net P/L per day, index 0 = today
int    g_days=0;
double g_total=0.0,g_best=0.0,g_worst=0.0;
int    g_best_idx=-1,g_worst_idx=-1,g_pos_days=0;
bool   g_valid=false;

//+------------------------------------------------------------------+
//| Reset accumulated statistics                                      |
//+------------------------------------------------------------------+
void ResetStats()
  {
   g_days=MathMin(MAXBARS,MathMax(1,InpDaysBack));
   for(int i=0;i<MAXBARS;i++)
      g_pnl[i]=0.0;
   g_total=0.0; g_best=0.0; g_worst=0.0;
   g_best_idx=-1; g_worst_idx=-1; g_pos_days=0;
   g_valid=false;
  }
//+------------------------------------------------------------------+
//| Scan closed deals and build the daily net P/L array               |
//+------------------------------------------------------------------+
void Collect()
  {
   ResetStats();
   datetime now=TimeCurrent();
   if(!HistorySelect(now-InpDaysBack*86400,now+60))
      return;
   int deals=HistoryDealsTotal();
   for(int d=0;d<deals;d++)
     {
      ulong ticket=HistoryDealGetTicket(d);
      if(ticket==0)
         continue;
      long entry=HistoryDealGetInteger(ticket,DEAL_ENTRY);
      long type =HistoryDealGetInteger(ticket,DEAL_TYPE);
      if(entry!=DEAL_ENTRY_OUT && entry!=DEAL_ENTRY_INOUT)
         continue;
      if(type!=DEAL_TYPE_BUY && type!=DEAL_TYPE_SELL)
         continue;
      datetime t=(datetime)HistoryDealGetInteger(ticket,DEAL_TIME);
      MqlDateTime dt;
      TimeToStruct(t,dt);
      dt.hour=0; dt.min=0; dt.sec=0;
      datetime day=StructToTime(dt);
      int ago=(int)((now-day)/86400);          // 0 = today
      if(ago<0 || ago>=g_days)
         continue;
      double net=HistoryDealGetDouble(ticket,DEAL_PROFIT)
                +HistoryDealGetDouble(ticket,DEAL_SWAP)
                +HistoryDealGetDouble(ticket,DEAL_COMMISSION);
      g_pnl[ago]+=net;
     }
   g_valid=true;
   for(int i=0;i<g_days;i++)
     {
      g_total+=g_pnl[i];
      if(g_pnl[i]>0.0)
         g_pos_days++;
      if(g_best_idx<0 || g_pnl[i]>g_best)
        {
         g_best=g_pnl[i];
         g_best_idx=i;
        }
      if(g_worst_idx<0 || g_pnl[i]<g_worst)
        {
         g_worst=g_pnl[i];
         g_worst_idx=i;
        }
     }
  }
//+------------------------------------------------------------------+
//| Static panel skeleton                                             |
//+------------------------------------------------------------------+
void Draw()
  {
   QNEHeader(UID,InpX,InpY,PW,"P/L SKETCH","HISTORY");
   QNERect(UID,"_body",InpX,InpY+30,PW,PH,QNE_PANEL);
   QNEButton(UID,"_btn",InpX+PW-88,InpY+40,78,20,"REFRESH");
   //--- chart geometry: baseline mid-way between button row and day labels
   int base=InpY+30+85;
   QNERect(UID,"_base",InpX+10,base,PW-20,1,QNE_BORDER,QNE_BORDER);
   for(int i=0;i<MAXBARS;i++)
     {
      QNERect(UID,"_bar"+string(i),0,0,1,1,QNE_PANEL);
      QNELabel(UID,"_dl"+string(i),0,0,"",QNE_MUTED,7);
     }
   QNELabel(UID,"_best",InpX+10,InpY+30+PH-38,"-",QNE_GREEN,8);
   QNELabel(UID,"_wrst",InpX+135,InpY+30+PH-38,"-",QNE_RED,8);
   QNELabel(UID,"_totl",InpX+10,InpY+30+PH-20,"-",QNE_TEXT,9);
   QNELabel(UID,"_cnt",InpX+135,InpY+30+PH-20,"-",QNE_MUTED,9);
   ChartRedraw();
  }
//+------------------------------------------------------------------+
//| Draw the mini bar chart from the daily array                      |
//+------------------------------------------------------------------+
void PaintBars()
  {
   int left=InpX+10;
   int chart_w=PW-20;
   int base=InpY+30+85;
   int half=50;
   double peak=0.0;
   for(int i=0;i<g_days;i++)
      if(MathAbs(g_pnl[i])>peak)
         peak=MathAbs(g_pnl[i]);
   double bw=(g_days>0)?(double)chart_w/g_days:0.0;
   int    bwi=(int)MathFloor(bw);
   if(bwi<3)
      bwi=3;
   for(int i=0;i<MAXBARS;i++)
     {
      string bs="_bar"+string(i);
      string ls="_dl"+string(i);
      if(i>=g_days || !g_valid || peak<=0.0 || bwi<4)
        {
         QNERect(UID,bs,0,0,1,1,QNE_PANEL);
         QNESetText(UID,ls,"",QNE_MUTED);
         continue;
        }
      int bx=left+(int)MathFloor(i*bw);
      int h=(int)MathRound(MathAbs(g_pnl[i])/peak*half);
      if(g_pnl[i]>=0.0)
        {
         if(h<1) h=1;
         QNERect(UID,bs,bx,base-h,bwi-1,h,QNE_GREEN,QNE_GREEN);
        }
      else
        {
         if(h<1) h=1;
         QNERect(UID,bs,bx,base+1,bwi-1,h,QNE_RED,QNE_RED);
        }
      //--- tiny day-of-month label when bars are wide enough
      MqlDateTime dt;
      TimeToStruct(TimeCurrent()-i*86400,dt);
      string dd=StringFormat("%02d",dt.day);
      if(bwi>=15)
         QNESetText(UID,ls,dd,QNE_MUTED);
      else
         QNESetText(UID,ls,"",QNE_MUTED);
      string nm=QNEName(UID,ls);
      ObjectSetInteger(0,nm,OBJPROP_XDISTANCE,bx+1);
      ObjectSetInteger(0,nm,OBJPROP_YDISTANCE,InpY+30+PH-52);
     }
  }
//+------------------------------------------------------------------+
//| Push summary statistics into the panel                            |
//+------------------------------------------------------------------+
void RefreshStats()
  {
   PaintBars();
   string best="-",wrst="-";
   if(g_valid && g_best_idx>=0)
      best="Best "+StringFormat("d-%d %+.2f",g_best_idx,g_best);
   if(g_valid && g_worst_idx>=0)
      wrst="Worst "+StringFormat("d-%d %+.2f",g_worst_idx,g_worst);
   QNESetText(UID,"_best",best,QNE_GREEN);
   QNESetText(UID,"_wrst",wrst,QNE_RED);
   string tot=g_valid?StringFormat("Net %+.2f",g_total):"n/a";
   QNESetText(UID,"_totl",tot,(g_valid?(g_total>=0.0?QNE_GREEN:QNE_RED):QNE_MUTED));
   string cnt=g_valid?string(g_pos_days)+"/"+string(g_days)+" green days":"n/a";
   QNESetText(UID,"_cnt",cnt,QNE_MUTED);
   QNERedraw();
  }
//+------------------------------------------------------------------+
int OnInit()
  {
   Draw();
   Collect();
   RefreshStats();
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
//| Manual refresh only: history does not change every second         |
//+------------------------------------------------------------------+
void OnTimer()
  {
  }
//+------------------------------------------------------------------+
void OnChartEvent(const int id,const long &lparam,const double &dparam,const string &sparam)
  {
   if(QNEClicked(UID,"_btn",id,sparam))
     {
      Collect();
      RefreshStats();
     }
  }
//+------------------------------------------------------------------+
void OnTick()
  {
  }
//+------------------------------------------------------------------+
