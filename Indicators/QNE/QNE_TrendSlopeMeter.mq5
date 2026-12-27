//+------------------------------------------------------------------+
//|                  QNE_TrendSlopeMeter.mq5                         |
//|              QNE Free Tools Factory - Free tool #42              |
//|       MA slope in pips/bar normalized by ATR with verdict.       |
//+------------------------------------------------------------------+
#property copyright   "QNE Free Tools Factory"
#property link        "https://github.com/jomickone-glitch/Free-MQL5"
#property version     "1.00"
#property description "Trend slope meter: SMA slope in pips per bar, ATR-normalized."
#property description "Read-only tool: never sends orders."
#property indicator_chart_window

#include <QNE/QNEPanel.mqh>

input int InpMAPeriod  = 20;  // MA period (SMA)
input int InpSlopeBars = 10;  // Bars used for slope measurement
input int InpX         = 10;  // Panel X offset
input int InpY         = 30;  // Panel Y offset

const string UID = "QNE_TSM_";

#define ATR_PERIOD 14
#define FLAT_LEVEL 0.15

int      g_hMA    = INVALID_HANDLE;
int      g_hATR   = INVALID_HANDLE;
datetime g_lastBar = 0;

//+------------------------------------------------------------------+
int OnInit()
  {
   if(InpMAPeriod < 1 || InpSlopeBars < 1)
      return(INIT_PARAMETERS_INCORRECT);

   g_hMA  = iMA(_Symbol, PERIOD_CURRENT, InpMAPeriod, 0, MODE_SMA, PRICE_CLOSE);
   g_hATR = iATR(_Symbol, PERIOD_CURRENT, ATR_PERIOD);
   if(g_hMA == INVALID_HANDLE || g_hATR == INVALID_HANDLE)
      return(INIT_FAILED);

   EventSetTimer(1);
   BuildPanel();
   Update();
   return(INIT_SUCCEEDED);
  }
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   EventKillTimer();
   if(g_hMA != INVALID_HANDLE)
      IndicatorRelease(g_hMA);
   if(g_hATR != INVALID_HANDLE)
      IndicatorRelease(g_hATR);
   QNEPrefixDelete(UID);
   ChartRedraw();
  }
//+------------------------------------------------------------------+
void OnTimer()
  {
   if(IsNewBar())
      Update();
  }
//+------------------------------------------------------------------+
void BuildPanel()
  {
   int x = InpX, y = InpY, w = 250;
   QNEHeader(UID, x, y, w, "SLOPE METER", "SLOPE");
   QNERect(UID, "_body", x, y + 30, w, 166, QNE_PANEL, QNE_BORDER);

   int lx = x + 12, vx = x + 140, r = y + 42;
   QNELabel(UID, "t_ma",  lx, r,       "MA(" + IntegerToString(InpMAPeriod) + ")", QNE_MUTED);
   QNELabel(UID, "v_ma",  vx, r,       "n/a",  QNE_TEXT);
   QNELabel(UID, "t_slp", lx, r + 26,  "Slope", QNE_MUTED);
   QNELabel(UID, "v_slp", vx, r + 26,  "n/a",  QNE_TEXT);
   QNELabel(UID, "t_atr", lx, r + 52,  "ATR",   QNE_MUTED);
   QNELabel(UID, "v_atr", vx, r + 52,  "n/a",  QNE_MUTED);
   QNELabel(UID, "t_nrm", lx, r + 78,  "Normalized", QNE_MUTED);
   QNELabel(UID, "v_nrm", vx, r + 78,  "n/a",  QNE_TEXT);
   QNELabel(UID, "t_vrd", lx, r + 104, "Verdict",    QNE_MUTED);
   QNELabel(UID, "v_vrd", vx, r + 104, "n/a",  QNE_ACCENT, 12);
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
   QNESetText(UID, "v_ma",  "n/a", QNE_MUTED);
   QNESetText(UID, "v_slp", "n/a", QNE_MUTED);
   QNESetText(UID, "v_atr", "n/a", QNE_MUTED);
   QNESetText(UID, "v_nrm", "n/a", QNE_MUTED);
   QNESetText(UID, "v_vrd", "WAITING", QNE_MUTED);
   QNERedraw();
  }
//+------------------------------------------------------------------+
//| Compute slope on the latest data and refresh the panel           |
//+------------------------------------------------------------------+
void Update()
  {
   int need = InpMAPeriod + InpSlopeBars + 2;
   if(Bars(_Symbol, PERIOD_CURRENT) < need)
     {
      ShowNA();
      return;
     }

   double ma[];
   ArraySetAsSeries(ma, false);
   int copied = CopyBuffer(g_hMA, 0, 0, InpSlopeBars + 1, ma);
   if(copied < InpSlopeBars + 1)
     {
      ShowNA();
      return;
     }

   double atr[];
   ArraySetAsSeries(atr, false);
   int copiedA = CopyBuffer(g_hATR, 0, 0, 2, atr);
   double atrVal = (copiedA >= 1 ? atr[copiedA - 1] : 0.0);

   double pip = QNEPipSize();
   if(pip <= 0.0)
      return;

   double maNow   = ma[InpSlopeBars];
   double maPrevN = ma[0];
   double slopePips = (maNow - maPrevN) / InpSlopeBars / pip;
   double atrPips   = (atrVal > 0.0 ? atrVal / pip : 0.0);
   double norm      = (atrPips > 0.0 ? slopePips / atrPips : 0.0);

   QNESetText(UID, "v_ma", DoubleToString(maNow, _Digits), QNE_TEXT);
   QNESetText(UID, "v_slp", StringFormat("%+.2f pips/bar", slopePips),
              (slopePips >= 0.0 ? QNE_GREEN : QNE_RED));
   QNESetText(UID, "v_atr", (atrPips > 0.0 ? DoubleToString(atrPips, 1) + " pips" : "n/a"),
              QNE_MUTED);
   QNESetText(UID, "v_nrm", (atrPips > 0.0 ? StringFormat("x%.2f", norm) : "n/a"),
              (norm >= 0.0 ? QNE_GREEN : QNE_RED));

   string verdict = "FLAT";
   color  cv      = QNE_YELLOW;
   if(atrPips > 0.0 && MathAbs(norm) >= FLAT_LEVEL)
     {
      if(norm > 0.0)
        {
         verdict = "UP TREND";
         cv      = QNE_GREEN;
        }
      else
        {
         verdict = "DOWN TREND";
         cv      = QNE_RED;
        }
     }
   QNESetText(UID, "v_vrd", verdict, cv);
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
      Update();
   return(rates_total);
  }
//+------------------------------------------------------------------+
