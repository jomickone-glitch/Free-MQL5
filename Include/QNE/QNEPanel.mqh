//+------------------------------------------------------------------+
//|                                                 QNE/QNEPanel.mqh |
//|             QNE Free Tools Factory - shared panel framework      |
//|        Dark UI inspired by the QNE dashboard visual identity     |
//+------------------------------------------------------------------+
#property copyright "QNE Free Tools Factory"
#property link      "https://github.com/jomickone-glitch/Free-MQL5"
#property version   "1.00"

//--- QNE visual identity: dark surfaces, cyan accent, clean text
#define QNE_BG       C'11,14,20'    // deep background  #0B0E14
#define QNE_PANEL    C'17,21,30'    // panel surface    #11151E
#define QNE_CARD     C'24,29,40'    // card surface     #181D28
#define QNE_BORDER   C'33,38,45'    // border           #21262D
#define QNE_TEXT     C'230,237,243' // main text        #E6EDF3
#define QNE_MUTED    C'139,148,158' // secondary text   #8B949E
#define QNE_ACCENT   C'0,229,255'   // cyan accent      #00E5FF
#define QNE_GREEN    C'46,160,67'   // positive         #2EA043
#define QNE_RED      C'248,81,73'   // negative         #F85149
#define QNE_YELLOW   C'210,168,49'  // warning          #D2A831
#define QNE_FONT     "Calibri"

//+------------------------------------------------------------------+
//| Object name helper: every QNE object is prefixed by the tool uid |
//+------------------------------------------------------------------+
string QNEName(const string uid,const string n)
  {
   return uid+n;
  }

