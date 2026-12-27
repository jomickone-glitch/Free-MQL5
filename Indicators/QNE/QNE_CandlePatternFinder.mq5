//+------------------------------------------------------------------+
//|                  QNE_CandlePatternFinder.mq5                     |
//|              QNE Free Tools Factory - Free tool #38              |
//|   Scans closed bars for engulfing, pin bar and doji patterns.    |
//+------------------------------------------------------------------+
#property copyright   "QNE Free Tools Factory"
#property link        "https://github.com/jomickone-glitch/Free-MQL5"
#property version     "1.00"
#property description "Candle pattern finder: engulfing, pin bar and doji markers."
#property description "Read-only tool: never sends orders."
#property indicator_chart_window

#include <QNE/QNEPanel.mqh>

input int    InpBarsToScan   = 50;   // Bars to scan on first load
input double InpPinWickRatio = 2.0;  // Pin bar: wick/body ratio
input double InpDojiBodyPct  = 10.0; // Doji: body % of range
input double InpMinRangePips = 5.0;  // Doji: min bar range (pips)
input int    InpX            = 10;   // Panel X offset
input int    InpY            = 30;   // Panel Y offset

const string UID = "QNE_CPF_";

//--- state
int      g_bu = 0, g_be = 0, g_pin = 0, g_doji = 0;
datetime g_lastScanned = 0;

//+------------------------------------------------------------------+
//| Panel layout                                                      |
//+------------------------------------------------------------------+
void BuildPanel()
  {
   int x = InpX, y = InpY, w = 230;
   QNEHeader(UID, x, y, w, "PATTERNS", "PATTERNS");
   QNERect(UID, "_body", x, y + 30, w, 134, QNE_PANEL, QNE_BORDER);

   int lx = x + 12, vx = x + 120, r = y + 42;
   QNELabel(UID, "t_bu",  lx, r,        "Bullish engulf", QNE_MUTED);
   QNELabel(UID, "v_bu",  vx, r,        "0",              QNE_GREEN);
   QNELabel(UID, "t_be",  lx, r + 22,   "Bearish engulf", QNE_MUTED);
   QNELabel(UID, "v_be",  vx, r + 22,   "0",              QNE_RED);
   QNELabel(UID, "t_pin", lx, r + 44,   "Pin bars",       QNE_MUTED);
   QNELabel(UID, "v_pin", vx, r + 44,   "0",              QNE_YELLOW);
   QNELabel(UID, "t_dj",  lx, r + 66,   "Doji",           QNE_MUTED);
   QNELabel(UID, "v_dj",  vx, r + 66,   "0",              QNE_MUTED);
   QNELabel(UID, "t_lst", lx, r + 92,   "Last closed bar",QNE_MUTED);
   QNELabel(UID, "v_lst", vx, r + 92,   "-",              QNE_TEXT);
   QNERedraw();
  }
//+------------------------------------------------------------------+
//| Refresh panel counters                                            |
//+------------------------------------------------------------------+
void RefreshPanel(const string lastPat, const color lastCol)
  {
   QNESetText(UID, "v_bu",  IntegerToString(g_bu),    QNE_GREEN);
   QNESetText(UID, "v_be",  IntegerToString(g_be),    QNE_RED);
   QNESetText(UID, "v_pin", IntegerToString(g_pin),   QNE_YELLOW);
   QNESetText(UID, "v_dj",  IntegerToString(g_doji),  QNE_MUTED);
   QNESetText(UID, "v_lst", lastPat, lastCol);
   QNERedraw();
  }
//+------------------------------------------------------------------+
//| Mark one bar with a small text tag                                |
//+------------------------------------------------------------------+
void Mark(const datetime t, const double price, const string txt,
          const color col, const bool above)
  {
   string nm = QNEName(UID, "mk_" + IntegerToString((long)t) + "_" + txt);
   if(ObjectFind(0, nm) < 0)
      ObjectCreate(0, nm, OBJ_TEXT, 0, t, price);
   ObjectMove(0, nm, 0, t, price);
   ObjectSetString(0, nm, OBJPROP_TEXT, txt);
   ObjectSetString(0, nm, OBJPROP_FONT, QNE_FONT);
   ObjectSetInteger(0, nm, OBJPROP_FONTSIZE, 8);
   ObjectSetInteger(0, nm, OBJPROP_COLOR, col);
   ObjectSetInteger(0, nm, OBJPROP_ANCHOR, above ? ANCHOR_LOWER : ANCHOR_UPPER);
   ObjectSetInteger(0, nm, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, nm, OBJPROP_HIDDEN, true);
   ObjectSetInteger(0, nm, OBJPROP_BACK, false);
  }
