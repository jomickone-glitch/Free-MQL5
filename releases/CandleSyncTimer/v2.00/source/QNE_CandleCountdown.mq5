//+------------------------------------------------------------------+
//| QNE_CandleCountdown.mq5  (Candle Sync Timer)                      |
//| Candle countdown with a floating QNE widget: 3D, telemetry,       |
//| analysis, replay, events and settings. The 3D landscape shows     |
//| when each timeframe closes. It is a time utility, not a signal.   |
//| No DLL, no web requests, no files.                                |
//+------------------------------------------------------------------+
#property strict
#property copyright "QNE"
#property version   "2.00"
#property description "Candle countdown with a floating widget: 3D close landscape for"
#property description "the nine timeframes, telemetry, analysis, replay, events and settings."
#property description "Time utility: not a buy or sell signal; no result is promised."
#property indicator_chart_window
#property indicator_buffers 0
#property indicator_plots   0
#include "QNE_Timer_Dash.mqh"

input bool   InpShowWidget = true;   // Show the floating widget
input string InpInstance   = "1";    // Instance name (separate widget settings per instance)
input bool   InpSpanish    = false;  // Widget language: Spanish
input int    InpPanelX     = 12;     // First position X
input int    InpPanelY     = 28;     // First position Y

CQneTimerDash g_dash;
bool g_widget = false;
bool g_lock = false;
long g_prevScroll = 1;

int OnInit()
  {
   g_gd_es = InpSpanish;
   IndicatorSetString(INDICATOR_SHORTNAME, "Candle Sync Timer");
   if(InpShowWidget)
     {
      ChartSetInteger(0, CHART_EVENT_MOUSE_MOVE, true);
      g_widget = g_dash.Create("QNETMR_" + _Symbol + "_" + InpInstance, _Symbol + "_" + InpInstance, InpPanelX, InpPanelY);
      EventSetMillisecondTimer(100);
     }
   return(INIT_SUCCEEDED);
  }
void OnDeinit(const int reason)
  {
   EventKillTimer();
   if(g_lock) { ChartSetInteger(0, CHART_MOUSE_SCROLL, g_prevScroll != 0); g_lock = false; }
   g_dash.Destroy();
  }
void OnTimer() { if(g_widget) g_dash.Tick(); }
void OnChartEvent(const int id, const long &lparam, const double &dparam, const string &sparam)
  {
   if(!g_widget) return;
   if(id == CHARTEVENT_MOUSE_MOVE)
     {
      int x = (int)lparam, y = (int)dparam;
      g_dash.OnMouse(x, y, (uint)StringToInteger(sparam));
      bool inn = g_dash.Inside(x, y);
      if(inn && !g_lock) { g_prevScroll = ChartGetInteger(0, CHART_MOUSE_SCROLL); ChartSetInteger(0, CHART_MOUSE_SCROLL, false); g_lock = true; }
      else if(!inn && g_lock) { ChartSetInteger(0, CHART_MOUSE_SCROLL, g_prevScroll != 0); g_lock = false; }
     }
   else if(id == CHARTEVENT_MOUSE_WHEEL)
     {
      int x = (int)(short)(lparam & 0xFFFF), y = (int)(short)((lparam >> 16) & 0xFFFF);
      g_dash.OnWheel(x, y, dparam);
     }
  }
int OnCalculate(const int rates_total, const int prev_calculated,
                const datetime &time[], const double &open[], const double &high[],
                const double &low[], const double &close[], const long &tick_volume[],
                const long &volume[], const int &spread[])
  {
   if(g_widget && rates_total > 1)
      g_dash.Update(_Symbol, StringSubstr(EnumToString(_Period), 7), _Period, rates_total, time);
   return(rates_total);
  }
