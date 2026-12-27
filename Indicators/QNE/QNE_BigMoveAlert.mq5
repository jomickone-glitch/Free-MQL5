//+------------------------------------------------------------------+
//|                  QNE_BigMoveAlert.mq5                            |
//|              QNE Free Tools Factory - Free tool #45              |
//|       Flags bars whose range exceeds N x ATR with a star marker. |
//+------------------------------------------------------------------+
#property copyright   "QNE Free Tools Factory"
#property link        "https://github.com/jomickone-glitch/Free-MQL5"
#property version     "1.00"
#property description "Big move alert: bar range vs ATR, star markers and hot bar count."
#property description "Read-only tool: never sends orders."
#property indicator_chart_window

#include <QNE/QNEPanel.mqh>

input int    InpATRPeriod  = 14;   // ATR period
input double InpMultiplier = 2.5;  // Hot bar multiplier
input bool   InpAlertOn    = true; // Popup alert on hot bar
input int    InpLookBack   = 50;   // Hot bar lookback window (bars)
input int    InpX          = 10;   // Panel X offset
input int    InpY          = 30;   // Panel Y offset

const string UID = "QNE_BMA_";

int      g_hATR         = INVALID_HANDLE;
datetime g_lastBar      = 0;
datetime g_lastAlertBar = 0;

//+------------------------------------------------------------------+
int OnInit()
  {
   if(InpATRPeriod < 1 || InpMultiplier <= 0.0 || InpLookBack < 1)
      return(INIT_PARAMETERS_INCORRECT);

   g_hATR = iATR(_Symbol, PERIOD_CURRENT, InpATRPeriod);
   if(g_hATR == INVALID_HANDLE)
      return(INIT_FAILED);

   EventSetTimer(1);
   BuildPanel();
   return(INIT_SUCCEEDED);
  }
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   EventKillTimer();
   if(g_hATR != INVALID_HANDLE)
      IndicatorRelease(g_hATR);
   QNEPrefixDelete(UID);
   ChartRedraw();
  }
//+------------------------------------------------------------------+
void OnTimer()
  {
   if(IsNewBar())
      Evaluate();
  }
//+------------------------------------------------------------------+
void BuildPanel()
  {
   int x = InpX, y = InpY, w = 250;
   QNEHeader(UID, x, y, w, "BIG MOVE", "IMPULSE");
   QNERect(UID, "_body", x, y + 30, w, 166, QNE_PANEL, QNE_BORDER);

   int lx = x + 12, vx = x + 140, r = y + 42;
   QNELabel(UID, "t_rng", lx, r,       "Last bar range", QNE_MUTED);
   QNELabel(UID, "v_rng", vx, r,       "n/a",            QNE_ACCENT, 12);
   QNELabel(UID, "t_atr", lx, r + 26,  "ATR",             QNE_MUTED);
   QNELabel(UID, "v_atr", vx, r + 26,  "n/a");
   QNELabel(UID, "t_rat", lx, r + 52,  "Ratio",           QNE_MUTED);
   QNELabel(UID, "v_rat", vx, r + 52,  "n/a",             QNE_YELLOW);
   QNELabel(UID, "t_vrd", lx, r + 78,  "Verdict",         QNE_MUTED);
   QNELabel(UID, "v_vrd", vx, r + 78,  "n/a",             QNE_TEXT, 12);
   QNELabel(UID, "t_cnt", lx, r + 104, "Hot bars",        QNE_MUTED);
   QNELabel(UID, "v_cnt", vx, r + 104, "n/a");
   QNELabel(UID, "t_note", lx, r + 130,
            "stars drawn live, not on history", QNE_MUTED, 8);
   QNERedraw();
  }
//+------------------------------------------------------------------+
bool IsNewBar()
  {
   datetime t = iTime(_Symbol, PERIOD_CURRENT, 0);
   if(t > 0 && t != g_lastBar)
     {
      g_lastBar = t;
      return(true);
     }
   return(false);
  }
//+------------------------------------------------------------------+
void ShowNA()
  {
   QNESetText(UID, "v_rng", "n/a", QNE_MUTED);
   QNESetText(UID, "v_atr", "n/a", QNE_MUTED);
   QNESetText(UID, "v_rat", "n/a", QNE_MUTED);
   QNESetText(UID, "v_vrd", "WAITING", QNE_MUTED);
   QNESetText(UID, "v_cnt", "n/a", QNE_MUTED);
   QNERedraw();
  }
