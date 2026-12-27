//+------------------------------------------------------------------+
//|                                    QNE_CandleSizeMeter.mq5      |
//|            QNE Free Tools Factory - Day 13                       |
//|  Candle range, body, wicks and range / ATR ratio.               |
//|  Read-only chart tool.                                          |
//+------------------------------------------------------------------+
#property copyright   "QNE Free Tools Factory"
#property link        "https://github.com/jomickone-glitch/Free-MQL5"
#property version     "1.00"
#property description "Candle anatomy: range, body, wicks, ATR ratio."
#property description "Read-only tool: never sends orders."
#property indicator_chart_window

#include <QNE/QNEPanel.mqh>

input int  InpATRPeriod  = 14; // ATR period
input bool InpUseLiveBar = false; // Use current bar (false = last closed)
input int  InpX          = 10;  // Panel X offset
input int  InpY          = 30;  // Panel Y offset

const string UID = "QNE_CSM_";
int g_atrHandle = INVALID_HANDLE;

//+------------------------------------------------------------------+
int OnInit()
  {
   g_atrHandle = iATR(_Symbol, _Period, InpATRPeriod);
   EventSetTimer(1);
   BuildPanel();
   Update();
   return(INIT_SUCCEEDED);
  }
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   EventKillTimer();
   if(g_atrHandle != INVALID_HANDLE)
      IndicatorRelease(g_atrHandle);
   QNEPrefixDelete(UID);
   ChartRedraw();
  }
//+------------------------------------------------------------------+
void BuildPanel()
  {
   int x = InpX, y = InpY, w = 260;
   QNEHeader(UID, x, y, w, "CANDLE SIZE", "DAY 13 / FREE");
   QNERect(UID, "_body", x, y + 30, w, 170, QNE_PANEL, QNE_BORDER);

   int lx = x + 12, vx = x + 155, r = y + 42;
   QNELabel(UID, "t0", lx, r,      "Candle range", QNE_MUTED);
   QNELabel(UID, "v0", vx, r,      "n/a", QNE_ACCENT, 12);
   QNELabel(UID, "t1", lx, r + 26, "Body",        QNE_MUTED);
   QNELabel(UID, "v1", vx, r + 26, "n/a");
   QNELabel(UID, "t2", lx, r + 52, "Upper wick",  QNE_MUTED);
   QNELabel(UID, "v2", vx, r + 52, "n/a");
   QNELabel(UID, "t3", lx, r + 78, "Lower wick",  QNE_MUTED);
   QNELabel(UID, "v3", vx, r + 78, "n/a");
   QNELabel(UID, "t4", lx, r + 104,"Range / ATR", QNE_MUTED);
   QNELabel(UID, "v4", vx, r + 104,"n/a");
   QNELabel(UID, "t5", lx, r + 130,"Direction",   QNE_MUTED);
   QNELabel(UID, "v5", vx, r + 130,"n/a");
   QNERedraw();
  }
//+------------------------------------------------------------------+
void Update()
  {
   int shift = InpUseLiveBar ? 0 : 1;
   double op = iOpen(_Symbol, _Period, shift);
   double hi = iHigh(_Symbol, _Period, shift);
   double lo = iLow(_Symbol, _Period, shift);
   double cl = iClose(_Symbol, _Period, shift);
   double pip = QNEPipSize();

   if(op <= 0.0 || hi <= 0.0 || lo <= 0.0 || cl <= 0.0 || pip <= 0.0)
      return;

   double range  = hi - lo;
   double body   = MathAbs(cl - op);
   double upWick = hi - MathMax(op, cl);
   double loWick = MathMin(op, cl) - lo;

   double atr = 0.0;
   if(g_atrHandle != INVALID_HANDLE)
     {
      double buf[1];
      ArraySetAsSeries(buf, true);
      if(CopyBuffer(g_atrHandle, 0, 0, 1, buf) == 1)
         atr = buf[0];
     }

   QNESetText(UID, "v0", DoubleToString(range / pip, 1) + " pips", QNE_ACCENT);
   QNESetText(UID, "v1", DoubleToString(body / pip, 1) + " pips",
              cl >= op ? QNE_GREEN : QNE_RED);
   QNESetText(UID, "v2", DoubleToString(upWick / pip, 1) + " pips");
   QNESetText(UID, "v3", DoubleToString(loWick / pip, 1) + " pips");
   QNESetText(UID, "v4", atr > 0.0 ? DoubleToString(range / atr, 2) + " x" : "n/a");
   QNESetText(UID, "v5", cl >= op ? "BULLISH" : "BEARISH",
              cl >= op ? QNE_GREEN : QNE_RED);
   QNERedraw();
  }
//+------------------------------------------------------------------+
void OnTimer() { Update(); }
//+------------------------------------------------------------------+
int OnCalculate(const int rates_total, const int prev_calculated,
                const datetime &time[], const double &open[],
                const double &high[], const double &low[],
                const double &close[], const long &tick_volume[],
                const long &volume[], const int &spread[])
  {
   return(rates_total);
  }
//+------------------------------------------------------------------+
