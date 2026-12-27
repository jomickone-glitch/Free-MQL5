//+------------------------------------------------------------------+
//|                  QNE_PivotPointsPanel.mq5                        |
//|              QNE Free Tools Factory - Free tool #35              |
//|       Daily pivot points (Classic / Fibonacci) with pip distances|
//+------------------------------------------------------------------+
#property copyright   "QNE Free Tools Factory"
#property link        "https://github.com/jomickone-glitch/Free-MQL5"
#property version     "1.00"
#property description "Pivot panel: daily Classic or Fibonacci pivots with pip distances to bid."
#property description "Read-only analysis tool: never sends orders."

#include <QNE/QNEPanel.mqh>

#define UID "QNE_PPP_"

input bool InpModeClassic = true; // Classic mode (false = Fibonacci)
input int  InpX           = 12;   // Panel X offset
input int  InpY           = 140;  // Panel Y offset

#define PW    260
#define NLVL  7

bool   g_classic=true;
string g_lvlName[NLVL]={"P","R1","R2","R3","S1","S2","S3"};

//+------------------------------------------------------------------+
//| Compute the 7 pivot levels from the previous D1 bar              |
//+------------------------------------------------------------------+
bool Levels(double &lv[])
  {
   if(Bars(_Symbol,PERIOD_D1)<2)
      return false;
   double H=iHigh(_Symbol,PERIOD_D1,1);
   double L=iLow(_Symbol,PERIOD_D1,1);
   double C=iClose(_Symbol,PERIOD_D1,1);
   if(H<=0.0 || L<=0.0 || C<=0.0 || H<L)
      return false;
   double P  =(H+L+C)/3.0;
   double rng=H-L;
   lv[0]=P;
   if(g_classic)
     {
      lv[1]=2.0*P-L;
      lv[2]=P+rng;
      lv[3]=H+2.0*(P-L);
      lv[4]=2.0*P-H;
      lv[5]=P-rng;
      lv[6]=L-2.0*(H-P);
     }
   else
     {
      lv[1]=P+0.382*rng;
      lv[2]=P+0.618*rng;
      lv[3]=P+1.0*rng;
      lv[4]=P-0.382*rng;
      lv[5]=P-0.618*rng;
      lv[6]=P-1.0*rng;
     }
   return true;
  }
//+------------------------------------------------------------------+
//| Set every row to the n/a state                                   |
//+------------------------------------------------------------------+
void SetAllNA()
  {
   for(int i=0;i<NLVL;i++)
     {
      QNESetText(UID,"v_lvl"+(string)i,"n/a",QNE_MUTED);
      QNESetText(UID,"v_dst"+(string)i,"n/a",QNE_MUTED);
      QNESetText(UID,"n_lvl"+(string)i,g_lvlName[i],QNE_MUTED);
     }
   QNESetText(UID,"v_prev","n/a",QNE_MUTED);
   QNERedraw();
  }
//+------------------------------------------------------------------+
//| Build the static panel skeleton                                  |
//+------------------------------------------------------------------+
void BuildPanel()
  {
   int x=InpX,y=InpY;
   int bodyH=218;
   QNEHeader(UID,x,y,PW,"PIVOTS","CALC");
   QNERect(UID,"_body",x,y+30,PW,bodyH,QNE_PANEL);
   QNEButton(UID,"b_mode",x+12,y+40,110,22,"MODE: CLASSIC");
   QNELabel(UID,"h_lvl",x+12,y+70,"LVL",QNE_MUTED,8);
   QNELabel(UID,"h_val",x+60,y+70,"PRICE",QNE_MUTED,8);
   QNELabel(UID,"h_dst",x+180,y+70,"DIST PIPS",QNE_MUTED,8);
   for(int i=0;i<NLVL;i++)
     {
      int ry=y+86+i*18;
      QNELabel(UID,"n_lvl"+(string)i,x+12,ry,g_lvlName[i],QNE_TEXT);
      QNELabel(UID,"v_lvl"+(string)i,x+60,ry,"n/a",QNE_TEXT);
      QNELabel(UID,"v_dst"+(string)i,x+180,ry,"n/a",QNE_MUTED);
     }
   QNELabel(UID,"t_prev",x+12,y+86+NLVL*18+4,"Prev D1 H/L/C",QNE_MUTED,8);
   QNELabel(UID,"v_prev",x+180,y+86+NLVL*18+4,"n/a",QNE_MUTED,8);
   ChartRedraw();
  }
//+------------------------------------------------------------------+
//| Refresh pivot values and pip distances                           |
//+------------------------------------------------------------------+
void Update()
  {
   double lv[NLVL];
   if(!Levels(lv))
     {
      SetAllNA();
      return;
     }
   int    digits=(int)SymbolInfoInteger(_Symbol,SYMBOL_DIGITS);
   double pip=QNEPipSize();
   double bid=SymbolInfoDouble(_Symbol,SYMBOL_BID);
   //--- find the level closest to the current bid
   int nearest=0;
   if(bid>0.0 && pip>0.0)
     {
      double best=MathAbs(bid-lv[0]);
      for(int i=1;i<NLVL;i++)
        {
         double d=MathAbs(bid-lv[i]);
         if(d<best)
           {
            best=d;
            nearest=i;
           }
        }
     }
   for(int i=0;i<NLVL;i++)
     {
      string s_i=(string)i;
      color nc=(i==nearest && bid>0.0 ? QNE_ACCENT : QNE_TEXT);
      QNESetText(UID,"n_lvl"+s_i,g_lvlName[i],nc);
      QNESetText(UID,"v_lvl"+s_i,DoubleToString(lv[i],digits),nc);
      if(bid>0.0 && pip>0.0)
         QNESetText(UID,"v_dst"+s_i,DoubleToString((bid-lv[i])/pip,1),QNE_MUTED);
      else
         QNESetText(UID,"v_dst"+s_i,"n/a",QNE_MUTED);
     }
   double H=iHigh(_Symbol,PERIOD_D1,1);
   double L=iLow(_Symbol,PERIOD_D1,1);
   double C=iClose(_Symbol,PERIOD_D1,1);
   QNESetText(UID,"v_prev",DoubleToString(H,digits)+"/"+
              DoubleToString(L,digits)+"/"+DoubleToString(C,digits),QNE_MUTED);
   QNERedraw();
  }
//+------------------------------------------------------------------+
//| Reflect the current mode on the toggle button                    |
//+------------------------------------------------------------------+
void SyncModeButton()
  {
   QNESetText(UID,"b_mode",(g_classic ? "MODE: CLASSIC" : "MODE: FIBONACCI"),
              (g_classic ? QNE_ACCENT : QNE_YELLOW));
  }
//+------------------------------------------------------------------+
int OnInit()
  {
   g_classic=InpModeClassic;
   EventSetTimer(5);
   BuildPanel();
   SyncModeButton();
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
   if(QNEClicked(UID,"b_mode",id,sparam))
     {
      g_classic=!g_classic;
      SyncModeButton();
      Update();
     }
  }
//+------------------------------------------------------------------+
