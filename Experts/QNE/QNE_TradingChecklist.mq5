//+------------------------------------------------------------------+
//|                                          QNE_TradingChecklist.mq5 |
//|              QNE Free Tools Factory - Free tool #21              |
//|       Pre-trade discipline checklist (5 toggles + READY flag)    |
//+------------------------------------------------------------------+
#property copyright "QNE Free Tools Factory"
#property link      "https://github.com/jomickone-glitch/Free-MQL5"
#property version   "1.00"
#property description "Interactive pre-trade checklist: tick every rule before trading."
#property description "Does not trade: pure discipline aid."

#define UID "QNE_CHK_"
#define PX  12
#define PY  140
#define PW  230
#define PH  210

bool g_state[5];

string ItemText(const int i)
  {
   switch(i)
     {
      case 0: return "Risk plan written (max 1% risk)";
      case 1: return "High-impact news checked";
      case 2: return "Setup matches my strategy";
      case 3: return "Reward/Risk >= 1.5 confirmed";
      case 4: return "Lot size re-calculated";
     }
   return "?";
  }

int OnInit()
  {
   for(int i=0;i<5;i++)
      g_state[i]=false;
   Draw();
   return INIT_SUCCEEDED;
  }

void OnDeinit(const int reason)
  {
   QNEPrefixDelete(UID);
   ChartRedraw();
  }

void Draw()
  {
   QNEHeader(UID,PX,PY,PW,"Checklist","DISCIPLINE");
   QNERect(UID,"_body",PX,PY+30,PW,PH,QNE_PANEL);
   int y=PY+44;
   for(int i=0;i<5;i++)
     {
      QNEButton(UID,"_cb"+string(i),PX+10,y,PW-20,24,ItemText(i));
      y+=30;
     }
   QNELabel(UID,"_verdict",PX+10,y+4,"NOT READY",QNE_RED,11);
   ChartRedraw();
  }

void RefreshVerdict()
  {
   int done=0;
   for(int i=0;i<5;i++)
      if(g_state[i])
         done++;
   if(done==5)
      QNESetText(UID,"_verdict","ALL CHECKED - READY",QNE_GREEN);
   else
      QNESetText(UID,"_verdict",string(done)+"/5 checked - NOT READY",(done>=3?QNE_YELLOW:QNE_RED));
   QNERedraw();
  }

void SyncButtons()
  {
   for(int i=0;i<5;i++)
     {
      string nm=QNEName(UID,"_cb"+string(i));
      ObjectSetInteger(0,nm,OBJPROP_BGCOLOR,g_state[i]?C'18,52,60':QNE_PANEL);
      ObjectSetInteger(0,nm,OBJPROP_COLOR,g_state[i]?QNE_ACCENT:QNE_MUTED);
      ObjectSetString(0,nm,OBJPROP_TEXT,(g_state[i]?"[OK] ":"[  ] ")+ItemText(i));
     }
   RefreshVerdict();
  }

void OnChartEvent(const int id,const long &lparam,const double &dparam,const string &sparam)
  {
   for(int i=0;i<5;i++)
     {
      if(QNEClicked(UID,"_cb"+string(i),id,sparam))
        {
         g_state[i]=!g_state[i];
         SyncButtons();
         return;
        }
     }
  }

void OnTick()
  {
  }
//+------------------------------------------------------------------+
