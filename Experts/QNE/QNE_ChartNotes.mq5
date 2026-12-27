//+------------------------------------------------------------------+
//|                                               QNE_ChartNotes.mq5 |
//|              QNE Free Tools Factory - Free tool #23              |
//|        Sticky notes on the chart (editable OBJ_EDIT boxes)       |
//+------------------------------------------------------------------+
#property copyright "QNE Free Tools Factory"
#property link      "https://github.com/jomickone-glitch/Free-MQL5"
#property version   "1.00"
#property description "Add sticky notes on any chart. Notes persist with the chart."
#property description "No trading at all: pure annotation utility."

#define UID   "QNE_NOTE_"
#define MAXN  10
#define PX    12
#define PY    140
#define PW    210
#define PH    120

int g_count=0;

int OnInit()
  {
   // count notes that already exist on this chart (loaded from template)
   g_count=0;
   for(int i=ObjectsTotal(0,-1,-1)-1;i>=0;i--)
     {
      string nm=ObjectName(0,i,-1,-1);
      if(StringFind(nm,UID)==0 && StringFind(nm,"_note")>=0)
         g_count++;
     }
   Draw();
   return INIT_SUCCEEDED;
  }

void OnDeinit(const int reason)
  {
   // note: do NOT delete the notes on deinit? We do delete UI but keep notes
   QNEPrefixDelete(UID);
   ChartRedraw();
  }

void Draw()
  {
   QNEHeader(UID,PX,PY,PW,"Chart Notes","UTILITY");
   QNERect(UID,"_body",PX,PY+30,PW,PH,QNE_PANEL);
   QNELabel(UID,"_status",PX+10,PY+40,"Notes: 0 / 10",QNE_MUTED,9);
   QNELabel(UID,"_hint",PX+10,PY+58,"Double-click note to edit text",QNE_MUTED,8);
   QNEButton(UID,"_add",PX+10,PY+80,90,24,"+ Add note");
   QNEButton(UID,"_clear",PX+110,PY+80,90,24,"Clear all");
   ChartRedraw();
  }

void AddNote()
  {
   if(g_count>=MAXN)
     {
      QNESetText(UID,"_status","Max 10 notes",QNE_RED);
      QNERedraw();
      return;
     }
   g_count++;
   string nm=QNEName(UID,"_note"+string(g_count));
   int x=PX+PW+30;
   int y=PY+40+((g_count-1)%5)*60;
   if(ObjectFind(0,nm)<0)
      ObjectCreate(0,nm,OBJ_EDIT,0,0,0);
   ObjectSetInteger(0,nm,OBJPROP_XDISTANCE,x);
   ObjectSetInteger(0,nm,OBJPROP_YDISTANCE,y);
   ObjectSetInteger(0,nm,OBJPROP_XSIZE,200);
   ObjectSetInteger(0,nm,OBJPROP_YSIZE,46);
   ObjectSetString(0,nm,OBJPROP_TEXT,"Note #"+string(g_count)+": ..." );
   ObjectSetString(0,nm,OBJPROP_FONT,QNE_FONT);
   ObjectSetInteger(0,nm,OBJPROP_FONTSIZE,9);
   ObjectSetInteger(0,nm,OBJPROP_COLOR,QNE_TEXT);
   ObjectSetInteger(0,nm,OBJPROP_BGCOLOR,QNE_CARD);
   ObjectSetInteger(0,nm,OBJPROP_BORDER_COLOR,QNE_ACCENT);
   ObjectSetInteger(0,nm,OBJPROP_SELECTABLE,true);
   ObjectSetInteger(0,nm,OBJPROP_SELECTED,false);
   ObjectSetInteger(0,nm,OBJPROP_READONLY,false);
   QNESetText(UID,"_status","Notes: "+string(g_count)+" / 10",QNE_ACCENT);
   QNERedraw();
  }

void ClearNotes()
  {
   for(int i=1;i<=MAXN;i++)
      ObjectDelete(0,QNEName(UID,"_note"+string(i)));
   g_count=0;
   QNESetText(UID,"_status","Notes: 0 / 10",QNE_MUTED);
   QNERedraw();
  }

void OnChartEvent(const int id,const long &lparam,const double &dparam,const string &sparam)
  {
   if(QNEClicked(UID,"_add",id,sparam))
      AddNote();
   if(QNEClicked(UID,"_clear",id,sparam))
      ClearNotes();
  }

void OnTick()
  {
  }
//+------------------------------------------------------------------+
