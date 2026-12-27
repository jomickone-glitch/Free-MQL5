//+------------------------------------------------------------------+
//|                  QNE_SpreadHistory.mq5                           |
//|              QNE Free Tools Factory - Free tool #41              |
//|       Hourly spread statistics logger with CSV export.           |
//+------------------------------------------------------------------+
#property copyright   "QNE Free Tools Factory"
#property link        "https://github.com/jomickone-glitch/Free-MQL5"
#property version     "1.00"
#property description "Spread statistics logger: hourly buckets with avg/max tracking."
#property description "Read-only tool: never sends orders."
#property indicator_chart_window

#include <QNE/QNEPanel.mqh>

input int InpX = 10;   // Panel X offset
input int InpY = 30;   // Panel Y offset

const string UID      = "QNE_SPH_";
const string CSV_NAME = "QNE_SpreadHistory.csv";

double   g_sum[24];           // per-hour spread sum (pips)
int      g_cnt[24];           // per-hour sample count
double   g_max[24];           // per-hour max spread (pips)
double   g_last    = 0.0;     // last sampled spread (pips)
int      g_samples = 0;       // total samples taken
datetime g_exportT = 0;       // time of the last CSV export attempt

//+------------------------------------------------------------------+
int OnInit()
  {
   ArrayInitialize(g_sum, 0.0);
   ArrayInitialize(g_cnt, 0);
   ArrayInitialize(g_max, 0.0);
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
   // restore the export button text 3 seconds after a save
   if(g_exportT > 0 && TimeCurrent() - g_exportT >= 3)
     {
      g_exportT = 0;
      ObjectSetString(0, QNEName(UID, "b_csv"), OBJPROP_TEXT, "EXPORT CSV");
      QNERedraw();
     }
   Update();
  }
//+------------------------------------------------------------------+
void BuildPanel()
  {
   int x = InpX, y = InpY, w = 250;
   QNEHeader(UID, x, y, w, "SPREAD HIST", "LOG");
   QNERect(UID, "_body", x, y + 30, w, 196, QNE_PANEL, QNE_BORDER);

   int lx = x + 12, vx = x + 140, r = y + 42;
   QNELabel(UID, "t_lst", lx, r,       "Last spread",  QNE_MUTED);
   QNELabel(UID, "v_lst", vx, r,       "n/a",          QNE_ACCENT, 12);
   QNELabel(UID, "t_hav", lx, r + 26,  "Hour avg",     QNE_MUTED);
   QNELabel(UID, "v_hav", vx, r + 26,  "n/a");
   QNELabel(UID, "t_hmx", lx, r + 52,  "Hour max",     QNE_MUTED);
   QNELabel(UID, "v_hmx", vx, r + 52,  "n/a",          QNE_YELLOW);
   QNELabel(UID, "t_aav", lx, r + 78,  "All-time avg", QNE_MUTED);
   QNELabel(UID, "v_aav", vx, r + 78,  "n/a");
   QNELabel(UID, "t_amx", lx, r + 104, "All-time max", QNE_MUTED);
   QNELabel(UID, "v_amx", vx, r + 104, "n/a",          QNE_YELLOW);
   QNELabel(UID, "t_cnt", lx, r + 130, "Samples",      QNE_MUTED);
   QNELabel(UID, "v_cnt", vx, r + 130, "0");
   QNEButton(UID, "b_csv", x + 12, r + 156, 100, 24, "EXPORT CSV");
   QNERedraw();
  }
