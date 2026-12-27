//+------------------------------------------------------------------+
//|                     QNE_RiskLimitsPanel.mq5                      |
//|              QNE Free Tools Factory - Free tool #49              |
//|       Live risk limit monitor: positions, lots, daily loss       |
//+------------------------------------------------------------------+
#property copyright "QNE Free Tools Factory"
#property link      "https://github.com/jomickone-glitch/Free-MQL5"
#property version   "1.00"
#property description "Usage bars for open positions, total lots and daily loss limit."
#property description "Read-only analysis tool: never sends orders. Pure monitoring, blocks nothing."

#include <QNE\QNEPanel.mqh>

#define UID "QNE_RLP_"

input double InpDailyLossLimitPct = 2.0;  // daily loss limit (% of balance)
input int    InpMaxPositions     = 5;     // max open positions
input double InpMaxTotalLots     = 5.0;   // max total open lots
input int    InpX                = 12;    // panel X
input int    InpY                = 40;    // panel Y

#define PW      340
#define BAR_W   200
#define BAR_H   14

int    g_count=0;
double g_lots=0.0,g_float=0.0,g_realized=0.0,g_combined=0.0;
double g_limit_amount=0.0;
double g_r1=0.0,g_r2=0.0,g_r3=0.0;
color  g_c1=QNE_GREEN,g_c2=QNE_GREEN,g_c3=QNE_GREEN;
int    g_verdict=0;   // 0 SAFE, 1 WARNING, 2 LIMIT REACHED

//+------------------------------------------------------------------+
//| Usage color from ratio                                            |
//+------------------------------------------------------------------+
color UsageColor(const double r)
  {
   if(r>=0.8)
      return QNE_RED;
   if(r>=0.5)
      return QNE_YELLOW;
   return QNE_GREEN;
  }
//+------------------------------------------------------------------+
//| Static panel skeleton                                             |
//+------------------------------------------------------------------+
void Draw()
  {
   int ph=30+3*34+34;
   QNEHeader(UID,InpX,InpY,PW,"RISK LIMITS","GUARD");
   QNERect(UID,"_body",InpX,InpY+30,PW,ph-30,QNE_PANEL);
   QNELabel(UID,"_t1",InpX+10,InpY+42,"POSITIONS",QNE_MUTED,8);
   QNERect(UID,"_o1",InpX+10,InpY+56,BAR_W,BAR_H,QNE_BG);
   QNERect(UID,"_i1",InpX+11,InpY+57,1,BAR_H-2,QNE_GREEN,QNE_GREEN);
   QNELabel(UID,"_v1",InpX+10+BAR_W+12,InpY+58,"-",QNE_TEXT,8);
   QNELabel(UID,"_t2",InpX+10,InpY+76,"TOTAL LOTS",QNE_MUTED,8);
   QNERect(UID,"_o2",InpX+10,InpY+90,BAR_W,BAR_H,QNE_BG);
   QNERect(UID,"_i2",InpX+11,InpY+91,1,BAR_H-2,QNE_GREEN,QNE_GREEN);
   QNELabel(UID,"_v2",InpX+10+BAR_W+12,InpY+92,"-",QNE_TEXT,8);
   QNELabel(UID,"_t3",InpX+10,InpY+110,"DAY LOSS",QNE_MUTED,8);
   QNERect(UID,"_o3",InpX+10,InpY+124,BAR_W,BAR_H,QNE_BG);
   QNERect(UID,"_i3",InpX+11,InpY+125,1,BAR_H-2,QNE_GREEN,QNE_GREEN);
   QNELabel(UID,"_v3",InpX+10+BAR_W+12,InpY+128,"-",QNE_TEXT,7);
   QNELabel(UID,"_verdict",InpX+10,InpY+150,"SAFE",QNE_GREEN,11);
   QNELabel(UID,"_note",InpX+120,InpY+153,"monitoring only - blocks nothing",QNE_MUTED,7);
   ChartRedraw();
  }