//+------------------------------------------------------------------+
//| Flat rectangle panel                                              |
//+------------------------------------------------------------------+
void QNERect(const string uid,const string n,const int x,const int y,
             const int w,const int h,const color bg,
             const color border=QNE_BORDER)
  {
   string nm=QNEName(uid,n);
   if(ObjectFind(0,nm)<0)
      ObjectCreate(0,nm,OBJ_RECTANGLE_LABEL,0,0,0);
   ObjectSetInteger(0,nm,OBJPROP_XDISTANCE,x);
   ObjectSetInteger(0,nm,OBJPROP_YDISTANCE,y);
   ObjectSetInteger(0,nm,OBJPROP_XSIZE,w);
   ObjectSetInteger(0,nm,OBJPROP_YSIZE,h);
   ObjectSetInteger(0,nm,OBJPROP_BGCOLOR,bg);
   ObjectSetInteger(0,nm,OBJPROP_BORDER_TYPE,BORDER_FLAT);
   ObjectSetInteger(0,nm,OBJPROP_COLOR,border);
   ObjectSetInteger(0,nm,OBJPROP_CORNER,CORNER_LEFT_UPPER);
   ObjectSetInteger(0,nm,OBJPROP_BACK,false);
   ObjectSetInteger(0,nm,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(0,nm,OBJPROP_HIDDEN,true);
   ObjectSetInteger(0,nm,OBJPROP_ZORDER,0);
  }

//+------------------------------------------------------------------+
//| Text label                                                        |
//+------------------------------------------------------------------+
void QNELabel(const string uid,const string n,const int x,const int y,
              const string text,const color fg=QNE_TEXT,const int fs=9)
  {
   string nm=QNEName(uid,n);
   if(ObjectFind(0,nm)<0)
      ObjectCreate(0,nm,OBJ_LABEL,0,0,0);
   ObjectSetInteger(0,nm,OBJPROP_XDISTANCE,x);
   ObjectSetInteger(0,nm,OBJPROP_YDISTANCE,y);
   ObjectSetString(0,nm,OBJPROP_TEXT,text);
   ObjectSetString(0,nm,OBJPROP_FONT,QNE_FONT);
   ObjectSetInteger(0,nm,OBJPROP_FONTSIZE,fs);
   ObjectSetInteger(0,nm,OBJPROP_COLOR,fg);
   ObjectSetInteger(0,nm,OBJPROP_CORNER,CORNER_LEFT_UPPER);
   ObjectSetInteger(0,nm,OBJPROP_ANCHOR,ANCHOR_LEFT_UPPER);
   ObjectSetInteger(0,nm,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(0,nm,OBJPROP_HIDDEN,true);
   ObjectSetInteger(0,nm,OBJPROP_ZORDER,1);
  }

//+------------------------------------------------------------------+
//| Push button                                                       |
//+------------------------------------------------------------------+
void QNEButton(const string uid,const string n,const int x,const int y,
               const int w,const int h,const string text,
               const color bg=QNE_PANEL,const color fg=QNE_ACCENT,
               const int fs=9)
  {
   string nm=QNEName(uid,n);
   if(ObjectFind(0,nm)<0)
      ObjectCreate(0,nm,OBJ_BUTTON,0,0,0);
   ObjectSetInteger(0,nm,OBJPROP_XDISTANCE,x);
   ObjectSetInteger(0,nm,OBJPROP_YDISTANCE,y);
   ObjectSetInteger(0,nm,OBJPROP_XSIZE,w);
   ObjectSetInteger(0,nm,OBJPROP_YSIZE,h);
   ObjectSetString(0,nm,OBJPROP_TEXT,text);
   ObjectSetString(0,nm,OBJPROP_FONT,QNE_FONT);
   ObjectSetInteger(0,nm,OBJPROP_FONTSIZE,fs);
   ObjectSetInteger(0,nm,OBJPROP_COLOR,fg);
   ObjectSetInteger(0,nm,OBJPROP_BGCOLOR,bg);
   ObjectSetInteger(0,nm,OBJPROP_BORDER_COLOR,QNE_BORDER);
   ObjectSetInteger(0,nm,OBJPROP_CORNER,CORNER_LEFT_UPPER);
   ObjectSetInteger(0,nm,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(0,nm,OBJPROP_HIDDEN,true);
   ObjectSetInteger(0,nm,OBJPROP_STATE,false);
   ObjectSetInteger(0,nm,OBJPROP_ZORDER,2);
  }

//+------------------------------------------------------------------+
//| Chart event: was this button clicked?                             |
//+------------------------------------------------------------------+
bool QNEClicked(const string uid,const string n,const int id,
                const string &sparam)
  {
   return (id==CHARTEVENT_OBJECT_CLICK && sparam==QNEName(uid,n));
  }

//+------------------------------------------------------------------+
//| Update label text and color in one call                           |
//+------------------------------------------------------------------+
void QNESetText(const string uid,const string n,const string text,
                const color fg=QNE_TEXT)
  {
   string nm=QNEName(uid,n);
   ObjectSetString(0,nm,OBJPROP_TEXT,text);
   ObjectSetInteger(0,nm,OBJPROP_COLOR,fg);
  }

//+------------------------------------------------------------------+
//| Standard panel header: dark title bar with cyan brand             |
//+------------------------------------------------------------------+
void QNEHeader(const string uid,const int x,const int y,const int w,
               const string title,const string tagline)
  {
   QNERect(uid,"_bg",x,y,w,30,QNE_BG,QNE_BORDER);
   QNELabel(uid,"_title",x+10,y+6,"QNE",QNE_ACCENT,12);
   QNELabel(uid,"_name",x+45,y+8,title,QNE_TEXT,10);
   QNELabel(uid,"_tag",x+w-10,y+9,tagline,QNE_MUTED,8);
   ObjectSetInteger(0,QNEName(uid,"_tag"),OBJPROP_ANCHOR,ANCHOR_RIGHT_UPPER);
  }

//+------------------------------------------------------------------+
//| Delete every object belonging to a tool (prefix based)            |
//+------------------------------------------------------------------+
void QNEPrefixDelete(const string uid)
  {
   int total=ObjectsTotal(0,-1,-1);
   for(int i=total-1;i>=0;i--)
     {
      string nm=ObjectName(0,i,-1,-1);
      if(StringFind(nm,uid)==0)
         ObjectDelete(0,nm);
     }
  }

//+------------------------------------------------------------------+
//| Pip size of the current symbol (10 points on 3/5 digit quotes)    |
//+------------------------------------------------------------------+
double QNEPipSize()
  {
   int d=(int)SymbolInfoInteger(_Symbol,SYMBOL_DIGITS);
   if(d==3 || d==5)
      return SymbolInfoDouble(_Symbol,SYMBOL_POINT)*10.0;
   return SymbolInfoDouble(_Symbol,SYMBOL_POINT);
  }

//+------------------------------------------------------------------+
//| Convert a price distance to pips                                  |
//+------------------------------------------------------------------+
double QNEPointsToPips(const double pips_size,const double dist)
  {
   if(pips_size<=0.0)
      return 0.0;
   return dist/pips_size;
  }

//+------------------------------------------------------------------+
//| Clamp a volume to the symbol volume step and limits               |
//+------------------------------------------------------------------+
double QNEClampVolume(double lots)
  {
   double vmin =SymbolInfoDouble(_Symbol,SYMBOL_VOLUME_MIN);
   double vmax =SymbolInfoDouble(_Symbol,SYMBOL_VOLUME_MAX);
   double vstep=SymbolInfoDouble(_Symbol,SYMBOL_VOLUME_STEP);
   if(vstep>0.0)
      lots=MathFloor(lots/vstep)*vstep;
   if(lots<vmin) lots=vmin;
   if(lots>vmax) lots=vmax;
   return lots;
  }

//+------------------------------------------------------------------+
//| Standard shared repaint                                           |
//+------------------------------------------------------------------+
void QNERedraw()
  {
   ChartRedraw();
  }
//+------------------------------------------------------------------+
