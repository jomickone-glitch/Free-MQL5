//+------------------------------------------------------------------+
//|                                       QNE/QNECandleTimer.mqh     |
//|   Candle Sync Timer - pure time logic (no drawing, no globals)   |
//|   Every function takes the clock as a parameter so it can be     |
//|   tested with synthetic times.                                   |
//+------------------------------------------------------------------+
#property copyright "Quantum Forex Engine"
#property link      "https://www.mql5.com/en/users/jomickonemusic"

//--- timer states (what the panel can honestly say)
enum ENUM_CST_STATE
  {
   CST_OK = 0,            // live countdown on a reliable server clock
   CST_NO_DATA,           // no bar yet for this symbol/timeframe
   CST_DISCONNECTED,      // terminal not connected: server clock not reliable
   CST_MARKET_CLOSED,     // trading sessions say the market is closed
   CST_WAIT_BAR,          // expected close already passed, next bar not formed yet
   CST_CLOCK_SKEW         // server clock earlier than the open of the current bar
  };

struct CST_Calc
  {
   bool     valid;        // false: nothing can be said about the close time
   datetime open_time;    // open of the current bar (server time)
   datetime close_time;   // expected close = open of the next bar
   long     duration;     // effective duration of THIS bar in seconds
   long     elapsed;      // seconds since open, clamped to [0, duration]
   long     remaining;    // max(0, close - now)
   double   progress;     // 0..100
   bool     past_close;   // now >= close_time
   bool     skew;         // now < open_time
  };

//+------------------------------------------------------------------+
//| First second of the month that follows the one containing t      |
//+------------------------------------------------------------------+
datetime CST_NextMonthStart(const datetime t)
  {
   MqlDateTime d;
   TimeToStruct(t, d);
   d.mon++;
   if(d.mon > 12)
     {
      d.mon = 1;
      d.year++;
     }
   d.day = 1; d.hour = 0; d.min = 0; d.sec = 0;
   return StructToTime(d);
  }

//+------------------------------------------------------------------+
//| Expected close of a bar that opened at 'open' (0 if unknown)     |
//| MN1 months have variable length, PeriodSeconds(MN1) is only 30 d |
//+------------------------------------------------------------------+
datetime CST_BarClose(const datetime open, const ENUM_TIMEFRAMES tf)
  {
   if(open <= 0)
      return 0;
   if(tf == PERIOD_MN1)
      return CST_NextMonthStart(open);
   int ps = PeriodSeconds(tf);
   if(ps <= 0)
      return 0;
   return open + ps;
  }

//+------------------------------------------------------------------+
//| Remaining time and progress for a given clock                    |
//+------------------------------------------------------------------+
void CST_Compute(const datetime now, const datetime open, const ENUM_TIMEFRAMES tf, CST_Calc &c)
  {
   c.valid = false; c.open_time = open; c.close_time = 0; c.duration = 0;
   c.elapsed = 0; c.remaining = 0; c.progress = 0.0; c.past_close = false; c.skew = false;
   if(now <= 0 || open <= 0)
      return;
   datetime close = CST_BarClose(open, tf);
   if(close <= open)
      return;
   c.valid      = true;
   c.close_time = close;
   c.duration   = (long)(close - open);
   c.skew       = (now < open);
   c.past_close = (now >= close);
   long el = (long)(now - open);
   if(el < 0) el = 0;
   if(el > c.duration) el = c.duration;
   c.elapsed   = el;
   c.remaining = (long)MathMax((double)0, (double)(close - now));
   if(c.remaining > c.duration)
      c.remaining = c.duration;               // clock skew can never show more than one bar
   c.progress  = 100.0 * (double)el / (double)c.duration;
   if(c.progress < 0.0)   c.progress = 0.0;
   if(c.progress > 100.0) c.progress = 100.0;
  }

//+------------------------------------------------------------------+
//| -1 unknown (no session data), 0 closed, 1 open                   |
//+------------------------------------------------------------------+
int CST_SessionOpen(const string sym, const datetime now)
  {
   if(SymbolInfoInteger(sym, SYMBOL_TRADE_MODE) == SYMBOL_TRADE_MODE_DISABLED)
      return 0;
   MqlDateTime d;
   TimeToStruct(now, d);
   long tod = d.hour * 3600 + d.min * 60 + d.sec;
   bool any = false;
   for(int i = 0; i < 16; i++)
     {
      datetime from, to;
      if(!SymbolInfoSessionTrade(sym, (ENUM_DAY_OF_WEEK)d.day_of_week, i, from, to))
         break;
      any = true;
      if(tod >= (long)from && tod < (long)to)
         return 1;
     }
   // a day without any session on a symbol that has sessions on other days is a closed day
   for(int day = 0; day < 7 && !any; day++)
     {
      datetime f2, t2;
      if(SymbolInfoSessionTrade(sym, (ENUM_DAY_OF_WEEK)day, 0, f2, t2))
         return 0;
     }
   return any ? 0 : -1;
  }

//+------------------------------------------------------------------+
//| Honest state of the timer (decision table)                       |
//+------------------------------------------------------------------+
ENUM_CST_STATE CST_State(const bool connected, const CST_Calc &c, const int session_open)
  {
   if(!c.valid)
      return CST_NO_DATA;
   if(!connected)
      return CST_DISCONNECTED;
   if(c.skew)
      return CST_CLOCK_SKEW;
   if(c.past_close)
      return (session_open == 0) ? CST_MARKET_CLOSED : CST_WAIT_BAR;
   if(session_open == 0)
      return CST_MARKET_CLOSED;
   return CST_OK;
  }

//+------------------------------------------------------------------+
//| "MM:SS" or "H:MM:SS"; at 100 h or more "12d 04h"                 |
//+------------------------------------------------------------------+
string CST_FormatLeft(const long seconds)
  {
   if(seconds < 0)
      return "--:--";
   long h = seconds / 3600, m = (seconds % 3600) / 60, s = seconds % 60;
   if(h >= 100)
      return StringFormat("%dd %02dh", (int)(h / 24), (int)(h % 24));
   if(h > 0)
      return StringFormat("%d:%02d:%02d", (int)h, (int)m, (int)s);
   return StringFormat("%02d:%02d", (int)m, (int)s);
  }
//+------------------------------------------------------------------+
