//+------------------------------------------------------------------+
//|                   QNE_SymbolHealthCheck.mq5                      |
//|              QNE Free Tools Factory - Free tool #50              |
//|       Six read-only sanity checks for the current symbol         |
//+------------------------------------------------------------------+
#property copyright "QNE Free Tools Factory"
#property link      "https://github.com/jomickone-glitch/Free-MQL5"
#property version   "1.00"
#property description "Symbol health check: trade mode, quotes, spread, stops, freeze, volumes."
#property description "Read-only analysis tool: never sends orders."

#include <QNE\QNEPanel.mqh>

#define UID "QNE_SHC_"

input double InpMaxSpreadPips = 3.0; // max acceptable spread (pips)
input int    InpX             = 12;  // panel X
input int    InpY             = 40;  // panel Y

#define PW    300
#define ROWS  6

#define ST_NOTRUN 0
#define ST_PASS   1
#define ST_WARN   2
#define ST_FAIL   3
#define ST_INFO   4

int    g_status[ROWS];
string g_detail[ROWS];

string RowTitle(const int i)
  {
   switch(i)
     {
      case 0: return "TRADE MODE";
      case 1: return "QUOTES";
      case 2: return "SPREAD";
      case 3: return "STOPS LEVEL";
      case 4: return "FREEZE LEVEL";
      case 5: return "VOLUME STEP";
     }
   return "?";
  }

string StatusText(const int st)
  {
   switch(st)
     {
      case ST_PASS:   return "PASS";
      case ST_WARN:   return "WARN";
      case ST_FAIL:   return "FAIL";
      case ST_INFO:   return "INFO";
     }
   return "....";
  }

color StatusColor(const int st)
  {
   switch(st)
     {
      case ST_PASS:   return QNE_GREEN;
      case ST_WARN:   return QNE_YELLOW;
      case ST_FAIL:   return QNE_RED;
      case ST_INFO:   return QNE_ACCENT;
     }
   return QNE_MUTED;
  }
//+------------------------------------------------------------------+
//| Reset all rows to NOT RUN                                         |
//+------------------------------------------------------------------+
void ResetRows()
  {
   for(int i=0;i<ROWS;i++)
     {
      g_status[i]=ST_NOTRUN;
      g_detail[i]="not run yet";
      QNESetText(UID,"_st"+string(i),StatusText(g_status[i]),QNE_MUTED);
      QNESetText(UID,"_dt"+string(i),g_detail[i],QNE_MUTED);
     }
   QNERedraw();
  }
//+------------------------------------------------------------------+
//| Static panel skeleton                                             |
//+------------------------------------------------------------------+
void Draw()
  {
   int ph=30+ROWS*24+40;
   QNEHeader(UID,InpX,InpY,PW,"HEALTH CHECK","CHECK");
   QNERect(UID,"_body",InpX,InpY+30,PW,ph-30,QNE_PANEL);
   int y=InpY+40;
   for(int i=0;i<ROWS;i++)
     {
      QNELabel(UID,"_ti"+string(i),InpX+10,y,RowTitle(i),QNE_MUTED,8);
      QNELabel(UID,"_st"+string(i),InpX+92,y,StatusText(ST_NOTRUN),QNE_MUTED,8);
      QNELabel(UID,"_dt"+string(i),InpX+130,y,"not run yet",QNE_MUTED,8);
      y+=24;
     }
   QNEButton(UID,"_btn",InpX+10,y+6,90,22,"RUN CHECK");
   ChartRedraw();
  }
