//+------------------------------------------------------------------+
//|                     QNE_BrokerTimeMirror.mq5                     |
//|              QNE Free Tools Factory - Free tool #48              |
//|       Broker clock mirror: server vs expected vs UTC/local       |
//+------------------------------------------------------------------+
#property copyright "QNE Free Tools Factory"
#property link      "https://github.com/jomickone-glitch/Free-MQL5"
#property version   "1.00"
#property description "Compares broker server clock against expected GMT+offset clock every second."
#property description "Read-only analysis tool: never sends orders."

#include <QNE\QNEPanel.mqh>

#define UID "QNE_BTM_"

input int InpBrokerGMTOffset = 2;  // broker server offset from UTC (hours, may be negative)
input int InpX               = 12; // panel X
input int InpY               = 40; // panel Y

#define PW 280
#define PH 200

bool g_help=false;

//+------------------------------------------------------------------+
//| Clock state from absolute drift in seconds                        |
//+------------------------------------------------------------------+
void ClockState(const long adiff,string &txt,color &col)
  {
   if(adiff>120)
     {
      txt="SKEWED";
      col=QNE_RED;
     }
   else if(adiff>30)
     {
      txt="MINOR DRIFT";
      col=QNE_YELLOW;
     }
   else
     {
      txt="SYNCED";
      col=QNE_GREEN;
     }
  }

//+------------------------------------------------------------------+
//| Format a datetime as yyyy.mm.dd hh:mm:ss                          |
//+------------------------------------------------------------------+
string FmtDT(const datetime t)
  {
   return TimeToString(t,TIME_DATE|TIME_SECONDS);
  }
//+------------------------------------------------------------------+
//| Weekday name from a datetime                                      |
//+------------------------------------------------------------------+
string DowName(const datetime t)
  {
   MqlDateTime dt;
   TimeToStruct(t,dt);
   switch(dt.day_of_week)
     {
      case 0: return "Sun";
      case 1: return "Mon";
      case 2: return "Tue";
      case 3: return "Wed";
      case 4: return "Thu";
      case 5: return "Fri";
      case 6: return "Sat";
     }
   return "?";
  }
//+------------------------------------------------------------------+
//| Static panel skeleton                                             |
//+------------------------------------------------------------------+
void Draw()
  {
   QNEHeader(UID,InpX,InpY,PW,"TIME MIRROR","CLOCKS");
   QNERect(UID,"_body",InpX,InpY+30,PW,PH-30,QNE_PANEL);
   QNELabel(UID,"_l_srv",InpX+10,InpY+44,"SERVER",QNE_MUTED,8);
   QNELabel(UID,"_v_srv",InpX+92,InpY+43,"-",QNE_TEXT,9);
   QNELabel(UID,"_l_exp",InpX+10,InpY+64,"EXPECTED",QNE_MUTED,8);
   QNELabel(UID,"_v_exp",InpX+92,InpY+63,"-",QNE_TEXT,9);
   QNELabel(UID,"_l_dif",InpX+10,InpY+84,"DIFF",QNE_MUTED,8);
   QNELabel(UID,"_v_dif",InpX+92,InpY+83,"-",QNE_TEXT,9);
   QNELabel(UID,"_l_gmt",InpX+10,InpY+104,"GMT",QNE_MUTED,8);
   QNELabel(UID,"_v_gmt",InpX+92,InpY+103,"-",QNE_TEXT,9);
   QNELabel(UID,"_l_loc",InpX+10,InpY+124,"LOCAL",QNE_MUTED,8);
   QNELabel(UID,"_v_loc",InpX+92,InpY+123,"-",QNE_TEXT,9);
   QNELabel(UID,"_l_dow",InpX+10,InpY+144,"DOW",QNE_MUTED,8);
   QNELabel(UID,"_v_dow",InpX+92,InpY+143,"-",QNE_TEXT,9);
   QNELabel(UID,"_l_state",InpX+10,InpY+160,"STATE",QNE_MUTED,8);
   QNELabel(UID,"_v_state",InpX+92,InpY+159,"-",QNE_TEXT,9);
   QNEButton(UID,"_btn",InpX+10,InpY+178,100,20,"SET-UP HELP");
   QNELabel(UID,"_hint",InpX+120,InpY+183,"",QNE_ACCENT,8);
   ChartRedraw();
  }
//+------------------------------------------------------------------+
//| One clock update: called every timer tick                         |
//+------------------------------------------------------------------+
void Refresh()
  {
   datetime srv=TimeTradeServer();
   datetime gmt=TimeGMT();
   datetime loc=TimeLocal();
   datetime exp=gmt+InpBrokerGMTOffset*3600;
   QNESetText(UID,"_v_srv",FmtDT(srv),QNE_TEXT);
   QNESetText(UID,"_v_exp",FmtDT(exp),QNE_TEXT);
   long diff=(long)srv-(long)exp;
   long adiff=(diff<0?-diff:diff);
   color dc=QNE_GREEN;
   if(adiff>120)
      dc=QNE_RED;
   else if(adiff>30)
      dc=QNE_YELLOW;
   string ds=(diff>=0?"+":"")+string(diff)+"s";
   QNESetText(UID,"_v_dif",ds,dc);
   QNESetText(UID,"_v_gmt",FmtDT(gmt),QNE_TEXT);
   QNESetText(UID,"_v_loc",FmtDT(loc),QNE_TEXT);
   QNESetText(UID,"_v_dow","UTC "+DowName(gmt)+"  |  SRV "+DowName(srv),QNE_TEXT);
   string state_txt="";
   color  state_col=QNE_MUTED;
   ClockState(adiff,state_txt,state_col);
   QNESetText(UID,"_v_state",state_txt,state_col);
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
void OnChartEvent(const int id,const long &lparam,const double &dparam,const string &sparam)
  {
   if(QNEClicked(UID,"_btn",id,sparam))
     {
      g_help=!g_help;
      QNESetText(UID,"_hint",g_help?"Set InpBrokerGMTOffset so Difference stays green":"",QNE_ACCENT);
      QNERedraw();
     }
  }
//+------------------------------------------------------------------+
void OnTick()
  {
  }
//+------------------------------------------------------------------+
