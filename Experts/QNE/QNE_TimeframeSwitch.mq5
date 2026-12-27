//+------------------------------------------------------------------+
//|                                          QNE_TimeframeSwitch.mq5 |
//|              QNE Free Tools Factory - Free tool #25              |
//|      Quick timeframe buttons: M5 M15 M30 H1 H4 D1 W1             |
//+------------------------------------------------------------------+
#property copyright "QNE Free Tools Factory"
#property link      "https://github.com/jomickone-glitch/Free-MQL5"
#property version   "1.00"
#property description "Switch timeframes with one click instead of the toolbar."
#property description "No trading at all: pure chart navigation."

#define UID "QNE_TFS_"
#define PX  12
#define PY  140
#define PW  300

ENUM_TIMEFRAMES g_tfs[8]=
  {PERIOD_M5,PERIOD_M15,PERIOD_M30,PERIOD_H1,PERIOD_H4,PERIOD_D1,PERIOD_W1,PERIOD_MN1};
string g_names[8]={"M5","M15","M30","H1","H4","D1","W1","MN"};

int OnInit()
  {
   Draw();
   HighlightCurrent();
   return INIT_SUCCEEDED;
  }

void OnDeinit(const int reason)
  {
   QNEPrefixDelete(UID);
   ChartRedraw();
  }

void Draw()
  {
   QNEHeader(UID,PX,PY,PW,"Timeframes","NAVIGATION");
   QNERect(UID,"_body",PX,PY+30,PW,40,QNE_PANEL);
   for(int i=0;i<8;i++)
      QNEButton(UID,"_tf"+string(i),PX+8+i*36,PY+38,34,24,g_names[i]);
   ChartRedraw();
  }

void HighlightCurrent()
  {
   ENUM_TIMEFRAMES cur=(ENUM_TIMEFRAMES)ChartPeriod(0);
   for(int i=0;i<8;i++)
     {
      string nm=QNEName(UID,"_tf"+string(i));
      bool active=(cur==g_tfs[i]);
      ObjectSetInteger(0,nm,OBJPROP_BGCOLOR,active?C'18,52,60':QNE_PANEL);
      ObjectSetInteger(0,nm,OBJPROP_COLOR,active?QNE_ACCENT:QNE_TEXT);
     }
   QNERedraw();
  }

void OnChartEvent(const int id,const long &lparam,const double &dparam,const string &sparam)
  {
   for(int i=0;i<8;i++)
     {
      if(QNEClicked(UID,"_tf"+string(i),id,sparam))
        {
         ChartSetSymbolPeriod(0,_Symbol,g_tfs[i]);
         return;
        }
     }
  }

void OnTick()
  {
  }
//+------------------------------------------------------------------+