//+------------------------------------------------------------------+
//| Run all six checks (fully read-only)                              |
//+------------------------------------------------------------------+
void RunChecks()
  {
   double pip=QNEPipSize();
   //--- 1. trade mode
   long mode=SymbolInfoInteger(_Symbol,SYMBOL_TRADE_MODE);
   if(mode==SYMBOL_TRADE_MODE_FULL)
     {
      g_status[0]=ST_PASS;
      g_detail[0]="TRADE_MODE_FULL";
     }
   else
     {
      g_status[0]=ST_FAIL;
      g_detail[0]="trading disabled on symbol";
     }
   //--- 2. quotes present
   double bid=SymbolInfoDouble(_Symbol,SYMBOL_BID);
   if(bid>0.0)
     {
      g_status[1]=ST_PASS;
      g_detail[1]="bid "+DoubleToString(bid,_Digits);
     }
   else
     {
      g_status[1]=ST_FAIL;
      g_detail[1]="no quotes";
     }
   //--- 3. spread in pips
   long spread_pts=SymbolInfoInteger(_Symbol,SYMBOL_SPREAD);
   if(pip<=0.0)
     {
      g_status[2]=ST_WARN;
      g_detail[2]="bad pip size, spread "+string(spread_pts)+" pts";
     }
   else
     {
      double sp=spread_pts*_Point/pip;
      if(sp<=InpMaxSpreadPips)
        {
         g_status[2]=ST_PASS;
         g_detail[2]=DoubleToString(sp,1)+"p <= "+DoubleToString(InpMaxSpreadPips,1)+"p";
        }
      else
        {
         g_status[2]=ST_WARN;
         g_detail[2]=DoubleToString(sp,1)+"p > "+DoubleToString(InpMaxSpreadPips,1)+"p limit";
        }
     }
   //--- 4. stops level
   long stops=SymbolInfoInteger(_Symbol,SYMBOL_TRADE_STOPS_LEVEL);
   g_status[3]=(stops==0)?ST_WARN:ST_INFO;
   g_detail[3]=(stops==0)?"0 pts (broker default)":string(stops)+" pts";
   //--- 5. freeze level
   long frz=SymbolInfoInteger(_Symbol,SYMBOL_TRADE_FREEZE_LEVEL);
   g_status[4]=(frz>0)?ST_WARN:ST_INFO;
   g_detail[4]=(frz>0)?string(frz)+" pts (may block edits)":string(frz)+" pts";
   //--- 6. volume step sanity
   double vmin=SymbolInfoDouble(_Symbol,SYMBOL_VOLUME_MIN);
   double vmax=SymbolInfoDouble(_Symbol,SYMBOL_VOLUME_MAX);
   double vstep=SymbolInfoDouble(_Symbol,SYMBOL_VOLUME_STEP);
   if(vstep>0.0 && vmin>0.0 && vmin<=vmax)
     {
      g_status[5]=ST_PASS;
      g_detail[5]="step "+DoubleToString(vstep,2)+"  min "+DoubleToString(vmin,2)+"  max "+DoubleToString(vmax,2);
     }
   else
     {
      g_status[5]=ST_FAIL;
      g_detail[5]="bad volume limits (step/min/max)";
     }
   RefreshRows();
  }
//+------------------------------------------------------------------+
//| Push check results into the row labels                            |
//+------------------------------------------------------------------+
void RefreshRows()
  {
   for(int i=0;i<ROWS;i++)
     {
      QNESetText(UID,"_st"+string(i),StatusText(g_status[i]),StatusColor(g_status[i]));
      QNESetText(UID,"_dt"+string(i),g_detail[i],
                 (g_status[i]==ST_FAIL?QNE_RED:(g_status[i]==ST_WARN?QNE_YELLOW:QNE_TEXT)));
     }
   QNERedraw();
  }
//+------------------------------------------------------------------+
int OnInit()
  {
   Draw();
   ResetRows();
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
   //--- panel is static; timer kept alive for framework consistency
  }
//+------------------------------------------------------------------+
void OnChartEvent(const int id,const long &lparam,const double &dparam,const string &sparam)
  {
   if(QNEClicked(UID,"_btn",id,sparam))
      RunChecks();
  }
//+------------------------------------------------------------------+
void OnTick()
  {
  }
//+------------------------------------------------------------------+
