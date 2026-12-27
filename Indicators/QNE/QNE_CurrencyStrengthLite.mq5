//+------------------------------------------------------------------+
//|                  QNE_CurrencyStrengthLite.mq5                    |
//|              QNE Free Tools Factory - Free tool #44              |
//|       D1 % change per currency from a lite USD-pair list.        |
//+------------------------------------------------------------------+
#property copyright   "QNE Free Tools Factory"
#property link        "https://github.com/jomickone-glitch/Free-MQL5"
#property version     "1.00"
#property description "Currency strength lite: D1 % change over N bars per currency."
#property description "Read-only tool: never sends orders."
#property indicator_chart_window

#include <QNE/QNEPanel.mqh>

input string InpPairs = "EURUSD,GBPUSD,USDJPY,USDCHF,AUDUSD,USDCAD,NZDUSD"; // Pairs (comma separated)
input int    InpBars  = 5;   // D1 lookback bars
input int    InpX     = 10;  // Panel X offset
input int    InpY     = 30;  // Panel Y offset

const string UID = "QNE_CSL_";

#define MAX_PAIRS 28
#define MAX_ROWS  14

string g_pairs[MAX_PAIRS];     // cleaned pair list
int    g_pairCnt  = 0;
string g_cur[MAX_ROWS];        // currency names
double g_curVal[MAX_ROWS];     // summed % change
int    g_curCnt[MAX_ROWS];     // number of contributing pairs
int    g_curTotal = 0;
datetime g_lastBar = 0;

//+------------------------------------------------------------------+
int OnInit()
  {
   if(InpBars < 1)
      return(INIT_PARAMETERS_INCORRECT);
   ParsePairs();
   EventSetTimer(5);
   BuildPanel();
   Refresh();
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
   Refresh();
  }
//+------------------------------------------------------------------+
//| Split and clean the comma separated pair list                    |
//+------------------------------------------------------------------+
void ParsePairs()
  {
   g_pairCnt = 0;
   string parts[];
   int n = StringSplit(InpPairs, ',', parts);
   for(int i = 0; i < n && g_pairCnt < MAX_PAIRS; i++)
     {
      string p = parts[i];
      StringTrimLeft(p);
      StringTrimRight(p);
      StringToUpper(p);
      if(StringLen(p) == 6)
        {
         g_pairs[g_pairCnt] = p;
         g_pairCnt++;
        }
     }
  }
//+------------------------------------------------------------------+
void BuildPanel()
  {
   int x = InpX, y = InpY, w = 250;
   QNEHeader(UID, x, y, w, "STRENGTH", "STRENGTH");
   int bodyH = MAX_ROWS * 18 + 34;
   QNERect(UID, "_body", x, y + 30, w, bodyH, QNE_PANEL, QNE_BORDER);

   int lx = x + 12, vx = x + 170, r = y + 40;
   for(int i = 0; i < MAX_ROWS; i++)
     {
      QNELabel(UID, "c" + IntegerToString(i), lx, r + i * 18, "", QNE_TEXT, 10);
      QNELabel(UID, "v" + IntegerToString(i), vx, r + i * 18, "", QNE_TEXT, 10);
     }
   QNELabel(UID, "t_upd", lx, r + MAX_ROWS * 18 + 2,
            "D1 change over " + IntegerToString(InpBars) + " bars", QNE_MUTED, 8);
   QNELabel(UID, "v_upd", vx, r + MAX_ROWS * 18 + 2, "", QNE_MUTED, 8);
   QNERedraw();
  }
//+------------------------------------------------------------------+
//| Register one currency contribution (averaged later)              |
//+------------------------------------------------------------------+
void AddCurrency(const string c, const double v)
  {
   if(StringLen(c) != 3)
      return;
   for(int i = 0; i < g_curTotal; i++)
     {
      if(g_cur[i] == c)
        {
         g_curVal[i] += v;
         g_curCnt[i]++;
         return;
        }
     }
   if(g_curTotal >= MAX_ROWS)
      return;
   g_cur[g_curTotal]     = c;
   g_curVal[g_curTotal]  = v;
   g_curCnt[g_curTotal]  = 1;
   g_curTotal++;
  }
