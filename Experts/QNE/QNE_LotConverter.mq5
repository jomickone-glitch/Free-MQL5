//+------------------------------------------------------------------+
//|                  QNE_LotConverter.mq5                            |
//|              QNE Free Tools Factory - Free tool #33              |
//|       Risk-based lot size converter with preset risk buttons     |
//+------------------------------------------------------------------+
#property copyright   "QNE Free Tools Factory"
#property link        "https://github.com/jomickone-glitch/Free-MQL5"
#property version     "1.00"
#property description "Lot converter: risk percent presets to lot size for a pip stop distance."
#property description "Read-only analysis tool: never sends orders."

#include <QNE/QNEPanel.mqh>

#define UID "QNE_LCV_"

input double InpPips = 30.0; // Stop distance in pips
input int    InpX    = 12;   // Panel X offset
input int    InpY    = 140;  // Panel Y offset

#define NPRES 4
#define PW    250

double g_risk[NPRES]={0.25,0.5,1.0,2.0};
string g_rname[NPRES]={"0.25%","0.5%","1%","2%"};
int    g_sel=2;   // selected preset index (default 1%)

//+------------------------------------------------------------------+
//| Pip value per 1.0 lot of the chart symbol                        |
//+------------------------------------------------------------------+
bool PipValue(double &pv)
  {
   pv=0.0;
   double tickv=SymbolInfoDouble(_Symbol,SYMBOL_TRADE_TICK_VALUE);
   double ticks=SymbolInfoDouble(_Symbol,SYMBOL_TRADE_TICK_SIZE);
   double pip  =QNEPipSize();
   if(tickv<=0.0 || ticks<=0.0 || pip<=0.0)
      return false;
   pv=tickv*(pip/ticks);
   return (pv>0.0);
  }
//+------------------------------------------------------------------+
//| Lots for a given risk percent, or -1 when data is missing        |
//+------------------------------------------------------------------+
double LotsFor(const int idx,const double pv)
  {
   if(idx<0 || idx>=NPRES || pv<=0.0 || InpPips<=0.0)
      return -1.0;
   double equity   =AccountInfoDouble(ACCOUNT_EQUITY);
   double riskMoney=equity*g_risk[idx]/100.0;
   if(riskMoney<=0.0)
      return -1.0;
   double lots=riskMoney/(InpPips*pv);
   if(lots<=0.0)
      return -1.0;
   return QNEClampVolume(lots);
  }
//+------------------------------------------------------------------+
//| Build the static panel skeleton                                  |
//+------------------------------------------------------------------+
void BuildPanel()
  {
   int x=InpX,y=InpY;
   int bodyH=236;
   QNEHeader(UID,x,y,PW,"LOT CONVERT","RISK");
   QNERect(UID,"_body",x,y+30,PW,bodyH,QNE_PANEL);
   QNELabel(UID,"t_eq",x+12,y+42,"Equity",QNE_MUTED);
   QNELabel(UID,"v_eq",x+130,y+42,"n/a",QNE_ACCENT,10);
   QNELabel(UID,"t_pv",x+12,y+62,"Pip value/lot",QNE_MUTED);
   QNELabel(UID,"v_pv",x+130,y+62,"n/a",QNE_TEXT);
   for(int i=0;i<NPRES;i++)
      QNEButton(UID,"b"+(string)i,x+12+i*56,y+88,52,22,g_rname[i]);
   QNELabel(UID,"t_lots",x+12,y+122,"LOTS ("+(string)InpPips+"p stop)",QNE_MUTED,8);
   QNELabel(UID,"v_lots",x+12,y+138,"n/a",QNE_ACCENT,14);
   QNELabel(UID,"t_money",x+12,y+166,"Risk money",QNE_MUTED,8);
   QNELabel(UID,"v_money",x+130,y+166,"n/a",QNE_TEXT);
   QNELabel(UID,"t_tbl",x+12,y+190,"ALL PRESETS",QNE_MUTED,8);
   for(int i=0;i<NPRES;i++)
     {
      QNELabel(UID,"t_r"+(string)i,x+12,y+206+i*16,g_rname[i],QNE_MUTED,8);
      QNELabel(UID,"v_r"+(string)i,x+130,y+206+i*16,"n/a",QNE_TEXT,8);
     }
   ChartRedraw();
  }
//+------------------------------------------------------------------+
//| Highlight the selected preset button                             |
//+------------------------------------------------------------------+
void SyncButtons()
  {
   for(int i=0;i<NPRES;i++)
     {
      string nm=QNEName(UID,"b"+(string)i);
      ObjectSetInteger(0,nm,OBJPROP_BGCOLOR,(i==g_sel?C'18,52,60':QNE_PANEL));
      ObjectSetInteger(0,nm,OBJPROP_COLOR,(i==g_sel?QNE_ACCENT:QNE_MUTED));
     }
  }
//+------------------------------------------------------------------+
//| Recompute and refresh every value                                |
//+------------------------------------------------------------------+
void Update()
  {
   double equity=AccountInfoDouble(ACCOUNT_EQUITY);
   QNESetText(UID,"v_eq",DoubleToString(equity,2),QNE_ACCENT);
   double pv=0.0;
   if(!PipValue(pv))
     {
      QNESetText(UID,"v_pv","n/a",QNE_MUTED);
      QNESetText(UID,"v_lots","n/a",QNE_MUTED);
      QNESetText(UID,"v_money","n/a",QNE_MUTED);
      for(int i=0;i<NPRES;i++)
         QNESetText(UID,"v_r"+(string)i,"n/a",QNE_MUTED);
      QNERedraw();
      return;
     }
   QNESetText(UID,"v_pv",DoubleToString(pv,2),QNE_TEXT);
   double lots=LotsFor(g_sel,pv);
   if(lots>0.0)
     {
      QNESetText(UID,"v_lots",DoubleToString(lots,2),QNE_ACCENT);
      QNESetText(UID,"v_money",DoubleToString(equity*g_risk[g_sel]/100.0,2),QNE_TEXT);
     }
   else
     {
      QNESetText(UID,"v_lots","n/a",QNE_MUTED);
      QNESetText(UID,"v_money","n/a",QNE_MUTED);
     }
   for(int i=0;i<NPRES;i++)
     {
      double li=LotsFor(i,pv);
      if(li>0.0)
         QNESetText(UID,"v_r"+(string)i,DoubleToString(li,2),QNE_TEXT);
      else
         QNESetText(UID,"v_r"+(string)i,"n/a",QNE_MUTED);
     }
   QNERedraw();
  }
//+------------------------------------------------------------------+
int OnInit()
  {
   if(g_sel<0 || g_sel>=NPRES)
      g_sel=2;
   EventSetTimer(2);
   BuildPanel();
   SyncButtons();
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
   for(int i=0;i<NPRES;i++)
     {
      if(QNEClicked(UID,"b"+(string)i,id,sparam))
        {
         g_sel=i;
         SyncButtons();
         Update();
         return;
        }
     }
  }
//+------------------------------------------------------------------+
