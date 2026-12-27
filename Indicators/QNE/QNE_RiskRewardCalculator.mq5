//+------------------------------------------------------------------+
//|                                 QNE_RiskRewardCalculator.mq5    |
//|            QNE Free Tools Factory - Day 05                       |
//|  Draggable Entry / SL / TP lines with live risk, reward and     |
//|  R:R readout. Read-only: never sends or modifies orders.        |
//+------------------------------------------------------------------+
#property copyright   "QNE Free Tools Factory"
#property link        "https://github.com/jomickone-glitch/Free-MQL5"
#property version     "1.00"
#property description "Risk / reward from three draggable chart lines."
#property description "Read-only tool: never sends orders."
#property indicator_chart_window

#include <QNE/QNEPanel.mqh>

input double InpLots  = 1.0;  // Lot size used for money projection
input double InpRisk  = 1.0;  // Risk % of equity (for sizing hint)
input int    InpX     = 10;   // Panel X offset
input int    InpY     = 30;   // Panel Y offset

const string UID       = "QNE_RRC_";
const string LN_ENTRY  = "QNE_RR_LINE_ENTRY";
const string LN_SL     = "QNE_RR_LINE_SL";
const string LN_TP     = "QNE_RR_LINE_TP";

//+------------------------------------------------------------------+
int OnInit()
  {
   CreateLines();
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
   ObjectDelete(0, LN_ENTRY);
   ObjectDelete(0, LN_SL);
   ObjectDelete(0, LN_TP);
   ChartRedraw();
  }
//+------------------------------------------------------------------+
void CreateLines()
  {
   double bid = SymbolInfoDouble(_Symbol, SYMBOL_BID);
   if(bid <= 0.0)
      bid = iClose(_Symbol, _Period, 0);
   double pip = QNEPipSize();
   if(pip <= 0.0)
      pip = SymbolInfoDouble(_Symbol, SYMBOL_POINT);

   MakeLine(LN_ENTRY, bid,                 QNE_ACCENT);
   MakeLine(LN_SL,    bid - 30.0 * pip,    QNE_RED);
   MakeLine(LN_TP,    bid + 60.0 * pip,    QNE_GREEN);
  }
//+------------------------------------------------------------------+
void MakeLine(const string name, const double price, const color clr)
  {
   if(ObjectFind(0, name) < 0)
      ObjectCreate(0, name, OBJ_HLINE, 0, 0, price);
   ObjectSetDouble(0, name, OBJPROP_PRICE, price);
   ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
   ObjectSetInteger(0, name, OBJPROP_WIDTH, 1);
   ObjectSetInteger(0, name, OBJPROP_STYLE, STYLE_SOLID);
   ObjectSetInteger(0, name, OBJPROP_SELECTABLE, true);
   ObjectSetInteger(0, name, OBJPROP_SELECTED, false);
   ObjectSetInteger(0, name, OBJPROP_BACK, false);
   ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
  }
//+------------------------------------------------------------------+
void BuildPanel()
  {
   int x = InpX, y = InpY, w = 260;
   QNEHeader(UID, x, y, w, "RISK : REWARD", "DAY 05 / FREE");
   QNERect(UID, "_body", x, y + 30, w, 210, QNE_PANEL, QNE_BORDER);

   int lx = x + 12, vx = x + 150, r = y + 42;
   QNELabel(UID, "t_hint", lx, r, "Drag the Entry / SL / TP lines", QNE_MUTED);
   QNELabel(UID, "t_e",    lx, r + 22, "Entry", QNE_MUTED);
   QNELabel(UID, "v_e",    vx, r + 22, "n/a");
   QNELabel(UID, "t_r",    lx, r + 42, "Risk",   QNE_MUTED);
   QNELabel(UID, "v_r",    vx, r + 42, "n/a", QNE_RED);
   QNELabel(UID, "t_w",    lx, r + 62, "Reward", QNE_MUTED);
   QNELabel(UID, "v_w",    vx, r + 62, "n/a", QNE_GREEN);
   QNELabel(UID, "t_rr",   lx, r + 86, "R : R",   QNE_ACCENT, 11);
   QNELabel(UID, "v_rr",   vx, r + 84, "n/a",     QNE_ACCENT, 12);
   QNELabel(UID, "t_mr",   lx, r + 112,"Money risk (" + DoubleToString(InpLots, 2) + " lots)", QNE_MUTED);
   QNELabel(UID, "v_mr",   vx, r + 112,"n/a");
   QNELabel(UID, "t_mw",   lx, r + 132,"Money reward", QNE_MUTED);
   QNELabel(UID, "v_mw",   vx, r + 132,"n/a");
   QNELabel(UID, "t_sz",   lx, r + 156,"Lots for " + DoubleToString(InpRisk, 1) + "% risk", QNE_MUTED);
   QNELabel(UID, "v_sz",   vx, r + 156,"n/a");
   QNERedraw();
  }
