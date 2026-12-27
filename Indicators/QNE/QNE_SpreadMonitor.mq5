//+------------------------------------------------------------------+
//|                                      QNE_SpreadMonitor.mq5      |
//|            QNE Free Tools Factory - Day 04                       |
//|  Current, average and maximum spread. Read-only chart tool.     |
//+------------------------------------------------------------------+
#property copyright   "QNE Free Tools Factory"
#property link        "https://github.com/jomickone-glitch/Free-MQL5"
#property version     "1.00"
#property description "Spread monitor: current, running average and maximum."
#property description "Read-only tool: never sends orders."
#property indicator_chart_window

#include <QNE/QNEPanel.mqh>

input bool InpShowPips  = true; // Show pips instead of points
input int  InpX         = 10;   // Panel X offset
input int  InpY         = 30;   // Panel Y offset

const string UID = "QNE_SPR_";

double g_sum   = 0.0;
int    g_count = 0;
double g_max   = 0.0;

//+------------------------------------------------------------------+
int OnInit()
  {
   EventSetTimer(1);
   BuildPanel();
   Update();
   return(INIT_SUCCEEDED);
  }
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   EventKillTimer();
   QNEPrefixDelete(UID);
   ChartRedraw();
  }
//+------------------------------------------------------------------+
void OnTimer()
  {
   Update();
  }
//+------------------------------------------------------------------+
void BuildPanel()
  {
   int x = InpX, y = InpY, w = 240;
   QNEHeader(UID, x, y, w, "SPREAD", "DAY 04 / FREE");
   QNERect(UID, "_body", x, y + 30, w, 140, QNE_PANEL, QNE_BORDER);

   int lx = x + 12, vx = x + 130, r = y + 42;
   QNELabel(UID, "t_cur", lx, r,      "Current", QNE_MUTED);
   QNELabel(UID, "v_cur", vx, r,      "n/a",     QNE_ACCENT, 12);
   QNELabel(UID, "t_avg", lx, r + 26, "Average", QNE_MUTED);
   QNELabel(UID, "v_avg", vx, r + 26, "n/a");
   QNELabel(UID, "t_max", lx, r + 52, "Maximum", QNE_MUTED);
   QNELabel(UID, "v_max", vx, r + 52, "n/a",     QNE_YELLOW);
   QNELabel(UID, "t_cnt", lx, r + 78, "Samples",  QNE_MUTED);
   QNELabel(UID, "v_cnt", vx, r + 78, "0");
   QNEButton(UID, "b_rst", x + 12, r + 104, 80, 24, "RESET");
   QNERedraw();
  }
//+------------------------------------------------------------------+
void Update()
  {
   MqlTick tick;
   if(!SymbolInfoTick(_Symbol, tick))
      return;

   double point = SymbolInfoDouble(_Symbol, SYMBOL_POINT);
   if(point <= 0.0)
      return;

   double sprPoints = (tick.ask - tick.bid) / point;
   double sprPips   = sprPoints * point / QNEPipSize();
   string unit      = InpShowPips ? " pips" : " pts";
   double shown     = InpShowPips ? sprPips : sprPoints;

   g_sum += shown;
   g_count++;
   if(shown > g_max)
      g_max = shown;

   color c = QNE_GREEN;
   if(sprPips > 3.0)
      c = QNE_YELLOW;
   if(sprPips > 8.0)
      c = QNE_RED;

   QNESetText(UID, "v_cur", DoubleToString(shown, 1) + unit, c);
   QNESetText(UID, "v_avg", (g_count > 0 ? DoubleToString(g_sum / g_count, 1) : "n/a") + unit);
   QNESetText(UID, "v_max", DoubleToString(g_max, 1) + unit);
   QNESetText(UID, "v_cnt", IntegerToString(g_count));
   QNERedraw();
  }
//+------------------------------------------------------------------+
void OnChartEvent(const int id, const long &lparam,
                  const double &dparam, const string &sparam)
  {
   if(QNEClicked(UID, "b_rst", id, sparam))
     {
      g_sum   = 0.0;
      g_count = 0;
      g_max   = 0.0;
      Update();
     }
  }
//+------------------------------------------------------------------+
int OnCalculate(const int rates_total, const int prev_calculated,
                const datetime &time[], const double &open[],
                const double &high[], const double &low[],
                const double &close[], const long &tick_volume[],
                const long &volume[], const int &spread[])
  {
   Update();
   return(rates_total);
  }
//+------------------------------------------------------------------+