//+------------------------------------------------------------------+
//| Sample the current spread into the hourly bucket of this tick    |
//+------------------------------------------------------------------+
void Sample()
  {
   MqlTick tick;
   if(!SymbolInfoTick(_Symbol, tick))
      return;
   double pip = QNEPipSize();
   if(pip <= 0.0 || tick.ask <= 0.0 || tick.bid <= 0.0)
      return;
   double sprPips = (tick.ask - tick.bid) / pip;
   if(sprPips < 0.0)
      return;

   MqlDateTime dt;
   TimeToStruct(TimeCurrent(), dt);
   int h = dt.hour;
   if(h < 0 || h > 23)
      return;

   g_sum[h] += sprPips;
   g_cnt[h]++;
   if(sprPips > g_max[h])
      g_max[h] = sprPips;
   g_last = sprPips;
   g_samples++;
  }
//+------------------------------------------------------------------+
//| Refresh the panel readouts                                       |
//+------------------------------------------------------------------+
void Update()
  {
   MqlDateTime dt;
   TimeToStruct(TimeCurrent(), dt);
   int h = (dt.hour >= 0 && dt.hour <= 23 ? dt.hour : -1);

   double allSum = 0.0;
   double allMax = 0.0;
   int    allCnt = 0;
   for(int i = 0; i < 24; i++)
     {
      allSum += g_sum[i];
      allCnt += g_cnt[i];
      if(g_max[i] > allMax)
         allMax = g_max[i];
     }

   QNESetText(UID, "v_lst",
              (g_samples > 0 ? DoubleToString(g_last, 1) + " pips" : "n/a"),
              QNE_ACCENT);

   if(h >= 0 && g_cnt[h] > 0)
      QNESetText(UID, "v_hav", DoubleToString(g_sum[h] / g_cnt[h], 1) + " pips");
   else
      QNESetText(UID, "v_hav", "n/a", QNE_MUTED);

   if(h >= 0 && g_cnt[h] > 0)
      QNESetText(UID, "v_hmx", DoubleToString(g_max[h], 1) + " pips", QNE_YELLOW);
   else
      QNESetText(UID, "v_hmx", "n/a", QNE_MUTED);

   QNESetText(UID, "v_aav", (allCnt > 0 ? DoubleToString(allSum / allCnt, 1) + " pips" : "n/a"));
   QNESetText(UID, "v_amx", (allCnt > 0 ? DoubleToString(allMax, 1) + " pips" : "n/a"), QNE_YELLOW);
   QNESetText(UID, "v_cnt", IntegerToString(g_samples));
   QNERedraw();
  }
//+------------------------------------------------------------------+
//| Write hourly buckets with data to MQL5\\Files CSV                 |
//+------------------------------------------------------------------+
void ExportCsv()
  {
   int fh = FileOpen(CSV_NAME, FILE_WRITE | FILE_CSV, ',');
   if(fh == INVALID_HANDLE)
     {
      g_exportT = TimeCurrent();
      ObjectSetString(0, QNEName(UID, "b_csv"), OBJPROP_TEXT, "ERROR");
      QNERedraw();
      return;
     }
   FileWrite(fh, "hour,avg,max,samples");
   for(int i = 0; i < 24; i++)
     {
      if(g_cnt[i] <= 0)
         continue;
      FileWrite(fh, IntegerToString(i),
                DoubleToString(g_sum[i] / g_cnt[i], 2),
                DoubleToString(g_max[i], 2),
                IntegerToString(g_cnt[i]));
     }
   FileClose(fh);
   g_exportT = TimeCurrent();
   ObjectSetString(0, QNEName(UID, "b_csv"), OBJPROP_TEXT, "SAVED");
   QNERedraw();
  }
//+------------------------------------------------------------------+
void OnChartEvent(const int id, const long &lparam,
                  const double &dparam, const string &sparam)
  {
   if(QNEClicked(UID, "b_csv", id, sparam))
      ExportCsv();
  }
//+------------------------------------------------------------------+
int OnCalculate(const int rates_total, const int prev_calculated,
                const datetime &time[], const double &open[],
                const double &high[], const double &low[],
                const double &close[], const long &tick_volume[],
                const long &volume[], const int &spread[])
  {
   Sample();
   Update();
   return(rates_total);
  }
//+------------------------------------------------------------------+