//+------------------------------------------------------------------+
void Update()
  {
   double entry = ObjectGetDouble(0, LN_ENTRY, OBJPROP_PRICE);
   double sl    = ObjectGetDouble(0, LN_SL,    OBJPROP_PRICE);
   double tp    = ObjectGetDouble(0, LN_TP,    OBJPROP_PRICE);
   double pip   = QNEPipSize();

   if(entry <= 0.0 || sl <= 0.0 || tp <= 0.0 || pip <= 0.0)
      return;

   double riskDist = MathAbs(entry - sl);
   double rewDist  = MathAbs(tp - entry);
   double riskPips = riskDist / pip;
   double rewPips  = rewDist / pip;
   double rr       = (riskPips > 0.0) ? rewPips / riskPips : 0.0;

   double point    = SymbolInfoDouble(_Symbol, SYMBOL_POINT);
   double tsize    = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_SIZE);
   double tval     = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_VALUE);
   string cur      = AccountInfoString(ACCOUNT_CURRENCY);

   double moneyRisk = 0.0, moneyRew = 0.0, lotsSuggested = 0.0;
   if(point > 0.0 && tsize > 0.0 && tval > 0.0)
     {
      double valuePerPointLot = tval * point / tsize;
      moneyRisk      = riskPips * pip / point * valuePerPointLot * InpLots;
      moneyRew       = rewPips  * pip / point * valuePerPointLot * InpLots;
      double lossPL  = riskPips * pip / point * valuePerPointLot;
      if(lossPL > 0.0)
         lotsSuggested = QNEClampVolume(AccountInfoDouble(ACCOUNT_EQUITY) * InpRisk / 100.0 / lossPL);
     }

   QNESetText(UID, "v_e",  DoubleToString(entry, (int)SymbolInfoInteger(_Symbol, SYMBOL_DIGITS)));
   QNESetText(UID, "v_r",  DoubleToString(riskPips, 1) + " pips", QNE_RED);
   QNESetText(UID, "v_w",  DoubleToString(rewPips, 1) + " pips",  QNE_GREEN);
   QNESetText(UID, "v_rr", "1 : " + DoubleToString(rr, 2), QNE_ACCENT);
   QNESetText(UID, "v_mr", DoubleToString(moneyRisk, 2) + " " + cur);
   QNESetText(UID, "v_mw", DoubleToString(moneyRew, 2) + " " + cur);
   QNESetText(UID, "v_sz", DoubleToString(lotsSuggested, 2) + " lots");
   QNERedraw();
  }
//+------------------------------------------------------------------+
void OnChartEvent(const int id, const long &lparam,
                  const double &dparam, const string &sparam)
  {
   if(id == CHARTEVENT_OBJECT_DRAG &&
      (sparam == LN_ENTRY || sparam == LN_SL || sparam == LN_TP))
      Update();
  }
//+------------------------------------------------------------------+
void OnTimer()
  {
   Update();
  }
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