//+------------------------------------------------------------------+
//| Insertion sort, strongest first (rows without data go last)      |
//+------------------------------------------------------------------+
void SortCurrencies()
  {
   for(int i = 1; i < g_curTotal; i++)
     {
      string c = g_cur[i];
      double v = g_curVal[i];
      int    n = g_curCnt[i];
      double vi = (g_curCnt[i] > 0 ? g_curVal[i] : -1000000.0);
      int    j = i - 1;
      while(j >= 0)
        {
         double vj = (g_curCnt[j] > 0 ? g_curVal[j] : -1000000.0);
         if(vj >= vi)
            break;
         g_cur[j + 1]    = g_cur[j];
         g_curVal[j + 1] = g_curVal[j];
         g_curCnt[j + 1] = g_curCnt[j];
         j--;
        }
      g_cur[j + 1]    = c;
      g_curVal[j + 1] = v;
      g_curCnt[j + 1] = n;
     }
  }
//+------------------------------------------------------------------+
//| Recompute every currency change from D1 closes                   |
//+------------------------------------------------------------------+
void Compute()
  {
   g_curTotal = 0;
   for(int i = 0; i < g_pairCnt; i++)
     {
      string p = g_pairs[i];
      if(!SymbolSelect(p, true))
         continue;
      if(Bars(p, PERIOD_D1) < InpBars + 2)
         continue;

      double c[];
      ArraySetAsSeries(c, true);
      if(CopyClose(p, PERIOD_D1, 0, InpBars + 2, c) < InpBars + 2)
         continue;
      if(c[InpBars + 1] <= 0.0)
         continue;

      double change = (c[1] - c[InpBars + 1]) / c[InpBars + 1] * 100.0;
      string base  = StringSubstr(p, 0, 3);
      string quote = StringSubstr(p, 3, 3);
      // XXXUSD +x means USD leg moved -x; USDXXX +y means USD leg moved +y
      AddCurrency(base, change);
      AddCurrency(quote, -change);
     }
   SortCurrencies();
  }
//+------------------------------------------------------------------+
//| Rebuild the sorted currency rows on the panel                    |
//+------------------------------------------------------------------+
void Refresh()
  {
   Compute();
   for(int i = 0; i < MAX_ROWS; i++)
     {
      string cn = "c" + IntegerToString(i);
      string vn = "v" + IntegerToString(i);
      if(i < g_curTotal && g_curCnt[i] > 0)
        {
         bool   isUSD = (g_cur[i] == "USD");
         color  fg    = (isUSD ? QNE_ACCENT : (g_curVal[i] >= 0.0 ? QNE_GREEN : QNE_RED));
         string tag   = (isUSD ? " (legs avg)" : "");
         QNESetText(UID, cn, g_cur[i] + tag, fg);
         QNESetText(UID, vn, StringFormat("%+.2f%%", g_curVal[i]), fg);
        }
      else if(i < g_curTotal)
        {
         QNESetText(UID, cn, g_cur[i], QNE_MUTED);
         QNESetText(UID, vn, "n/a", QNE_MUTED);
        }
      else
        {
         QNESetText(UID, cn, "", QNE_MUTED);
         QNESetText(UID, vn, "", QNE_MUTED);
        }
     }
   QNESetText(UID, "v_upd", TimeToString(TimeCurrent(), TIME_DATE | TIME_MINUTES), QNE_MUTED);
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
int OnCalculate(const int rates_total, const int prev_calculated,
                const datetime &time[], const double &open[],
                const double &high[], const double &low[],
                const double &close[], const long &tick_volume[],
                const long &volume[], const int &spread[])
  {
   if(IsNewBar())
      Refresh();
   return(rates_total);
  }
//+------------------------------------------------------------------+