//+------------------------------------------------------------------+
//| Classify one closed bar vs the previous one                       |
//| r = current closed bar, p = bar before it                         |
//| Returns true if any pattern was found                             |
//+------------------------------------------------------------------+
bool Classify(const MqlRates &r, const MqlRates &p, const double pip,
              string &tags[], color &cols[], int &count)
  {
   count = 0;
   double body   = MathAbs(r.close - r.open);
   double range  = r.high - r.low;
   double upWick = r.high - MathMax(r.open, r.close);
   double dnWick = MathMin(r.open, r.close) - r.low;

   bool bull = (r.close > r.open);
   bool bear = (r.close < r.open);

   //--- engulfing (body engulfs previous body)
   if(bull && p.close < p.open && r.close > p.open && r.open < p.close && body > 0.0)
     {
      if(count < 3) { tags[count] = "BU"; cols[count] = QNE_GREEN; count++; }
      g_bu++;
      Mark(r.time, r.low - pip, "BU", QNE_GREEN, false);
     }
   if(bear && p.close > p.open && r.close < p.close && r.open > p.open && body > 0.0)
     {
      if(count < 3) { tags[count] = "BE"; cols[count] = QNE_RED; count++; }
      g_be++;
      Mark(r.time, r.high + pip, "BE", QNE_RED, true);
     }

   //--- pin bar: dominant wick vs body
   if(body > 0.0 && range > 0.0)
     {
      if(dnWick >= InpPinWickRatio * body && dnWick > upWick)
        {
         if(count < 3) { tags[count] = "PIN"; cols[count] = QNE_YELLOW; count++; }
         g_pin++;
         Mark(r.time, r.low - pip, "PIN", QNE_YELLOW, false);
        }
      else if(upWick >= InpPinWickRatio * body && upWick > dnWick)
        {
         if(count < 3) { tags[count] = "PIN"; cols[count] = QNE_YELLOW; count++; }
         g_pin++;
         Mark(r.time, r.high + pip, "PIN", QNE_YELLOW, true);
        }
     }

   //--- doji: tiny body inside a meaningful range
   if(pip > 0.0 && range > 0.0 && range >= InpMinRangePips * pip &&
      body <= range * InpDojiBodyPct / 100.0)
     {
      if(count < 3) { tags[count] = "DOJI"; cols[count] = QNE_MUTED; count++; }
      g_doji++;
      Mark(r.time, r.high + pip * 3.0, "DOJI", QNE_MUTED, true);
     }

   return(count > 0);
  }
//+------------------------------------------------------------------+
//| Scan closed bars via CopyRates (series indexing, shift 0 = now)   |
//+------------------------------------------------------------------+
void Scan(const int howMany)
  {
   MqlRates rates[];
   int copied = CopyRates(_Symbol, PERIOD_CURRENT, 0, howMany + 2, rates);
   if(copied < 3)
      return;
   ArraySetAsSeries(rates, true);

   double pip = QNEPipSize();
   string tags[3];
   color  cols[3];
   int    cnt = 0;

   //--- bars 1..howMany are closed bars, newest first
   for(int i = MathMin(howMany, copied - 2); i >= 1; i--)
      Classify(rates[i], rates[i + 1], pip, tags, cols, cnt);

   g_lastScanned = rates[1].time;
  }
//+------------------------------------------------------------------+
int OnInit()
  {
   EventSetTimer(1);
   BuildPanel();
   RefreshPanel("-", QNE_TEXT);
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
   if(g_lastScanned == 0)
      Scan(InpBarsToScan); // first available moment: full scan
  }
//+------------------------------------------------------------------+
int OnCalculate(const int rates_total, const int prev_calculated,
                const datetime &time[], const double &open[],
                const double &high[], const double &low[],
                const double &close[], const long &tick_volume[],
                const long &volume[], const int &spread[])
  {
   if(rates_total < 5)
      return(rates_total);

   if(g_lastScanned == 0)
     {
      //--- first run: scan the last N closed bars
      Scan(InpBarsToScan);
     }
   else
     {
      //--- incremental: only scan the newest closed bar once
      MqlRates rates[];
      if(CopyRates(_Symbol, PERIOD_CURRENT, 0, 3, rates) >= 3)
        {
         ArraySetAsSeries(rates, true);
         if(rates[1].time > g_lastScanned)
           {
            double pip = QNEPipSize();
            string tags[3];
            color  cols[3];
            int    cnt = 0;
            Classify(rates[1], rates[2], pip, tags, cols, cnt);
            g_lastScanned = rates[1].time;
           }
        }
     }

   //--- classify the last closed bar for the panel display
   string lastPat = "-";
   color  lastCol = QNE_TEXT;
   MqlRates r[];
   if(CopyRates(_Symbol, PERIOD_CURRENT, 0, 2, r) >= 2)
     {
      ArraySetAsSeries(r, true);
      int bu = g_bu, be = g_be, pn = g_pin, dj = g_doji;
      string tags[3];
      color  cols[3];
      int    cnt = 0;
      if(Classify(r[1], r[2], QNEPipSize(), tags, cols, cnt) && cnt > 0)
        {
         lastPat = tags[0];
         lastCol = cols[0];
        }
      //--- revert counting side effects (panel classification only)
      g_bu = bu; g_be = be; g_pin = pn; g_doji = dj;
     }

   RefreshPanel(lastPat, lastCol);
   return(rates_total);
  }
//+------------------------------------------------------------------+
