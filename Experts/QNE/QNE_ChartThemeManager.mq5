//+------------------------------------------------------------------+
//|                                       QNE_ChartThemeManager.mq5 |
//|              QNE Free Tools Factory - Free tool #24              |
//|     One-click chart themes: QNE Dark, QNE Cyan, Paper, Classic   |
//+------------------------------------------------------------------+
#property copyright "QNE Free Tools Factory"
#property link      "https://github.com/jomickone-glitch/Free-MQL5"
#property version   "1.00"
#property description "Applies professional chart color themes with one click."
#property description "No trading at all: pure chart cosmetics."

#define UID "QNE_THEME_"
#define PX  12
#define PY  140
#define PW  210
#define PH  140

struct ThemeDef
  {
   string name;
   color bg;
   color fg;
   color grid;
   color bull;
   color bear;
  };

void ThemeGet(const int i,ThemeDef &t)
  {
   switch(i)
     {
      case 0: // QNE Dark - matches QNE dashboard identity
         t.name="QNE Dark";  t.bg=C'11,14,20'; t.fg=C'230,237,243';
         t.grid=C'33,38,45'; t.bull=C'0,229,255'; t.bear=C'248,81,73'; break;
      case 1: // QNE Midnight Green
         t.name="Midnight";  t.bg=C'10,16,12'; t.fg=C'210,230,215';
         t.grid=C'25,35,28'; t.bull=C'46,160,67'; t.bear=C'248,81,73'; break;
      case 2: // Paper - light, clean for screenshots
         t.name="Paper";     t.bg=C'250,250,250'; t.fg=C'40,44,52';
         t.grid=C'225,225,228'; t.bull=C'46,160,67'; t.bear=C'248,81,73'; break;
      case 3: // Classic Black - traditional trader look
         t.name="Classic";   t.bg=C'0,0,0'; t.fg=C'208,208,208';
         t.grid=C'60,60,60'; t.bull=C'46,204,113'; t.bear=C'231,76,60'; break;
     }
  }

int OnInit()
  {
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
   QNEHeader(UID,PX,PY,PW,"Chart Themes","COSMETIC");
   QNERect(UID,"_body",PX,PY+30,PW,PH,QNE_PANEL);
   QNEButton(UID,"_t0",PX+10,PY+42,90,22,"QNE Dark");
   QNEButton(UID,"_t1",PX+110,PY+42,90,22,"Midnight");
   QNEButton(UID,"_t2",PX+10,PY+70,90,22,"Paper");
   QNEButton(UID,"_t3",PX+110,PY+70,90,22,"Classic");
   QNELabel(UID,"_hint",PX+10,PY+104,"Applies to this chart only",QNE_MUTED,8);
   QNEButton(UID,"_reset",PX+10,PY+120,190,22,"Reset to default");
   ChartRedraw();
  }

void ApplyTheme(const ThemeDef &t)
  {
   ChartSetInteger(0,CHART_COLOR_BACKGROUND,t.bg);
   ChartSetInteger(0,CHART_COLOR_FOREGROUND,t.fg);
   ChartSetInteger(0,CHART_COLOR_GRID,t.grid);
   ChartSetInteger(0,CHART_COLOR_CHART_UP,t.bull);
   ChartSetInteger(0,CHART_COLOR_CHART_DOWN,t.bear);
   ChartSetInteger(0,CHART_COLOR_CANDLE_BULL,t.bull);
   ChartSetInteger(0,CHART_COLOR_CANDLE_BEAR,t.bear);
   ChartSetInteger(0,CHART_COLOR_CHART_LINE,t.fg);
   ChartSetInteger(0,CHART_COLOR_VOLUME,t.grid);
   ChartSetInteger(0,CHART_COLOR_BID,t.bear);
   ChartSetInteger(0,CHART_COLOR_ASK,t.bull);
   ChartRedraw();
  }

void OnChartEvent(const int id,const long &lparam,const double &dparam,const string &sparam)
  {
   ThemeDef t;
   for(int i=0;i<4;i++)
     {
      if(QNEClicked(UID,"_t"+string(i),id,sparam))
        {
         ThemeGet(i,t);
         ApplyTheme(t);
         return;
        }
     }
   if(QNEClicked(UID,"_reset",id,sparam))
     {
      ThemeGet(0,t);              // QNE Dark as the house default
      ApplyTheme(t);
     }
  }

void OnTick()
  {
  }
//+------------------------------------------------------------------+