//+------------------------------------------------------------------+
//| Read open positions and today's realized P/L (read-only)          |
//+------------------------------------------------------------------+
void Collect()
  {
   g_count=0;
   g_lots=0.0;
   g_float=0.0;
   for(int i=0;i<PositionsTotal();i++)
     {
      ulong ticket=PositionGetTicket(i);
      if(ticket==0)
         continue;
      g_count++;
      g_lots+=PositionGetDouble(POSITION_VOLUME);
      g_float+=PositionGetDouble(POSITION_PROFIT);
     }
   //--- start of current server day
   datetime now=TimeCurrent();
   MqlDateTime dt;
   TimeToStruct(now,dt);
   dt.hour=0; dt.min=0; dt.sec=0;
   datetime day_start=StructToTime(dt);
   g_realized=0.0;
   if(HistorySelect(day_start,now+60))
     {
      int deals=HistoryDealsTotal();
      for(int d=0;d<deals;d++)
        {
         ulong ticket=HistoryDealGetTicket(d);
         if(ticket==0)
            continue;
         long entry=HistoryDealGetInteger(ticket,DEAL_ENTRY);
         if(entry!=DEAL_ENTRY_OUT && entry!=DEAL_ENTRY_INOUT)
            continue;
         g_realized+=HistoryDealGetDouble(ticket,DEAL_PROFIT)
                    +HistoryDealGetDouble(ticket,DEAL_SWAP)
                    +HistoryDealGetDouble(ticket,DEAL_COMMISSION);
        }
     }
   g_combined=g_float+g_realized;
   double bal=AccountInfoDouble(ACCOUNT_BALANCE);
   g_limit_amount=(bal>0.0)?bal*InpDailyLossLimitPct/100.0:0.0;
   g_r1=(InpMaxPositions>0)?(double)g_count/InpMaxPositions:0.0;
   g_r2=(InpMaxTotalLots>0.0)?g_lots/InpMaxTotalLots:0.0;
   g_r3=(g_limit_amount>0.0)?MathMax(0.0,-g_combined)/g_limit_amount:0.0;
   if(g_r1>1.0) g_r1=1.0;
   if(g_r2>1.0) g_r2=1.0;
   if(g_r3>1.0) g_r3=1.0;
   g_c1=UsageColor(g_r1);
   g_c2=UsageColor(g_r2);
   g_c3=UsageColor(g_r3);
   double mr=MathMax(g_r1,MathMax(g_r2,g_r3));
   if(mr>=1.0)
      g_verdict=2;
   else if(mr>=0.8)
      g_verdict=1;
   else
      g_verdict=0;
  }
//+------------------------------------------------------------------+
//| Inner bar width in pixels from a usage ratio (0..1)               |
//+------------------------------------------------------------------+
int BarWidth(const double r)
  {
   int w=(int)MathRound(r*(BAR_W-2));
   if(r>0.0 && w<1)
      w=1;
   if(w<0)
      w=0;
   return w;
  }
//+------------------------------------------------------------------+
//| Push values into bars and labels                                  |
//+------------------------------------------------------------------+
void Refresh()
  {
   Collect();
   double pct_balance=(AccountInfoDouble(ACCOUNT_BALANCE)>0.0)
                      ?(-g_combined)/AccountInfoDouble(ACCOUNT_BALANCE)*100.0:0.0;
   int w1=BarWidth(g_r1);
   int w2=BarWidth(g_r2);
   int w3=BarWidth(g_r3);
   QNERect(UID,"_i1",InpX+11,InpY+57,w1,BAR_H-2,g_c1,g_c1);
   QNESetText(UID,"_v1",string(g_count)+"/"+string(InpMaxPositions)+" positions",g_c1);
   QNERect(UID,"_i2",InpX+11,InpY+91,w2,BAR_H-2,g_c2,g_c2);
   QNESetText(UID,"_v2",DoubleToString(g_lots,1)+"/"+DoubleToString(InpMaxTotalLots,1)+" lots",g_c2);
   QNERect(UID,"_i3",InpX+11,InpY+125,w3,BAR_H-2,g_c3,g_c3);
   QNESetText(UID,"_v3","floating "+DoubleToString(pct_balance,1)+"% / limit "+DoubleToString(InpDailyLossLimitPct,1)+"%",g_c3);
   string v="SAFE";
   color vc=QNE_GREEN;
   if(g_verdict==2)
     {
      v="LIMIT REACHED";
      vc=QNE_RED;
     }
   else if(g_verdict==1)
     {
      v="WARNING";
      vc=QNE_YELLOW;
     }
   QNESetText(UID,"_verdict",v,vc);
   QNERedraw();
  }
//+------------------------------------------------------------------+
int OnInit()
  {
   Draw();
   Refresh();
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
void OnTimer()
  {
   Refresh();
  }
//+------------------------------------------------------------------+
void OnTick()
  {
  }
//+------------------------------------------------------------------+
