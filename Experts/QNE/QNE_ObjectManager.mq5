//+------------------------------------------------------------------+
//|                                             QNE_ObjectManager.mq5 |
//|              QNE Free Tools Factory - Free tool #29              |
//|      Chart object manager: count, inspect, bulk-clean objects    |
//+------------------------------------------------------------------+
#property copyright "QNE Free Tools Factory"
#property link      "https://github.com/jomickone-glitch/Free-MQL5"
#property version   "1.00"
#property description "Lists how many objects each type has and cleans them up."
#property description "Read-only panel; cleanup only removes drawings, never trades."

#define UID "QNE_OBJ_"
#define PX  12
#define PY  140
#define PW  230
#define PH  170

int OnInit()
  {
   Draw();
   Refresh();
   return INIT_SUCCEEDED;
  }

void OnDeinit(const int reason)
  {
   QNEPrefixDelete(UID);
   ChartRedraw();
  }

void Draw()
  {
   QNEHeader(UID,PX,PY,PW,"Object Manager","CHART CARE");
   QNERect(UID,"_body",PX,PY+30,PW,PH,QNE_PANEL);
   int y=PY+40;
   QNELabel(UID,"_l0",PX+10,y,"Lines",QNE_MUTED,9);        y+=20;
   QNELabel(UID,"_l1",PX+10,y,"Shapes",QNE_MUTED,9);       y+=20;
   QNELabel(UID,"_l2",PX+10,y,"Text / Labels",QNE_MUTED,9);y+=20;
   QNELabel(UID,"_l3",PX+10,y,"Buttons / Edits",QNE_MUTED,9);y+=20;
   QNELabel(UID,"_l4",PX+10,y,"Other",QNE_MUTED,9);       y+=20;
   QNELabel(UID,"_l5",PX+10,y,"Total",QNE_MUTED,9);       y+=26;
   QNEButton(UID,"_bdel",PX+10,PY+160,100,22,"Delete drawings");
   QNEButton(UID,"_bclean",PX+120,PY+160,100,22,"Clean all");
   ChartRedraw();
  }

bool IsLine(const string type)
  {
   return (type=="TREND" || type=="HLINE" || type=="VLINE" ||
           type=="CHANNEL" || type=="GANNLINE" || type=="EQUIDISTANT_CHANNEL");
  }

bool IsShape(const string type)
  {
   return (type=="RECTANGLE" || type=="ELLIPSE" || type=="TRIANGLE" ||
           type=="CIRCLE" || type=="FIBO" || type=="GANNsq");
  }

bool IsText(const string type)
  {
   return (type=="TEXT" || type=="LABEL" || type=="ARROW" || type=="ARROW_UP" || type=="BITMAP");
  }

bool IsUI(const string type)
  {
   return (type=="BUTTON" || type=="EDIT" || type=="RECTANGLE_LABEL");
  }

string ObjTypeName(const long t)
  {
   string s=EnumToString((ENUM_OBJECT)t);
   StringReplace(s,"OBJ_","");
   return s;
  }

void Refresh()
  {
   int lines=0,shapes=0,texts=0,ui=0,other=0;
   int total=ObjectsTotal(0,-1,-1);
   for(int i=0;i<total;i++)
     {
      long t=(long)ObjectGetInteger(0,ObjectName(0,i,-1,-1),OBJPROP_TYPE);
      string tn=ObjTypeName(t);
      if(IsUI(tn))          ui++;
      else if(IsLine(tn))   lines++;
      else if(IsShape(tn))  shapes++;
      else if(IsText(tn))   texts++;
      else                  other++;
     }
   QNESetText(UID,"_v0",string(lines),QNE_ACCENT);
   QNESetText(UID,"_v1",string(shapes),QNE_ACCENT);
   QNESetText(UID,"_v2",string(texts),QNE_ACCENT);
   QNESetText(UID,"_v3",string(ui),QNE_ACCENT);
   QNESetText(UID,"_v4",string(other),QNE_ACCENT);
   QNESetText(UID,"_v5",string(total),QNE_TEXT);
   QNERedraw();
  }

bool DeleteByTypes(bool lines,bool shapes,bool texts,bool ui,bool other)
  {
   int removed=0;
   int total=ObjectsTotal(0,-1,-1);
   for(int i=total-1;i>=0;i--)
     {
      string nm=ObjectName(0,i,-1,-1);
      long t=(long)ObjectGetInteger(0,nm,OBJPROP_TYPE);
      string tn=ObjTypeName(t);
      bool hit=false;
      if(IsUI(tn))          hit=ui;
      else if(IsLine(tn))   hit=lines;
      else if(IsShape(tn))  hit=shapes;
      else if(IsText(tn))   hit=texts;
      else                  hit=other;
      if(hit)
        {
         ObjectDelete(0,nm);
         removed++;
        }
     }
   ChartRedraw();
   Refresh();
   QNESetText(UID,"_v5",string(removed)+" removed",QNE_GREEN);
   return true;
  }

void OnChartEvent(const int id,const long &lparam,const double &dparam,const string &sparam)
  {
   if(QNEClicked(UID,"_bdel",id,sparam))
      DeleteByTypes(true,true,true,false,false);   // drawings only, keep UI panels
   if(QNEClicked(UID,"_bclean",id,sparam))
      DeleteByTypes(true,true,true,true,true);     // full cleanup
  }

void OnTick()
  {
  }
//+------------------------------------------------------------------+
