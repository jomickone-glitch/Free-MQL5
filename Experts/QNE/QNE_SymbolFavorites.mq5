//+------------------------------------------------------------------+
//|                                           QNE_SymbolFavorites.mq5 |
//|              QNE Free Tools Factory - Free tool #26              |
//|     Favorite symbols bar: switch instrument with one click       |
//+------------------------------------------------------------------+
#property copyright "QNE Free Tools Factory"
#property link      "https://github.com/jomickone-glitch/Free-MQL5"
#property version   "1.00"
#property description "Pinned symbol buttons: EURUSD, GBPUSD, XAUUSD, BTCUSD..."
#property description "No trading at all: pure navigation."

#define UID "QNE_FAV_"
#define PX  12
#define PY  140
#define PW  300
#define ROWS 2
#define COLS 4
#define NSYM 8

string g_syms[NSYM]={"EURUSD","GBPUSD","USDJPY","AUDUSD","USDCAD","XAUUSD","GBPJPY","BTCUSD"};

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
   QNEHeader(UID,PX,PY,PW,"Favorites","NAVIGATION");
   QNERect(UID,"_body",PX,PY+30,PW,30+(ROWS-1)*28,QNE_PANEL);
   for(int i=0;i<NSYM;i++)
     {
      int r=i/COLS,c=i%COLS;
      QNEButton(UID,"_sym"+string(i),PX+8+c*71,PY+38+r*28,69,24,g_syms[i]);
     }
   ChartRedraw();
  }

void HighlightCurrent()
  {
   string cur=ChartSymbol(0);
   for(int i=0;i<NSYM;i++)
     {
      string nm=QNEName(UID,"_sym"+string(i));
      bool active=(StringFind(cur,g_syms[i])==0);
      ObjectSetInteger(0,nm,OBJPROP_BGCOLOR,active?C'18,52,60':QNE_PANEL);
      ObjectSetInteger(0,nm,OBJPROP_COLOR,active?QNE_ACCENT:QNE_TEXT);
     }
   QNERedraw();
  }

void OnChartEvent(const int id,const long &lparam,const double &dparam,const string &sparam)
  {
   for(int i=0;i<NSYM;i++)
     {
      if(QNEClicked(UID,"_sym"+string(i),id,sparam))
        {
         SymbolSelect(g_syms[i],true);          // make sure it is in Market Watch
         ChartSetSymbolPeriod(0,g_syms[i],(ENUM_TIMEFRAMES)ChartPeriod(0));
         return;
        }
     }
  }

void OnTick()
  {
  }
//+------------------------------------------------------------------+