//+------------------------------------------------------------------+
//| Draw a yellow star above/below the hot bar plus ratio text       |
//+------------------------------------------------------------------+
void DrawHotBar(const datetime t, const double op, const double cl,
                const double hi, const double lo, const double ratio)
  {
   bool   bullish = (cl >= op);
   double price   = (bullish ? hi : lo);
   string nm      = UID + "M_" + IntegerToString((long)t);

   if(ObjectFind(0, nm) < 0)
      ObjectCreate(0, nm, OBJ_ARROW, 0, t, price);
   ObjectSetInteger(0, nm, OBJPROP_ARROWCODE, 171);
   ObjectSetInteger(0, nm, OBJPROP_COLOR, QNE_YELLOW);
   ObjectSetInteger(0, nm, OBJPROP_WIDTH, 1);
   ObjectSetInteger(0, nm, OBJPROP_ANCHOR, bullish ? ANCHOR_BOTTOM : ANCHOR_TOP);
   ObjectSetInteger(0, nm, OBJPROP_BACK, false);
   ObjectSetInteger(0, nm, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, nm, OBJPROP_HIDDEN, true);

   double pip = QNEPipSize();
   double off = (pip > 0.0 ? pip * 2.0 : 0.0);
   double tp  = (bullish ? price + off : price - off);
   string tn  = nm + "_T";
   if(ObjectFind(0, tn) < 0)
      ObjectCreate(0, tn, OBJ_TEXT, 0, t, tp);
   ObjectSetString(0, tn, OBJPROP_TEXT, StringFormat("x%.1f", ratio));
   ObjectSetString(0, tn, OBJPROP_FONT, QNE_FONT);
   ObjectSetInteger(0, tn, OBJPROP_FONTSIZE, 8);
   ObjectSetInteger(0, tn, OBJPROP_COLOR, QNE_YELLOW);
   ObjectSetInteger(0, tn, OBJPROP_ANCHOR, bullish ? ANCHOR_LEFT_LOWER : ANCHOR_LEFT_UPPER);
   ObjectSetInteger(0, tn, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, tn, OBJPROP_HIDDEN, true);
   QNERedraw();
  }
//+------------------------------------------------------------------+
//| Evaluate the just-closed bar and refresh the panel               |
//+------------------------------------------------------------------+
void Evaluate()
  {
   int lb   = MathMax(1, InpLookBack);
   int need = MathMax(InpATRPeriod + 2, lb + 2);
   if(Bars(_Symbol, PERIOD_CURRENT) < need)
     {
      ShowNA();
      return;
     }

   double   atr[], hi[], lo[], cl[], op[];
   datetime tm[];
   ArraySetAsSeries(atr, true);
   ArraySetAsSeries(hi, true);
   ArraySetAsSeries(lo, true);
   ArraySetAsSeries(cl, true);
   ArraySetAsSeries(op, true);
   ArraySetAsSeries(tm, true);

   if(CopyBuffer(g_hATR, 0, 1, lb, atr) < lb)
     {
      ShowNA();
      return;
     }
   if(CopyHigh(_Symbol, PERIOD_CURRENT, 1, lb, hi) < lb)
     {
      ShowNA();
      return;
     }
   if(CopyLow(_Symbol, PERIOD_CURRENT, 1, lb, lo) < lb)
     {
      ShowNA();
      return;
     }
   if(CopyClose(_Symbol, PERIOD_CURRENT, 1, lb, cl) < lb)
     {
      ShowNA();
      return;
     }
   if(CopyOpen(_Symbol, PERIOD_CURRENT, 1, lb, op) < lb)
     {
      ShowNA();
      return;
     }
   if(CopyTime(_Symbol, PERIOD_CURRENT, 1, lb, tm) < lb)
     {
      ShowNA();
      return;
     }

   double pip = QNEPipSize();
   if(pip <= 0.0)
      return;

   double range = hi[0] - lo[0];
   double atrV  = atr[0];
   double ratio = (atrV > 0.0 ? range / atrV : 0.0);
   bool   isHot = (atrV > 0.0 && range >= InpMultiplier * atrV);

   if(isHot)
     {
      DrawHotBar(tm[0], op[0], cl[0], hi[0], lo[0], ratio);
      if(InpAlertOn && g_lastAlertBar != tm[0])
        {
         g_lastAlertBar = tm[0];
         Alert(_Symbol, " big move: bar range is ",
               DoubleToString(ratio, 1), "x ATR");
        }
     }

   int hot = 0;
   for(int k = 0; k < lb; k++)
     {
      if(atr[k] <= 0.0)
         continue;
      if(hi[k] - lo[k] >= InpMultiplier * atr[k])
         hot++;
     }

   QNESetText(UID, "v_rng", DoubleToString(range / pip, 1) + " pips", QNE_ACCENT);
   QNESetText(UID, "v_atr", DoubleToString(atrV / pip, 1) + " pips", QNE_TEXT);
   QNESetText(UID, "v_rat", (atrV > 0.0 ? StringFormat("x%.2f", ratio) : "n/a"),
              isHot ? QNE_YELLOW : QNE_TEXT);
   QNESetText(UID, "v_vrd", isHot ? "HOT" : "CALM", isHot ? QNE_YELLOW : QNE_GREEN);
   QNESetText(UID, "v_cnt", StringFormat("%d / %d", hot, lb), QNE_TEXT);
   QNERedraw();
  }
//+------------------------------------------------------------------+
int OnCalculate(const int rates_total, const int prev_calculated,
                const datetime &time[], const double &open[],
                const double &high[], const double &low[],
                const double &close[], const long &tick_volume[],
                const long &volume[], const int &spread[])
  {
   if(IsNewBar())
      Evaluate();
   return(rates_total);
  }
//+------------------------------------------------------------------+
