//+------------------------------------------------------------------+
//|                                           QNE_ChartScreenshot.mq5 |
//|              QNE Free Tools Factory - Free tool #22              |
//|        One-click chart screenshots saved to MQL5\Files           |
//+------------------------------------------------------------------+
#property copyright "QNE Free Tools Factory"
#property link      "https://github.com/jomickone-glitch/Free-MQL5"
#property version   "1.00"
#property description "Saves the chart as PNG (normal or wide) with one click."
#property description "No trading at all: pure chart utility."

#define UID "QNE_SHOT_"
#define PX  12
#define PY  140
#define PW  210
#define PH  100

int OnInit()
  {
   Draw();
   QNESetText(UID,"_status","Ready",QNE_MUTED);
   ChartRedraw();
   return INIT_SUCCEEDED;
  }

void OnDeinit(const int reason)
  {
   QNEPrefixDelete(UID);
   ChartRedraw();
  }

void Draw()
  {
   QNEHeader(UID,PX,PY,PW,"Screenshot","UTILITY");
   QNERect(UID,"_body",PX,PY+30,PW,PH,QNE_PANEL);
   QNELabel(UID,"_status",PX+10,PY+40,"Ready",QNE_MUTED,9);
   QNELabel(UID,"_hint",PX+10,PY+58,"Saved in MQL5\\Files",QNE_MUTED,8);
   QNEButton(UID,"_b1",PX+10,PY+78,90,22,"PNG (chart)");
   QNEButton(UID,"_b2",PX+110,PY+78,90,22,"PNG (wide)");
   ChartRedraw();
  }

string NowTag()
  {
   return TimeToString(TimeCurrent(),TIME_DATE|TIME_SECONDS);
   
   // no-op: keep function pure
  }

void TakeShot(const int width)
  {
   string tag=TimeToString(TimeCurrent(),TIME_DATE)+"_"+
              string(TimeCurrent()%86400);
   StringReplace(tag,":","");
   StringReplace(tag,".","");
   string fname="QNE_Shot_"+_Symbol+"_"+tag+".png";
   int h=(int)ChartGetInteger(0,CHART_HEIGHT_INPIXELS);
   int w=(int)ChartGetInteger(0,CHART_WIDTH_INPIXELS);
   if(width>w)
      w=width;
   if(ChartScreenShot(0,fname,w,h,ALIGN_RIGHT))
      QNESetText(UID,"_status","Saved: "+fname,QNE_GREEN);
   else
      QNESetText(UID,"_status","Failed (check logs)",QNE_RED);
   QNERedraw();
  }

void OnChartEvent(const int id,const long &lparam,const double &dparam,const string &sparam)
  {
   if(QNEClicked(UID,"_b1",id,sparam))
      TakeShot(0);
   if(QNEClicked(UID,"_b2",id,sparam))
      TakeShot(1920);
  }

void OnTick()
  {
  }
//+------------------------------------------------------------------+
