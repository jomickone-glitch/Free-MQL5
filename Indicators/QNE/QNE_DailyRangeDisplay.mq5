//+------------------------------------------------------------------+
//|                                        QNE_DailyRangeDisplay.mq5 |
//|              QNE Free Tools Factory - Free tool #16              |
//|        Daily range tracker: today vs previous day vs average     |
//+------------------------------------------------------------------+
#property copyright "QNE Free Tools Factory"
#property link      "https://github.com/jomickone-glitch/Free-MQL5"
#property version   "1.00"
#property description "Compares the current daily range against yesterday's range"
#property description "and the 20-day average range. Read-only: no trading."
#property indicator_chart_window

#include <QNE\QNEPanel.mqh>

#property indicator_plots 0
#property indicator_buffers 0

#define UID "QNE_DRD_"
#define PX  12
#define PY  140
#define PW  190

int g_d1_handle=INVALID_HANDLE;
double g_avg=0.0;

int OnInit()
  {
   g_d1_handle=iATR(_Symbol,PERIOD_D1,20);
   if(g_d1_handle==INVALID_HANDLE)
      return INIT_FAILED;
   EventSetTimer(2);
   DrawStatic();
   Update();
   return INIT_SUCCEEDED;
  }

void OnDeinit(const int reason)
  {
   EventKillTimer();
   QNEPrefixDelete(UID);
   IndicatorRelease(g_d1_handle);
   ChartRedraw();
  }

void DrawStatic()
  {
   QNEHeader(UID,PX,PY,PW,"Daily Range","READ-ONLY");
   QNERect(UID,"_body",PX,PY+30,PW,138,QNE_PANEL);
   QNELabel(UID,"_l0",PX+10,PY+40,"High",QNE_MUTED,9);
   QNELabel(UID,"_l1",PX+10,PY+62,"Low",QNE_MUTED,9);
   QNELabel(UID,"_l2",PX+10,PY+84,"Range (pips)",QNE_MUTED,9);
   QNELabel(UID,"_l3",PX+10,PY+106,"Prev day",QNE_MUTED,9);
   QNELabel(UID,"_l4",PX+10,PY+128,"Avg 20d",QNE_MUTED,9);
   QNELabel(UID,"_l5",PX+10,PY+150,"Range vs avg",QNE_MUTED,9);
   ChartRedraw();
  }

void Update()
  {
   int d=SymbolInfoInteger(_Symbol,SYMBOL_DIGITS);
   double pip=QNEPipSize();

   double hi=iHigh(_Symbol,PERIOD_D1,0);
   double lo=iLow(_Symbol,PERIOD_D1,0);
   double prev_hi=iHigh(_Symbol,PERIOD_D1,1);
   double prev_lo=iLow(_Symbol,PERIOD_D1,1);

   double buf[];
   ArraySetAsSeries(buf,true);
   double atr_avg=0.0;
   if(g_d1_handle!=INVALID_HANDLE && CopyBuffer(g_d1_handle,0,0,1,buf)>0)
      atr_avg=buf[0];

   double range=hi-lo;
   double prev_range=prev_hi-prev_lo;

   QNESetText(UID,"_v0",DoubleToString(hi,d),QNE_TEXT);
   QNESetText(UID,"_v1",DoubleToString(lo,d),QNE_TEXT);
   QNESetText(UID,"_v2",DoubleToString(range/pip,1),QNE_ACCENT);
   QNESetText(UID,"_v3",DoubleToString(prev_range/pip,1),QNE_TEXT);
   QNESetText(UID,"_v4",DoubleToString(atr_avg/pip,1),QNE_TEXT);

   color pct_col=QNE_MUTED;
   string pct_txt="--";
   if(atr_avg>0.0)
     {
      double pct=range/atr_avg*100.0;
      pct_txt=DoubleToString(pct,0)+"%";
      if(pct<50.0)      pct_col=QNE_MUTED;
      else if(pct<90.0) pct_col=QNE_GREEN;
      else              pct_col=QNE_RED;   // day already spent most of its fuel
     }
   QNESetText(UID,"_v5",pct_txt,pct_col);
   QNERedraw();
  }

void OnTimer()
  {
   Update();
  }

int OnCalculate(const int rates_total,const int prev_calculated,
                const datetime &time[],const double &open[],
                const double &high[],const double &low[],
                const double &close[],const long &tick_volume[],
                const long &volume[],const int &spread[])
  {
   Update();
   return rates_total;
  }
//+------------------------------------------------------------------+
