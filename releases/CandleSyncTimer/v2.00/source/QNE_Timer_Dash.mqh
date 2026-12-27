//+------------------------------------------------------------------+
//| QNE_Timer_Dash.mqh                                                |
//| Candle Sync Timer floating widget: drag, resize, minimize,        |
//| maximize, close/reopen; six tabs (3D, Telemetry, Analysis,        |
//| Replay, Events, Settings); software 3D with camera controls.      |
//| Standard library only. Time utility, not a signal.                |
//+------------------------------------------------------------------+
#property strict
#ifndef QNE_TIMER_DASH_MQH
#define QNE_TIMER_DASH_MQH
#include "QNE_Surface3D.mqh"
#include "QNE_Timer_Core.mqh"

#define GD_HEAD   40
#define GD_TABS   28
#define GD_M      120
#define GD_MINW   640
#define GD_MINH   400
#define GD_MAXB   200
#define GD_BG     0xFF03090F
#define GD_PANEL  0xFF0A141C
#define GD_LINE   0xFF1E3A46
#define GD_INK    0xFFE5F4F7
#define GD_MUTED  0xFF88A5B2
#define GD_CYAN   0xFF00BFFF
#define GD_GREEN  0xFF00FF88
#define GD_RED    0xFFFF2D55
#define GD_AMBER  0xFFFFB300
#define GD_ORANGE 0xFFFF9500
#define NTF 9

bool g_gd_es = false;
string Tg(const string es, const string en) { return g_gd_es ? es : en; }

struct QneEvent { datetime t; string txt; int sign; };
struct QneBtn   { int x, y, w, h, id; };
struct QneTf    { ENUM_TIMEFRAMES tf; string nm; datetime open, close; long rem; double prog; bool ok; };

class CQneTimerDash
  {
private:
   CCanvas       m_cv, m_re;
   CQneSurface3D m_sf;
   string        m_name, m_key, m_sym, m_tfs;
   ENUM_TIMEFRAMES m_ptf;
   int           m_x, m_y, m_w, m_h, m_nx, m_ny, m_nw, m_nh;
   int           m_state, m_tab, m_chartW, m_chartH;
   bool          m_ready, m_closed, m_down, m_have, m_alerts, m_dirty, m_orbit;
   int           m_drag, m_edge, m_gx, m_gy, m_lx, m_ly, m_lastLx;
   int           m_fps, m_orbitSpd, m_quality, m_alertSec;
   ulong         m_lastRender, m_lastAdv, m_lastMs, m_lastModel;
   // data
   QneTf         m_t[NTF];
   int           m_cur;                       // row of the chart timeframe in m_t (-1 = not one of the nine)
   CST_Calc      m_cc;                        // calculation for the chart timeframe
   ENUM_CST_STATE m_st;
   bool          m_conn;
   int           m_sess;
   datetime      m_now, m_open, m_lastTick;
   long          m_age;
   datetime      m_bt[GD_M + 1];              // open times of the last bars of the chart timeframe
   int           m_nbt;
   double        m_ageH[GD_M], m_progH[GD_M];
   int           m_nh2;
   datetime      m_alertBar, m_syncAt;
   datetime      m_syncT[8]; int m_syncN[8]; string m_syncS[8]; int m_nsync;
   // replay
   bool          m_replay, m_play; int m_rbar; double m_rfrac; int m_speed;
   // events
   QneEvent      m_ev[64]; int m_nev;
   QneEvent      m_lv[32]; int m_nlv;
   QneBtn        m_btn[GD_MAXB];
   int           m_nb;
   int           m_cx, m_cy, m_cw, m_ch;
   double        m_cu, m_cvv, m_tu, m_tv;
   int           m_sliderX, m_sliderW;

   uint StateColor() { return(m_st == CST_OK ? GD_GREEN : (m_st == CST_DISCONNECTED ? GD_RED : (m_st == CST_MARKET_CLOSED ? GD_MUTED : GD_AMBER))); }
   string StateText()
     {
      switch(m_st)
        {
         case CST_OK:            return(m_age > 120 ? Tg("ACTIVO - SIN TICKS RECIENTES", "LIVE - NO RECENT TICKS") : Tg("ACTIVO", "LIVE"));
         case CST_NO_DATA:       return(Tg("DATOS INSUFICIENTES", "NOT ENOUGH DATA"));
         case CST_DISCONNECTED:  return(Tg("SIN CONEXION", "DISCONNECTED"));
         case CST_MARKET_CLOSED: return(Tg("MERCADO CERRADO", "MARKET CLOSED"));
         case CST_WAIT_BAR:      return(Tg("ESPERANDO NUEVA VELA", "WAITING FOR NEXT BAR"));
         case CST_CLOCK_SKEW:    return(Tg("RELOJ DESINCRONIZADO", "CLOCK OUT OF SYNC"));
        }
      return("");
     }
   string StateName(const ENUM_CST_STATE st)
     {
      if(st == CST_OK)            return(Tg("ACTIVO", "LIVE"));
      if(st == CST_DISCONNECTED)  return(Tg("SIN CONEXION", "DISCONNECTED"));
      if(st == CST_MARKET_CLOSED) return(Tg("MERCADO CERRADO", "MARKET CLOSED"));
      if(st == CST_WAIT_BAR)      return(Tg("ESPERANDO NUEVA VELA", "WAITING FOR NEXT BAR"));
      if(st == CST_NO_DATA)       return(Tg("DATOS INSUFICIENTES", "NOT ENOUGH DATA"));
      return(Tg("RELOJ DESINCRONIZADO", "CLOCK OUT OF SYNC"));
     }
   bool Reliable() { return(m_st == CST_OK); }
   long ShownLeft() { return(Reliable() ? m_cc.remaining : (m_st == CST_WAIT_BAR ? 0 : -1)); }
   void Txt(const int x, const int y, const string s, const uint c, const int sz = 12, const bool bold = false, const uint fl = 0)
     {
      m_cv.FontSet("Arial", sz, bold ? FW_BOLD : FW_NORMAL);
      m_cv.TextOut(x, y, s + " ", c, fl);
     }
   void AddBtn(const int x, const int y, const int w, const int h, const int id)
     { if(m_nb < GD_MAXB) { m_btn[m_nb].x = x; m_btn[m_nb].y = y; m_btn[m_nb].w = w; m_btn[m_nb].h = h; m_btn[m_nb].id = id; m_nb++; } }
   void Bt(const int x, const int y, const int w, const string label, const int id, const bool on = false, const int h = 20)
     {
      m_cv.FillRectangle(x, y, x + w, y + h, on ? 0xFF10303C : GD_PANEL);
      m_cv.Rectangle(x, y, x + w, y + h, on ? GD_CYAN : GD_LINE);
      Txt(x + w / 2, y + 3, label, on ? GD_CYAN : GD_INK, 11, on, TA_CENTER);
      AddBtn(x, y, w, h, id);
     }
   int HitBtn(const int lx, const int ly)
     {
      for(int k = m_nb - 1; k >= 0; k--)
         if(lx >= m_btn[k].x && lx <= m_btn[k].x + m_btn[k].w && ly >= m_btn[k].y && ly <= m_btn[k].y + m_btn[k].h) return(m_btn[k].id);
      return(0);
     }
   void Plot(const double &v[], const int n, const int x, const int y, const int w, const int h, const double lo, const double hi, const uint c)
     {
      if(n < 2) return;
      double span = hi - lo; if(span < 1e-12) span = 1.0;
      int px = 0, py = 0;
      for(int k = 0; k < n; k++)
        {
         int X = x + (int)((double)k * (w - 1) / (n - 1));
         int Y = y + h - 1 - (int)((v[k] - lo) / span * (h - 1));
         Y = MathMax(y, MathMin(y + h - 1, Y));
         if(k > 0) m_cv.LineAA(px, py, X, Y, c);
         px = X; py = Y;
        }
     }
   void Frame(const int x, const int y, const int w, const int h, const string title)
     {
      m_cv.FillRectangle(x, y, x + w, y + h, GD_PANEL);
      m_cv.Rectangle(x, y, x + w, y + h, GD_LINE);
      Txt(x + 6, y + 3, title, GD_MUTED, 11);
     }
   //--- seven-segment digit and readout
   void Seg7(const int x, const int y, const int w, const int h, const int t, const int digit, const uint on)
     {
      static const int pat[10] = {0x3F, 0x06, 0x5B, 0x4F, 0x66, 0x6D, 0x7D, 0x07, 0x7F, 0x6F};
      int m = (digit >= 0 && digit <= 9) ? pat[digit] : 0, hm = y + h / 2;
      int xs[7], ys[7], ws[7], hs[7];
      xs[0] = x + t;     ys[0] = y;           ws[0] = w - 2 * t; hs[0] = t;
      xs[1] = x + w - t; ys[1] = y + t;       ws[1] = t;         hs[1] = h / 2 - t - t / 2;
      xs[2] = x + w - t; ys[2] = hm + t / 2;  ws[2] = t;         hs[2] = h / 2 - t - t / 2;
      xs[3] = x + t;     ys[3] = y + h - t;   ws[3] = w - 2 * t; hs[3] = t;
      xs[4] = x;         ys[4] = hm + t / 2;  ws[4] = t;         hs[4] = h / 2 - t - t / 2;
      xs[5] = x;         ys[5] = y + t;       ws[5] = t;         hs[5] = h / 2 - t - t / 2;
      xs[6] = x + t;     ys[6] = hm - t / 2;  ws[6] = w - 2 * t; hs[6] = t;
      for(int i = 0; i < 7; i++)
        {
         bool lit = ((m >> i) & 1) != 0;
         m_cv.FillRectangle(xs[i], ys[i], xs[i] + ws[i] - 1, ys[i] + hs[i] - 1, lit ? on : ((on & 0x00FFFFFF) | 0x26000000));
        }
     }
   void Readout(const int cx, const int cy, const int maxW, const int baseH, const long seconds, const uint c)
     {
      string s = CST_FormatLeft(seconds);
      if(seconds < 0)   // unknown: dashes, never an invented time
        {
         int x = cx - 40;
         for(int k = 0; k < 4; k++) { m_cv.FillRectangle(x, cy - 2, x + 14, cy + 2, c); x += 20; if(k == 1) x += 6; }
         return;
        }
      int n = StringLen(s), digits = 0, colons = 0;
      for(int i = 0; i < n; i++) { ushort ch = StringGetCharacter(s, i); if(ch >= '0' && ch <= '9') digits++; else if(ch == ':') colons++; }
      if(digits + colons != n) { Txt(cx, cy - 12, s, c, 22, true, TA_CENTER); return; }
      double total = digits * 21.0 + colons * 14.0, f = (total > maxW) ? maxW / total : 1.0;
      int dw = (int)MathMax(6, 16 * f), gap = (int)MathMax(2, 5 * f), colw = (int)MathMax(4, 9 * f), th = (int)MathMax(2, 3.2 * f), dh = (int)(baseH * MathMax(0.7, f));
      int tw = digits * (dw + gap) + colons * (colw + gap) - gap, x = cx - tw / 2, y = cy - dh / 2;
      for(int i = 0; i < n; i++)
        {
         ushort ch = StringGetCharacter(s, i);
         if(ch == ':')
           {
            int q = MathMax(2, th), mx = x + (colw - q) / 2;
            m_cv.FillRectangle(mx, y + dh / 3 - q / 2, mx + q - 1, y + dh / 3 + q / 2, c);
            m_cv.FillRectangle(mx, y + 2 * dh / 3 - q / 2, mx + q - 1, y + 2 * dh / 3 + q / 2, c);
            x += colw + gap;
           }
         else { Seg7(x, y, dw, dh, th, (int)(ch - '0'), c); x += dw + gap; }
        }
     }
   void AddEvent(const datetime t, const string txt, const int sg) { if(m_nev < 64) { m_ev[m_nev].t = t; m_ev[m_nev].txt = txt; m_ev[m_nev].sign = sg; m_nev++; } }
   void AddLive(const datetime t, const string txt, const int sg)
     {
      if(m_nlv >= 32) { for(int k = 1; k < 32; k++) m_lv[k - 1] = m_lv[k]; m_nlv = 31; }
      m_lv[m_nlv].t = t; m_lv[m_nlv].txt = txt; m_lv[m_nlv].sign = sg; m_nlv++;
     }
   //--- persistence
   string K(const string f) { return("QNETMR_" + m_key + "_" + f); }
   void Sv(const string f, const double v) { GlobalVariableSet(K(f), v); }
   double Ld(const string f, const double d) { return(GlobalVariableCheck(K(f)) ? GlobalVariableGet(K(f)) : d); }
   void Save()
     {
      Sv("x", m_nx); Sv("y", m_ny); Sv("w", m_nw); Sv("h", m_nh); Sv("state", m_state); Sv("closed", m_closed ? 1 : 0); Sv("tab", m_tab);
      Sv("az", m_sf.az); Sv("el", m_sf.el); Sv("zoom", m_sf.zoom); Sv("mode", m_sf.mode); Sv("trail", m_sf.show_trail ? 1 : 0);
      Sv("marker", m_sf.show_marker ? 1 : 0); Sv("axes", m_sf.show_axes ? 1 : 0); Sv("tlen", m_sf.trail_len); Sv("quality", m_quality);
      Sv("orbitspd", m_orbitSpd); Sv("es", g_gd_es ? 1 : 0); Sv("alerts", m_alerts ? 1 : 0); Sv("fps", m_fps); Sv("asec", m_alertSec);
     }
   void Load()
     {
      m_nx = (int)Ld("x", m_nx); m_ny = (int)Ld("y", m_ny); m_nw = (int)Ld("w", 780); m_nh = (int)Ld("h", 500);
      m_state = (int)Ld("state", 0); m_closed = (Ld("closed", 0) > 0.5); m_tab = (int)Ld("tab", 0);
      m_sf.az = Ld("az", 0.785); m_sf.el = Ld("el", 0.5); m_sf.zoom = Ld("zoom", 1.35); m_sf.mode = (int)Ld("mode", 2);
      m_sf.show_trail = (Ld("trail", 1) > 0.5); m_sf.show_marker = (Ld("marker", 1) > 0.5); m_sf.show_axes = (Ld("axes", 0) > 0.5);
      m_sf.trail_len = (int)Ld("tlen", 40); m_quality = (int)Ld("quality", 3); m_orbitSpd = (int)Ld("orbitspd", 1);
      g_gd_es = (Ld("es", g_gd_es ? 1 : 0) > 0.5); m_alerts = (Ld("alerts", 0) > 0.5); m_fps = (int)Ld("fps", 10); m_alertSec = (int)Ld("asec", 10);
      m_nw = MathMax(GD_MINW, m_nw); m_nh = MathMax(GD_MINH, m_nh); m_alertSec = MathMax(1, MathMin(300, m_alertSec));
     }
   void Defaults()
     {
      m_nx = 10; m_ny = 20; m_nw = 780; m_nh = 500; m_state = 0; m_tab = 0; Cam(); m_sf.mode = 2; m_sf.show_trail = true;
      m_sf.show_marker = true; m_sf.show_axes = false; m_sf.trail_len = 40; m_quality = 3; m_orbit = false; m_orbitSpd = 1; m_fps = 10; m_alertSec = 10; m_alerts = false;
     }
   void Cam() { m_sf.ResetCamera(); m_sf.zoom = 1.35; }
   void ChartSize()
     {
      int cw = (int)ChartGetInteger(0, CHART_WIDTH_IN_PIXELS), ch = (int)ChartGetInteger(0, CHART_HEIGHT_IN_PIXELS, 0);
      if(cw > 0 && ch > 0) { m_chartW = cw; m_chartH = ch; }
     }
   void ApplyRect()
     {
      ChartSize();
      if(m_state == 1) { m_w = 340; m_h = 34; m_x = m_nx; m_y = m_ny; }
      else if(m_state == 2) { m_x = 0; m_y = 0; m_w = MathMax(GD_MINW, m_chartW); m_h = MathMax(GD_MINH, m_chartH); }
      else { m_w = MathMax(GD_MINW, m_nw); m_h = MathMax(GD_MINH, m_nh); m_x = m_nx; m_y = m_ny; }
      m_x = MathMax(0, m_x); m_y = MathMax(0, m_y);
      if(m_ready) { m_cv.Resize(m_w, m_h); ObjectSetInteger(0, m_name, OBJPROP_XDISTANCE, m_x); ObjectSetInteger(0, m_name, OBJPROP_YDISTANCE, m_y); }
     }
   bool Open()
     {
      if(m_ready) return(true);
      ApplyRect();
      if(!m_cv.CreateBitmapLabel(0, 0, m_name, m_x, m_y, m_w, m_h, COLOR_FORMAT_ARGB_NORMALIZE)) return(false);
      ObjectSetInteger(0, m_name, OBJPROP_SELECTABLE, false);
      m_ready = true;
      return(true);
     }
   void ShowReopen()
     {
      m_re.Destroy();
      if(m_re.CreateBitmapLabel(0, 0, m_name + "_re", m_nx, m_ny, 92, 24, COLOR_FORMAT_ARGB_NORMALIZE))
        {
         ObjectSetInteger(0, m_name + "_re", OBJPROP_SELECTABLE, false);
         m_re.Erase(GD_BG); m_re.Rectangle(0, 0, 91, 23, GD_CYAN);
         m_re.FontSet("Arial", 12, FW_BOLD); m_re.TextOut(46, 4, "QNE TMR", GD_CYAN, TA_CENTER); m_re.Update();
        }
     }
   //=== time model ===================================================
   void Model(const datetime nowSim)
     {
      ENUM_TIMEFRAMES tfs[NTF] = {PERIOD_M1, PERIOD_M5, PERIOD_M15, PERIOD_M30, PERIOD_H1, PERIOD_H4, PERIOD_D1, PERIOD_W1, PERIOD_MN1};
      string nms[NTF] = {"M1", "M5", "M15", "M30", "H1", "H4", "D1", "W1", "MN1"};
      m_now = nowSim; m_cur = -1;
      for(int k = 0; k < NTF; k++)
        {
         m_t[k].tf = tfs[k]; m_t[k].nm = nms[k];
         int sh = iBarShift(m_sym, tfs[k], m_now, false);
         datetime op = (sh >= 0) ? iTime(m_sym, tfs[k], sh) : 0;
         CST_Calc c; CST_Compute(m_now, op, tfs[k], c);
         m_t[k].open = op; m_t[k].close = c.close_time; m_t[k].rem = c.remaining; m_t[k].prog = c.progress; m_t[k].ok = c.valid;
         if(tfs[k] == m_ptf) m_cur = k;
        }
      int sh2 = iBarShift(m_sym, m_ptf, m_now, false);
      m_open = (sh2 >= 0) ? iTime(m_sym, m_ptf, sh2) : 0;
      CST_Compute(m_now, m_open, m_ptf, m_cc);
      m_conn = m_replay ? true : (bool)TerminalInfoInteger(TERMINAL_CONNECTED);
      m_sess = m_replay ? 1 : CST_SessionOpen(m_sym, m_now);
#ifdef QNE_TMR_VT
      m_conn = true; m_sess = 1;
#endif
      ENUM_CST_STATE st = CST_State(m_conn, m_cc, m_sess);
      if(!m_replay && st != m_st && m_have) AddLive(m_now, Tg("Estado: ", "State: ") + StateName(st), st == CST_OK ? 1 : (st == CST_DISCONNECTED ? -1 : 0));
      m_st = st;
      m_lastTick = (datetime)TimeCurrent();
      m_age = (long)(m_now - m_lastTick); if(m_age < 0) m_age = 0;
#ifdef QNE_TMR_VT
      m_age = 1 + (long)(GetTickCount64() / 1000 % 4);
#endif
      m_have = m_cc.valid;
      // 3D marker follows the clock
      m_tu = -0.75; m_tv = (m_cur >= 0) ? ((m_cur + 0.5) / NTF * 2.0 - 1.0) : 0.0;
      if(!m_replay && m_open != 0 && m_open != m_alertBar && m_nlv >= 0 && m_syncAt != 0) { }
     }
   void Samples()
     {
      if(m_nh2 < GD_M) { m_ageH[m_nh2] = (double)m_age; m_progH[m_nh2] = m_cc.progress; m_nh2++; }
      else { for(int k = 1; k < GD_M; k++) { m_ageH[k - 1] = m_ageH[k]; m_progH[k - 1] = m_progH[k]; } m_ageH[GD_M - 1] = (double)m_age; m_progH[GD_M - 1] = m_cc.progress; }
     }
   void FindSyncs()
     {
      m_nsync = 0; m_syncAt = (datetime)TimeCurrent();
      datetime t0 = (datetime)((m_now / 60 + 1) * 60);
      for(int step = 0; step < 1440 && m_nsync < 6; step++)
        {
         datetime t = t0 + step * 60; int cnt = 0; string lst = "";
         for(int k = 0; k < NTF; k++)
           {
            if(!m_t[k].ok || t < m_t[k].close) continue;
            bool hit = false;
            if(m_t[k].tf == PERIOD_MN1) hit = (t == m_t[k].close);
            else if(m_t[k].tf == PERIOD_W1) hit = (t == m_t[k].close);
            else { int ps = PeriodSeconds(m_t[k].tf); hit = (ps > 0 && ((t - m_t[k].close) % ps) == 0); }
            if(hit) { cnt++; lst += (lst == "" ? "" : " ") + m_t[k].nm; }
           }
         if(cnt >= 3) { m_syncT[m_nsync] = t; m_syncN[m_nsync] = cnt; m_syncS[m_nsync] = lst; m_nsync++; }
        }
     }
   void BuildEvents()
     {
      m_nev = 0;
      int ps = PeriodSeconds(m_ptf);
      for(int k = 1; k < m_nbt; k++)
        {
         if(m_ptf >= PERIOD_W1) break;
         long d = (long)(m_bt[k] - m_bt[k - 1]);
         if(ps > 0 && d > (long)(ps * 1.5))
           {
            long mins = (d - ps) / 60;
            AddEvent(m_bt[k], Tg("Hueco: sin velas durante ", "Gap: no bars for ") + (mins >= 120 ? IntegerToString((int)(mins / 60)) + " h" : IntegerToString((int)mins) + " min") + Tg(" (mercado cerrado o sin datos)", " (market closed or no data)"), 0);
           }
        }
     }
   void LoadBars()
     {
      datetime tmp[]; int got = CopyTime(m_sym, m_ptf, 0, GD_M + 1, tmp);
      m_nbt = 0;
      for(int k = 0; k < got && k < GD_M + 1; k++) { m_bt[k] = tmp[k]; m_nbt++; }
      BuildEvents();
      if(m_rbar >= m_nbt) m_rbar = MathMax(0, m_nbt - 1);
     }
   datetime ReplayNow()
     {
      if(m_nbt < 1) return(m_now);
      datetime op = m_bt[MathMax(0, MathMin(m_nbt - 1, m_rbar))];
      datetime cl = CST_BarClose(op, m_ptf);
      return((datetime)((long)op + (long)((double)(cl - op) * MathMin(0.999, m_rfrac))));
     }
   datetime NowLive()
     {
#ifdef QNE_TMR_VT
      // TEST BUILD ONLY: simulated live clock for review images (never shipped)
      static ulong t0 = 0; if(t0 == 0) t0 = GetTickCount64();
      return((datetime)((long)iTime(m_sym, PERIOD_M1, 0) + 14 + (long)((GetTickCount64() - t0) / 1000)));
#else
      return((datetime)TimeTradeServer());
#endif
     }
   void Recompute() { Model(m_replay ? ReplayNow() : NowLive()); }

public:
   CQneTimerDash() : m_ready(false), m_closed(false), m_down(false), m_have(false), m_alerts(false), m_dirty(false), m_orbit(false),
                     m_drag(0), m_edge(0), m_state(0), m_tab(0), m_chartW(0), m_chartH(0), m_fps(10), m_orbitSpd(1), m_quality(3), m_alertSec(10),
                     m_lastRender(0), m_lastAdv(0), m_lastMs(0), m_lastModel(0), m_cur(-1), m_st(CST_NO_DATA), m_conn(false), m_sess(-1), m_now(0), m_open(0), m_lastTick(0), m_age(0),
                     m_nbt(0), m_nh2(0), m_alertBar(0), m_syncAt(0), m_nsync(0), m_replay(false), m_play(false), m_rbar(0), m_rfrac(0.0), m_speed(2), m_nev(0), m_nlv(0), m_nb(0),
                     m_cu(-0.75), m_cvv(0), m_tu(-0.75), m_tv(0) { m_sliderX = 0; m_sliderW = 0; m_lx = 0; m_ly = 0; m_gx = 0; m_gy = 0; m_lastLx = 0; m_ptf = PERIOD_CURRENT; }
   bool Create(const string name, const string key, const int x, const int y)
     {
      m_name = name; m_key = key;
      Defaults(); m_nx = x; m_ny = y;
      Load();
      double pos[5] = {0.0, 0.25, 0.55, 0.8, 1.0};
      uint   col[5] = {0x0B3A58, 0x0E7FA8, 0x00D4F0, 0xFF9500, 0xFFF2CC};
      m_sf.SetPalette(pos, col, 5);
      m_sf.lab_x = Tg("Tiempo", "Time"); m_sf.lab_y = "TF";
      if(m_closed) { ApplyRect(); ShowReopen(); return(true); }
      return(Open());
     }
   void Destroy() { if(m_ready) { m_cv.Destroy(); m_ready = false; } m_re.Destroy(); }
   bool Have() { return(m_have); }
   bool Alerts() { return(m_alerts); }
   bool Inside(const int x, const int y)
     {
      if(m_closed) return(x >= m_nx && x < m_nx + 92 && y >= m_ny && y < m_ny + 24);
      return(x >= m_x && x < m_x + m_w && y >= m_y && y < m_y + m_h);
     }
   void Update(const string sym, const string tfs, const ENUM_TIMEFRAMES ptf, const int total, const datetime &time[])
     {
      bool newbar = (m_ptf != ptf || m_sym != sym || m_nbt == 0 || (total > 0 && m_nbt > 0 && m_bt[m_nbt - 1] != time[total - 1]));
      m_sym = sym; m_tfs = tfs; m_ptf = ptf;
      if(newbar)
        {
         LoadBars(); m_nh2 = 0; m_alertBar = 0;
         if(m_have && !m_replay) AddLive((datetime)TimeTradeServer(), Tg("Nueva vela abierta ", "New candle opened ") + tfs, 1);
         m_lastModel = 0; m_dirty = true;
        }
     }
   //--- timer: model every 250 ms, animation, replay, throttled drawing
   bool Tick()
     {
      if(!m_ready && !m_closed) return(false);
      ulong now = GetTickCount64();
      if(m_sym == "") return(false);
      bool need = false;
      if(m_play && m_replay && m_nbt > 0)
        {
         ulong step = 100;
         if(now - m_lastAdv >= step)
           {
            m_lastAdv = now;
            m_rfrac += 0.1 * m_speed / 12.0;          // one candle in about 12 s at speed 1x
            if(m_rfrac >= 1.0) { m_rfrac = 0.0; m_rbar++; if(m_rbar >= m_nbt - 1) { m_rbar = m_nbt - 1; m_play = false; m_rfrac = 0.99; } }
            m_lastModel = 0; need = true;
           }
        }
      if(now - m_lastModel >= 250 || m_lastModel == 0)
        {
         m_lastModel = now;
         long prevLeft = Reliable() ? m_cc.remaining : -5;
         Recompute();
         if(m_replay) need = true;
         else if((Reliable() ? m_cc.remaining : -5) != prevLeft || m_dirty) need = true;
         if(!m_replay)
           {
            static datetime lastSec = 0;
            if(m_now != lastSec) { lastSec = m_now; Samples(); }
            if(m_syncAt == 0 || (datetime)TimeCurrent() - m_syncAt > 30) FindSyncs();
            if(m_alerts && Reliable() && m_cc.remaining > 0 && m_cc.remaining <= m_alertSec && m_alertBar != m_cc.open_time)
              {
               m_alertBar = m_cc.open_time;
               Alert("Candle Sync Timer: ", m_sym, " ", m_tfs, StringFormat(" closes in %d s", (int)m_cc.remaining));
               AddLive(m_now, Tg("Alerta: cierre en ", "Alert: close in ") + IntegerToString((int)m_cc.remaining) + " s", 0);
              }
           }
        }
      if(m_state == 1) { if((need || m_dirty) && now - m_lastRender > 400) { Render(); m_dirty = false; return(true); } return(false); }
      if(m_orbit && (m_tab == 0 || m_tab == 3)) { m_sf.az += 0.012 * (m_orbitSpd + 1); need = true; }
      if(m_have && (m_tab == 0 || m_tab == 3))
        {
         double du = m_tu - m_cu, dv = m_tv - m_cvv;
         if(MathAbs(du) > 0.002 || MathAbs(dv) > 0.002) { m_cu += du * 0.22; m_cvv += dv * 0.22; need = true; }
        }
      if(m_dirty) need = true;
      if(need && now - m_lastRender >= (ulong)(1000 / MathMax(1, m_fps))) { Render(); m_dirty = false; return(true); }
      return(false);
     }
   void Act(const int id)
     {
      if(id >= 1 && id <= 6) { m_tab = id - 1; }
      else if(id == 10) { m_state = (m_state == 1) ? 0 : 1; ApplyRect(); }
      else if(id == 11) { m_state = (m_state == 2) ? 0 : 2; ApplyRect(); }
      else if(id == 12) { m_closed = true; if(m_ready) { m_cv.Destroy(); m_ready = false; } ShowReopen(); Save(); return; }
      else if(id == 13) { m_closed = false; m_re.Destroy(); ApplyRect(); Open(); }
      else if(id >= 20 && id <= 24) m_sf.View(id - 20);
      else if(id == 25) { Cam(); m_orbit = false; }
      else if(id == 26) m_orbit = !m_orbit;
      else if(id >= 27 && id <= 29) m_sf.mode = id - 27;
      else if(id == 30) m_sf.show_trail = !m_sf.show_trail;
      else if(id == 31) m_sf.show_marker = !m_sf.show_marker;
      else if(id == 32) m_sf.show_axes = !m_sf.show_axes;
      else if(id >= 33 && id <= 36) { m_quality = id - 33; if(m_quality < 3) m_sf.stride = (m_quality == 0 ? 2 : 1); }
      else if(id == 37) m_sf.Zoom(1.2);
      else if(id == 38) m_sf.Zoom(1.0 / 1.2);
      else if(id == 39) m_sf.Pan(-24, 0);
      else if(id == 40) m_sf.Pan(24, 0);
      else if(id == 41) m_sf.Pan(0, -24);
      else if(id == 42) m_sf.Pan(0, 24);
      else if(id == 43) m_sf.trail_len = MathMin(QS_TRAIL, m_sf.trail_len + 5);
      else if(id == 44) m_sf.trail_len = MathMax(5, m_sf.trail_len - 5);
      else if(id == 50) { if(!m_replay) { m_replay = true; m_rbar = MathMax(0, m_nbt - 24); m_rfrac = 0.0; } m_play = true; m_lastAdv = GetTickCount64(); }
      else if(id == 51) m_play = false;
      else if(id == 52) { m_play = false; m_rfrac = 0.0; }
      else if(id == 53 || id == 54 || id == 58 || id == 59 || id == 60 || id == 61)
        {
         int d = (id == 53) ? -1 : (id == 54 ? 1 : (id == 58 ? -50 : (id == 59 ? -10 : (id == 60 ? 10 : 50))));
         if(!m_replay) { m_replay = true; m_rbar = m_nbt - 1; }
         m_play = false; m_rfrac = 0.0;
         m_rbar = MathMax(0, MathMin(m_nbt - 1, m_rbar + d));
        }
      else if(id == 55) { m_speed = (m_speed == 1) ? 2 : (m_speed == 2 ? 5 : (m_speed == 5 ? 10 : 1)); }
      else if(id == 56) { m_replay = false; m_play = false; }
      else if(id == 57)
        {
         if(m_nbt > 1)
           {
            if(!m_replay) m_replay = true;
            double fr = (double)(m_lastLx - m_sliderX) / MathMax(1, m_sliderW);
            m_rbar = (int)(MathMax(0.0, MathMin(1.0, fr)) * (m_nbt - 1)); m_rfrac = 0.0; m_play = false;
           }
        }
      else if(id == 70) m_alerts = !m_alerts;
      else if(id == 71) { g_gd_es = !g_gd_es; m_sf.lab_x = Tg("Tiempo", "Time"); }
      else if(id == 72) m_fps = (m_fps == 5) ? 10 : (m_fps == 10 ? 20 : 5);
      else if(id == 73) m_orbitSpd = (m_orbitSpd + 1) % 3;
      else if(id == 76) m_alertSec = MathMax(1, m_alertSec - (m_alertSec > 30 ? 10 : 1));
      else if(id == 77) m_alertSec = MathMin(300, m_alertSec + (m_alertSec >= 30 ? 10 : 1));
      else if(id == 74) { Defaults(); ApplyRect(); }
      m_lastModel = 0; m_dirty = true;
      if(m_ready && !m_closed) { Recompute(); Render(); }
      Save();
     }
   void SetView(const int v) { m_sf.View(v); }
   void SetTab(const int t) { m_tab = t; }
   bool OnWheel(const int x, const int y, const double delta)
     {
      if(!m_ready || m_closed || m_state == 1 || !Inside(x, y) || (m_tab != 0 && m_tab != 3)) return(false);
      m_sf.Zoom(delta > 0 ? 1.1 : 1.0 / 1.1); Render(); Save();
      return(true);
     }
   bool OnMouse(const int x, const int y, const uint state)
     {
      bool down = ((state & 1) == 1), shift = ((state & 4) == 4);
      bool edge = down && !m_down;
      bool used = false;
      if(m_closed)
        {
         if(edge && Inside(x, y)) { Act(13); used = true; }
         m_down = down; return(used);
        }
      if(!m_ready) { m_down = down; return(false); }
      int lx = x - m_x, ly = y - m_y;
      bool inside = Inside(x, y);
      if(edge && inside)
        {
         m_lastLx = lx; m_gx = x; m_gy = y; m_drag = 0; m_edge = 0;
         int id = HitBtn(lx, ly);
         if(id > 0) { if(id == 57) m_drag = 5; Act(id); used = true; }
         else if(ly < GD_HEAD) { m_drag = 1; m_gx = x - m_x; m_gy = y - m_y; used = true; }
         else
           {
            int e = 0;
            if(m_state == 0)
              { if(lx < 7) e |= 1; if(lx > m_w - 8) e |= 2; if(ly > m_h - 8) e |= 4; }
            if(e != 0) { m_drag = 2; m_edge = e; used = true; }
            else if(m_state != 1 && (m_tab == 0 || m_tab == 3) && lx >= m_cx + (m_tab == 0 && m_cw >= 700 ? 215 : 0) && ly >= m_cy && ly < m_cy + m_ch - (m_tab == 0 ? 54 : 0))
              { m_drag = shift ? 4 : 3; used = true; }
            else used = true;
           }
        }
      else if(down && m_down && m_drag != 0)
        {
         used = true;
         if(m_drag == 1 && m_state != 2)
           {
            ChartSize();
            m_nx = MathMax(0, MathMin(MathMax(0, m_chartW - 60), x - m_gx)); m_ny = MathMax(0, MathMin(MathMax(0, m_chartH - 30), y - m_gy));
            m_x = m_nx; m_y = m_ny;
            ObjectSetInteger(0, m_name, OBJPROP_XDISTANCE, m_x); ObjectSetInteger(0, m_name, OBJPROP_YDISTANCE, m_y);
           }
         else if(m_drag == 2)
           {
            ulong now = GetTickCount64();
            int dx = x - m_gx, dy = y - m_gy;
            int nw = m_nw, nh = m_nh, nx = m_nx;
            if((m_edge & 2) != 0) nw = MathMax(GD_MINW, m_nw + dx);
            if((m_edge & 1) != 0) { nw = MathMax(GD_MINW, m_nw - dx); nx = m_nx + (m_nw - nw); }
            if((m_edge & 4) != 0) nh = MathMax(GD_MINH, m_nh + dy);
            m_gx = x; m_gy = y; m_nw = nw; m_nh = nh; m_nx = MathMax(0, nx);
            ApplyRect();
            if(now - m_lastRender > 35) Render(); else m_dirty = true;
           }
         else if(m_drag == 3) { if(x != m_lx || y != m_ly) { m_sf.Rotate((x - m_lx) * 0.012, (y - m_ly) * 0.008); Render(); } }
         else if(m_drag == 4) { if(x != m_lx || y != m_ly) { m_sf.Pan(x - m_lx, y - m_ly); Render(); } }
         else if(m_drag == 5) { m_lastLx = lx; Act(57); }
        }
      else if(!down && m_down && m_drag != 0)
        {
         if(m_drag == 2) { m_dirty = true; Render(); }
         m_drag = 0; Save(); used = true;
        }
      m_down = down; m_lx = x; m_ly = y;
      return(used);
     }
   void Chrome()
     {
      bool rp = m_replay;
      if(m_state == 1)
        {
         Txt(10, 8, "QNE TIMER", GD_CYAN, 13, true);
         Txt(110, 6, CST_FormatLeft(ShownLeft()), Reliable() ? GD_ORANGE : GD_MUTED, 16, true);
         Txt(215, 9, m_tfs, GD_MUTED, 10, true);
         if(rp) Txt(250, 9, "REPLAY", GD_AMBER, 10, true);
         if(m_have && Reliable()) m_cv.FillRectangle(8, m_h - 5, 8 + (int)((m_w - 16) * m_cc.progress / 100.0), m_h - 3, GD_ORANGE);
        }
      else
        {
         Txt(12, 6, "QNE CANDLE SYNC TIMER", GD_CYAN, 14, true);
         Txt(12, 26, m_sym + "  " + m_tfs, GD_MUTED, 11);
         if(m_have)
           {
            Txt(300, 4, CST_FormatLeft(ShownLeft()), Reliable() ? GD_ORANGE : GD_MUTED, 22, true);
            if(m_w >= 700) Txt(400, 6, StateText(), StateColor(), 11, true);
            Txt(400, 22, rp ? Tg("MODO REPLAY - ", "REPLAY MODE - ") + TimeToString(m_now, TIME_DATE | TIME_SECONDS) : Tg("MODO LIVE", "LIVE MODE"), rp ? GD_AMBER : GD_GREEN, 10, true);
           }
        }
      int bx = m_w - 90;
      Bt(bx, 8, 26, "_", 10, false, 22); Bt(bx + 30, 8, 26, m_state == 2 ? "=" : "[]", 11, false, 22); Bt(bx + 60, 8, 26, "x", 12, false, 22);
      if(m_state == 1) return;
      string tn[6] = {"3D", Tg("Telemetria", "Telemetry"), Tg("Analisis", "Analysis"), "Replay", Tg("Eventos", "Events"), Tg("Ajustes", "Settings")};
      int tw = m_w / 6;
      for(int t = 0; t < 6; t++)
        {
         int x = t * tw, y = GD_HEAD;
         m_cv.FillRectangle(x, y, x + tw - 2, y + GD_TABS - 2, t == m_tab ? 0xFF10303C : GD_PANEL);
         m_cv.Rectangle(x, y, x + tw - 2, y + GD_TABS - 2, t == m_tab ? GD_CYAN : GD_LINE);
         Txt(x + tw / 2, y + 5, tn[t], t == m_tab ? GD_CYAN : GD_MUTED, 12, t == m_tab, TA_CENTER);
         AddBtn(x, y, tw - 2, GD_TABS - 2, t + 1);
        }
     }
   void Render()
     {
      if(!m_ready) return;
      ulong t0 = GetTickCount64();
      m_nb = 0;
      m_cv.Erase(GD_BG);
      m_cv.Rectangle(0, 0, m_w - 1, m_h - 1, GD_LINE);
      if(m_state == 1) { Chrome(); m_cv.Update(); m_lastRender = GetTickCount64(); return; }
      m_cx = 0; m_cy = GD_HEAD + GD_TABS + 4; m_cw = m_w; m_ch = m_h - m_cy - 22;
      if(!m_have) Txt(20, m_cy + 20, Tg("Esperando datos del grafico...", "Waiting for chart data..."), GD_MUTED, 13);
      else if(m_tab == 0) Tab3D();
      else if(m_tab == 1) TabTelemetry();
      else if(m_tab == 2) TabAnalysis();
      else if(m_tab == 3) TabReplay();
      else if(m_tab == 4) TabEvents();
      else TabSettings();
      m_cv.FillRectangle(1, 1, m_w - 2, m_cy - 1, GD_BG);
      m_cv.FillRectangle(1, m_h - 22, m_w - 2, m_h - 2, GD_BG);
      m_cv.Rectangle(0, 0, m_w - 1, m_h - 1, GD_LINE);
      Chrome();
      Txt(12, m_h - 18, Tg("Utilidad de grafico: no es una senal ni promete resultados.", "Chart utility. Not a signal; no results are promised."), GD_MUTED, 11);
      m_cv.LineAA(m_w - 6, m_h - 14, m_w - 14, m_h - 6, GD_MUTED); m_cv.LineAA(m_w - 6, m_h - 8, m_w - 8, m_h - 6, GD_MUTED);
      m_cv.Update();
      m_lastRender = GetTickCount64(); m_lastMs = m_lastRender - t0;
      if(m_quality == 3) m_sf.stride = (m_lastMs > 160 ? 2 : 1);
     }
private:
   //--- 3D landscape: every ridge is the expected close of one timeframe; walls = several closing together
   double Spike(const double dtMin) { return(MathExp(-(dtMin * dtMin) / (2.0 * 2.2 * 2.2))); }
   double XOfMin(const double m) { return(((m + 15.0) / 120.0) * 2.0 - 1.0); }
   void Fill3D(const int ax, const int ay, const int aw, const int ah)
     {
      double z[QS_N * QS_N];
      double S[NTF][QS_N];
      double wy[NTF][QS_N];
      for(int m = 0; m < NTF; m++)
         for(int j = 0; j < QS_N; j++)
           {
            double y = (double)j / (QS_N - 1) * 2.0 - 1.0, ym = ((m + 0.5) / NTF) * 2.0 - 1.0;
            wy[m][j] = MathExp(-MathPow((y - ym) / 0.10, 2.0));
           }
      for(int m = 0; m < NTF; m++)
        {
         double tk[48]; int nk = 0;
         if(m_t[m].ok)
           {
            double c0 = (double)(m_t[m].close - m_now) / 60.0, p0 = (double)(m_t[m].open - m_now) / 60.0;
            int ps = (m_t[m].tf == PERIOD_W1 || m_t[m].tf == PERIOD_MN1) ? 0 : PeriodSeconds(m_t[m].tf) / 60;
            if(ps <= 0) { tk[nk++] = c0; tk[nk++] = p0; }
            else
              {
               double t = c0 - ps * MathCeil((c0 + 15.0 + 8.0) / ps);
               while(t < 105.0 + 8.0 && nk < 48) { tk[nk++] = t; t += ps; }
              }
           }
         for(int i = 0; i < QS_N; i++)
           {
            double tm = -15.0 + (double)i / (QS_N - 1) * 120.0, sum = 0.0;
            for(int k = 0; k < nk; k++) sum += Spike(tm - tk[k]);
            S[m][i] = MathMin(1.0, sum);
           }
        }
      for(int i = 0; i < QS_N; i++)
        {
         double tm = -15.0 + (double)i / (QS_N - 1) * 120.0;
         double wall = 0.0;                               // transversal wall where several timeframes close together
         for(int k = 0; k < m_nsync; k++)
           {
            double dt = (double)(m_syncT[k] - m_now) / 60.0;
            wall = MathMax(wall, MathMin(1.0, (m_syncN[k] - 2) / 5.0) * Spike(tm - dt));
           }
         double floor0 = 0.05 + 0.04 * (double)i / (QS_N - 1);
         for(int j = 0; j < QS_N; j++)
           {
            double h = floor0 + 0.30 * wall;
            for(int m = 0; m < NTF; m++)
              {
               if(wy[m][j] < 0.02) continue;
               double amp = 0.40 + 0.60 * m / (NTF - 1);
               h += amp * wy[m][j] * S[m][i];
              }
            z[i * QS_N + j] = h;
           }
        }
      m_sf.SetSurface(z, 0.0, 1.05);
      // trail = elapsed part of the current candle along its own row; marker = now
      double tu[QS_TRAIL], tv[QS_TRAIL], tz[QS_TRAIL];
      int nt = QS_TRAIL;
      double row = (m_cur >= 0) ? ((m_cur + 0.5) / NTF * 2.0 - 1.0) : 0.0;
      double elapsedMin = (m_cur >= 0 && m_t[m_cur].ok) ? MathMax(0.0, (double)(m_now - m_t[m_cur].open) / 60.0) : 0.0;
      for(int k = 0; k < nt; k++)
        {
         double mm = -MathMin(elapsedMin, 15.0) * (double)(nt - 1 - k) / (nt - 1);
         tu[k] = XOfMin(mm); tv[k] = row; tz[k] = 0.20;
        }
      m_sf.SetTrail(tu, tv, tz, nt);
      m_sf.SetMarker(XOfMin(0.0), row, 0.22);
      m_sf.Draw(m_cv, ax, ay, aw, ah);
      // labels: timeframe rows on the left edge, minutes on the front edge
      int sx, sy;
      for(int m = 0; m < NTF; m++)
        {
         m_sf.Proj(-1.06, ((m + 0.5) / NTF) * 2.0 - 1.0, -0.5, sx, sy);
         Txt(sx, sy - 7, m_t[m].nm, m == m_cur ? GD_ORANGE : GD_CYAN, 10, m == m_cur, TA_RIGHT);
        }
      int mins[5] = {0, 30, 60, 90, 105};
      for(int k = 0; k < 5; k++)
        {
         m_sf.Proj(XOfMin((double)mins[k]), 1.10, -0.5, sx, sy);
         Txt(sx, sy - 2, (mins[k] == 0 ? Tg("ahora", "now") : "+" + IntegerToString(mins[k]) + "m"), mins[k] == 0 ? GD_ORANGE : GD_MUTED, 10, mins[k] == 0, TA_CENTER);
        }
     }
   void Tab3D()
     {
      int left = (m_cw >= 700) ? 215 : 0;
      Fill3D(left, m_cy, m_cw - left, m_ch - 54);
      if(left > 0)
        {
         int y = m_cy + 6;
         Txt(12, y, Tg("Que ves", "What you see"), GD_CYAN, 12, true); y += 22;
         Txt(12, y, Tg("Cada cresta es el cierre previsto", "Each ridge is the expected close"), GD_INK, 11); y += 15;
         Txt(12, y, Tg("de una temporalidad (M1 a MN1).", "of one timeframe (M1 to MN1)."), GD_INK, 11); y += 21;
         Txt(12, y, Tg("Muro alto: varias cierran juntas.", "Tall wall: several close together."), GD_INK, 11); y += 21;
         Txt(12, y, Tg("Punto: ahora. Estela: vela actual.", "Dot: now. Trail: current candle."), GD_INK, 11); y += 21;
         Txt(12, y, Tg("Eje 1: de -15 a +105 minutos", "Axis 1: -15 to +105 minutes"), GD_MUTED, 11); y += 15;
         Txt(12, y, Tg("Eje 2: temporalidad", "Axis 2: timeframe"), GD_MUTED, 11); y += 28;
         Readout(107, y + 22, 180, 34, ShownLeft(), Reliable() ? 0xFFFFFFFF : GD_MUTED); y += 54;
         Txt(12, y, Reliable() ? DoubleToString(m_cc.progress, 1) + Tg(" % de la vela formada", " % of the candle formed") : Tg("-- % (hora de cierre no fiable)", "-- % (close time not reliable)"), Reliable() ? GD_ORANGE : GD_MUTED, 11, true); y += 18;
         Txt(12, y, Tg("Cierre: ", "Close: ") + (Reliable() ? TimeToString(m_cc.close_time, TIME_DATE | TIME_MINUTES) : "--"), GD_INK, 11); y += 22;
         Txt(12, y, Tg("Arrastra: girar. Shift+arrastra: mover.", "Drag: rotate. Shift+drag: pan."), GD_MUTED, 10);
        }
      int y1 = m_cy + m_ch - 50, y2 = m_cy + m_ch - 26, x = 8;
      string vn[5] = {"Persp", "Top", "Front", "Side", "Iso"}; int vw[5] = {52, 38, 46, 42, 34};
      for(int k = 0; k < 5; k++) { Bt(x, y1, vw[k], vn[k], 20 + k); x += vw[k] + 4; }
      Bt(x, y1, 46, "Reset", 25); x += 50; Bt(x, y1, 50, "Orbit", 26, m_orbit); x += 54;
      Bt(x, y1, 26, "-", 38); x += 30; Bt(x, y1, 26, "+", 37); x += 34;
      Bt(x, y1, 24, "<", 39); x += 28; Bt(x, y1, 24, ">", 40); x += 28; Bt(x, y1, 24, "^", 41); x += 28; Bt(x, y1, 24, "v", 42);
      x = 8;
      Bt(x, y2, 40, "Wire", 27, m_sf.mode == 0); x += 44; Bt(x, y2, 44, "Solid", 28, m_sf.mode == 1); x += 48; Bt(x, y2, 50, "Hybrid", 29, m_sf.mode == 2); x += 54;
      Bt(x, y2, 44, "Trail", 30, m_sf.show_trail); x += 48; Bt(x, y2, 54, "Marker", 31, m_sf.show_marker); x += 58; Bt(x, y2, 40, "Axes", 32, m_sf.show_axes); x += 44;
      Bt(x, y2, 26, "T-", 44); x += 30; Bt(x, y2, 26, "T+", 43); x += 34;
      string qn[4] = {"Low", "Med", "High", "Auto"};
      for(int k = 0; k < 4; k++) { Bt(x, y2, 40, qn[k], 33 + k, m_quality == k); x += 44; }
     }
   void TabTelemetry()
     {
      int w = m_cw - 16, x = 8, ch = m_ch;
      int hA = (int)(ch * 0.50), hB = (int)(ch * 0.22), hC = ch - hA - hB - 12;
      int yA = m_cy, yB = m_cy + hA + 6, yC = yB + hB + 6;
      Frame(x, yA, w, hA, Tg("Tiempo restante y progreso por temporalidad", "Time left and progress per timeframe"));
      int rowh = (hA - 24) / NTF;
      for(int k = 0; k < NTF; k++)
        {
         int y = yA + 22 + k * rowh;
         bool cur = (k == m_cur);
         Txt(x + 10, y, m_t[k].nm, cur ? GD_CYAN : GD_INK, 11, cur);
         int bx0 = x + 60, bw = (int)(w * 0.52);
         m_cv.FillRectangle(bx0, y + 2, bx0 + bw, y + rowh - 4, 0xFF0F1D26);
         m_cv.Rectangle(bx0, y + 2, bx0 + bw, y + rowh - 4, GD_LINE);
         if(m_t[k].ok) m_cv.FillRectangle(bx0 + 1, y + 3, bx0 + (int)(bw * m_t[k].prog / 100.0), y + rowh - 5, cur ? GD_ORANGE : 0xFF1E7FA0);
         Txt(bx0 + bw + 14, y, m_t[k].ok ? CST_FormatLeft(m_t[k].rem) : "--:--", cur ? GD_ORANGE : GD_INK, 11, cur);
         Txt(bx0 + bw + 100, y, m_t[k].ok ? DoubleToString(m_t[k].prog, 1) + " %" : "-- %", GD_MUTED, 11);
         Txt(x + w - 8, y, m_t[k].ok ? TimeToString(m_t[k].close, TIME_DATE | TIME_MINUTES) : "--", GD_MUTED, 11, false, TA_RIGHT);
        }
      Frame(x, yB, w, hB, Tg("Intervalo entre aperturas de vela (1 = normal, mas = hueco)", "Interval between candle opens (1 = normal, higher = gap)"));
      double dv[GD_M]; int nd = 0; int ps = PeriodSeconds(m_ptf);
      for(int k = 1; k < m_nbt && nd < GD_M; k++) dv[nd++] = (ps > 0) ? MathMin(3.0, (double)(m_bt[k] - m_bt[k - 1]) / ps) : 1.0;
      int Y1 = yB + 18 + (hB - 22) - 1 - (int)(1.0 / 3.0 * (hB - 23));
      m_cv.LineAA(x + 4, Y1, x + w - 4, Y1, GD_LINE);
      Txt(x + w - 6, Y1 - 13, "1", GD_MUTED, 9, false, TA_RIGHT);
      if(nd > 1) Plot(dv, nd, x + 4, yB + 18, w - 8, hB - 22, 0.0, 3.0, GD_AMBER);
      Frame(x, yC, w, hC, Tg("Edad del ultimo tick (segundos): actividad de la cotizacion", "Age of the last tick (seconds): quote activity"));
      double mx = 10.0; for(int k = 0; k < m_nh2; k++) mx = MathMax(mx, m_ageH[k]);
      if(m_nh2 > 1) Plot(m_ageH, m_nh2, x + 4, yC + 18, w - 8, hC - 22, 0.0, mx, GD_CYAN);
      Txt(x + w - 6, yC + 3, "max " + DoubleToString(mx, 0) + " s", GD_MUTED, 10, false, TA_RIGHT);
     }
   void TabAnalysis()
     {
      int colw = (int)(m_cw * 0.52), vx = colw - 8;
      int y = m_cy + 2;
      Txt(12, y, Tg("De donde sale la cuenta atras", "Where the countdown comes from"), GD_CYAN, 12, true); y += 24;
      string s1 = TimeToString(m_now, TIME_DATE | TIME_SECONDS);
      Txt(12, y, Tg("Hora del servidor (estimada)", "Server time (estimated)"), GD_INK, 11); Txt(vx, y, s1, GD_INK, 11, true, TA_RIGHT); y += 20;
      Txt(12, y, Tg("Ultimo tick recibido hace", "Last tick received"), GD_INK, 11); Txt(vx, y, IntegerToString((int)m_age) + " s " + Tg("antes", "ago"), m_age > 120 ? GD_AMBER : GD_INK, 11, true, TA_RIGHT); y += 20;
      Txt(12, y, Tg("Apertura de la vela actual", "Open of the current candle"), GD_INK, 11); Txt(vx, y, m_cc.valid ? TimeToString(m_cc.open_time, TIME_DATE | TIME_SECONDS) : "--", GD_INK, 11, true, TA_RIGHT); y += 20;
      Txt(12, y, Tg("Cierre previsto (apertura + duracion)", "Expected close (open + duration)"), GD_INK, 11); Txt(vx, y, m_cc.valid ? TimeToString(m_cc.close_time, TIME_DATE | TIME_SECONDS) : "--", GD_INK, 11, true, TA_RIGHT); y += 20;
      Txt(12, y, Tg("Duracion de esta vela", "Duration of this candle"), GD_INK, 11); Txt(vx, y, m_cc.valid ? CST_FormatLeft(m_cc.duration) : "--", GD_INK, 11, true, TA_RIGHT); y += 20;
      Txt(12, y, Tg("Transcurrido", "Elapsed"), GD_INK, 11); Txt(vx, y, m_cc.valid ? CST_FormatLeft(m_cc.elapsed) : "--", GD_INK, 11, true, TA_RIGHT); y += 20;
      Txt(12, y, Tg("Restante = max(0, cierre - ahora)", "Remaining = max(0, close - now)"), GD_INK, 11); Txt(vx, y, CST_FormatLeft(ShownLeft()), Reliable() ? GD_ORANGE : GD_MUTED, 12, true, TA_RIGHT); y += 22;
      m_cv.Line(12, y - 2, vx, y - 2, GD_LINE); y += 4;
      Txt(12, y, Tg("Estado", "State"), GD_INK, 11); Txt(vx, y, StateText(), StateColor(), 11, true, TA_RIGHT); y += 20;
      Txt(12, y, Tg("Conexion del terminal", "Terminal connection"), GD_INK, 11); Txt(vx, y, m_conn ? Tg("conectado", "connected") : Tg("sin conexion", "disconnected"), m_conn ? GD_GREEN : GD_RED, 11, true, TA_RIGHT); y += 20;
      Txt(12, y, Tg("Sesion de trading", "Trading session"), GD_INK, 11); Txt(vx, y, m_sess < 0 ? Tg("sin datos", "no data") : (m_sess == 1 ? Tg("abierta", "open") : Tg("cerrada", "closed")), m_sess == 0 ? GD_MUTED : GD_INK, 11, true, TA_RIGHT); y += 20;
      Txt(12, y, Tg("Sin hora fiable: --:--, nunca un tiempo inventado.", "No reliable clock: --:--, never an invented time."), GD_MUTED, 10);
      int x = colw + 14; y = m_cy + 2;
      Txt(x, y, Tg("Proximos cierres sincronizados", "Next synchronized closes"), GD_CYAN, 12, true); y += 22;
      if(m_nsync == 0) Txt(x, y, Tg("Sin coincidencias en 24 h.", "No coincidences within 24 h."), GD_MUTED, 11);
      for(int k = 0; k < m_nsync && k < 6; k++)
        {
         Txt(x, y, TimeToString(m_syncT[k], TIME_DATE | TIME_MINUTES), GD_INK, 11, true);
         Txt(x + 130, y, IntegerToString(m_syncN[k]) + "x", GD_ORANGE, 11, true);
         Txt(x + 160, y, m_syncS[k], GD_MUTED, 10);
         y += 18;
        }
      y += 10;
      Txt(x, y, Tg("Como sacarle provecho", "How to use it"), GD_CYAN, 12, true); y += 22;
      string tx[7];
      tx[0] = Tg("1) Antes de juzgar una vela, mira cuanto", "1) Before judging a candle, see how much");
      tx[1] = Tg("   falta para que cierre.", "   time is left before it closes.");
      tx[2] = Tg("2) Los muros de la pestana 3D marcan cuando", "2) The walls in the 3D tab show when");
      tx[3] = Tg("   varias temporalidades cierran a la vez.", "   several timeframes close together.");
      tx[4] = Tg("3) Activa la alerta en Ajustes (apagada por defecto).", "3) Turn on the alert in Settings (off by default).");
      tx[5] = Tg("4) Replay: repasa como avanza el tiempo vela a vela.", "4) Replay: review how time advances bar by bar.");
      tx[6] = Tg("5) Es una utilidad de tiempo: no da senales.", "5) It is a time utility: it gives no signals.");
      for(int k = 0; k < 7; k++) { Txt(x, y, tx[k], GD_INK, 11); y += 16; }
     }
   void TabReplay()
     {
      int y = m_cy;
      int aw = (int)(m_cw * 0.46);
      Fill3D(34, y, aw - 34, m_ch - 150);
      int x = aw + 10;
      Txt(x, y + 2, m_replay ? Tg("MODO REPLAY", "REPLAY MODE") : Tg("MODO LIVE (reloj actual)", "LIVE MODE (current clock)"), m_replay ? GD_AMBER : GD_GREEN, 13, true);
      Txt(x, y + 24, Tg("Vela: ", "Candle: ") + (m_nbt > 0 ? TimeToString(m_replay ? m_bt[m_rbar] : m_cc.open_time, TIME_DATE | TIME_MINUTES) : "--"), GD_INK, 12);
      Txt(x, y + 46, Tg("Restante  ", "Remaining  ") + CST_FormatLeft(ShownLeft()), Reliable() ? GD_ORANGE : GD_MUTED, 16, true);
      Txt(x, y + 72, Tg("Progreso  ", "Progress  ") + (m_cc.valid ? DoubleToString(m_cc.progress, 1) + " %" : "--"), GD_INK, 11);
      Txt(x, y + 90, Tg("Reloj simulado  ", "Simulated clock  ") + TimeToString(m_now, TIME_DATE | TIME_SECONDS), GD_INK, 11);
      Txt(x, y + 112, Tg("El replay avanza el reloj dentro de la vela", "Replay advances the clock inside the candle"), GD_MUTED, 10);
      Txt(x, y + 126, Tg("elegida usando solo sus horas de apertura", "chosen using only the open times"), GD_MUTED, 10);
      Txt(x, y + 140, Tg("y cierre; no usa precios.", "and close; it uses no prices."), GD_MUTED, 10);
      int cy2 = y + m_ch - 148, w = m_cw - 16;
      Frame(8, cy2, w, 64, Tg("Progreso de la vela seleccionada", "Progress of the selected candle"));
      double pv[2] = {0.0, 100.0};
      m_cv.FillRectangle(14, cy2 + 26, 14 + (int)((w - 12) * (m_cc.progress / 100.0)), cy2 + 44, GD_ORANGE);
      m_cv.Rectangle(14, cy2 + 26, 14 + w - 12, cy2 + 44, GD_LINE);
      int sy = cy2 + 74;
      m_sliderX = 8; m_sliderW = w;
      m_cv.FillRectangle(8, sy + 6, 8 + w, sy + 12, GD_PANEL); m_cv.Rectangle(8, sy + 6, 8 + w, sy + 12, GD_LINE);
      int cur = m_replay ? m_rbar : m_nbt - 1; int span = MathMax(1, m_nbt - 1);
      int hx = 8 + (int)((double)cur / span * w);
      m_cv.FillCircle(MathMax(8, MathMin(8 + w, hx)), sy + 9, 7, m_replay ? GD_AMBER : GD_GREEN);
      AddBtn(8, sy, w, 18, 57);
      int by = sy + 24, bx = 8;
      Bt(bx, by, 52, m_play ? "Play*" : "Play", 50, m_play); bx += 56; Bt(bx, by, 52, "Pause", 51); bx += 56; Bt(bx, by, 48, "Stop", 52); bx += 52;
      Bt(bx, by, 30, "<", 53); bx += 34; Bt(bx, by, 30, ">", 54); bx += 38;
      Bt(bx, by, 40, "-50", 58); bx += 44; Bt(bx, by, 40, "-10", 59); bx += 44; Bt(bx, by, 40, "+10", 60); bx += 44; Bt(bx, by, 40, "+50", 61); bx += 48;
      Bt(bx, by, 60, IntegerToString(m_speed) + "x", 55); bx += 64;
      Bt(bx, by, 50, "LIVE", 56, !m_replay);
     }
   void TabEvents()
     {
      int y = m_cy + 2;
      Txt(12, y, Tg("Eventos de tiempo y de estado", "Time and state events"), GD_CYAN, 12, true); y += 26;
      int shown = 0, maxrows = (m_ch - 70) / 24;
      for(int k = m_nlv - 1; k >= 0 && shown < maxrows; k--, shown++)
        {
         uint c = m_lv[k].sign > 0 ? GD_GREEN : (m_lv[k].sign < 0 ? GD_RED : GD_AMBER);
         m_cv.FillCircle(18, y + 8, 4, c);
         Txt(32, y, TimeToString(m_lv[k].t, TIME_DATE | TIME_SECONDS), GD_MUTED, 11);
         Txt(215, y, m_lv[k].txt, GD_INK, 11);
         y += 24;
        }
      for(int k = m_nev - 1; k >= 0 && shown < maxrows; k--, shown++)
        {
         m_cv.FillCircle(18, y + 8, 4, GD_AMBER);
         Txt(32, y, TimeToString(m_ev[k].t, TIME_DATE | TIME_MINUTES), GD_MUTED, 11);
         Txt(215, y, m_ev[k].txt, GD_INK, 11);
         y += 24;
        }
      if(shown == 0) Txt(12, y, Tg("Sin eventos todavia.", "No events yet."), GD_MUTED, 12);
      Txt(12, m_cy + m_ch - 16, Tg("Avisos de tiempo y estado, no ordenes de compra o venta.", "Time and state notices, not buy or sell orders."), GD_MUTED, 10);
     }
   void TabSettings()
     {
      int y = m_cy + 2;
      Txt(12, y, Tg("Ajustes del widget", "Widget settings"), GD_CYAN, 12, true); y += 28;
      Txt(12, y + 2, Tg("Alerta antes del cierre de la vela", "Alert before the candle closes"), GD_INK, 11); Bt(250, y, 70, m_alerts ? "ON" : "OFF", 70, m_alerts); y += 28;
      Txt(12, y + 2, Tg("Segundos de aviso", "Alert seconds"), GD_INK, 11); Bt(250, y, 30, "-", 76); Txt(292, y + 2, IntegerToString(m_alertSec), GD_INK, 11); Bt(320, y, 30, "+", 77); y += 28;
      Txt(12, y + 2, Tg("Idioma", "Language"), GD_INK, 11); Bt(250, y, 70, g_gd_es ? "Espanol" : "English", 71); y += 28;
      Txt(12, y + 2, Tg("Frecuencia de dibujo", "Drawing rate"), GD_INK, 11); Bt(250, y, 70, IntegerToString(m_fps) + " fps", 72); y += 28;
      Txt(12, y + 2, Tg("Velocidad del auto-orbita", "Auto-orbit speed"), GD_INK, 11); string sn[3] = {"Slow", "Medium", "Fast"}; Bt(250, y, 70, sn[m_orbitSpd], 73); y += 28;
      Txt(12, y + 2, Tg("Calidad grafica", "Graphics quality"), GD_INK, 11); string qn[4] = {"Low", "Med", "High", "Auto"};
      for(int k = 0; k < 4; k++) Bt(250 + k * 44, y, 40, qn[k], 33 + k, m_quality == k); y += 28;
      Txt(12, y + 2, Tg("Longitud de la estela", "Trail length"), GD_INK, 11); Bt(250, y, 30, "-", 44); Txt(292, y + 2, IntegerToString(m_sf.trail_len), GD_INK, 11); Bt(320, y, 30, "+", 43); y += 28;
      Txt(12, y + 2, Tg("Camara", "Camera"), GD_INK, 11); Bt(250, y, 70, "Reset", 25); y += 28;
      Txt(12, y + 2, Tg("Valores por defecto", "Restore defaults"), GD_INK, 11); Bt(250, y, 70, "Reset all", 74);
      int x = (int)(m_cw * 0.60); y = m_cy + 2;
      if(x < 450) return;
      Txt(x, y, Tg("Estado", "Status"), GD_CYAN, 12, true); y += 24;
      Txt(x, y, Tg("Ventana ", "Window ") + IntegerToString(m_w) + "x" + IntegerToString(m_h) + " @ " + IntegerToString(m_x) + "," + IntegerToString(m_y), GD_INK, 11); y += 18;
      Txt(x, y, Tg("Estado: ", "State: ") + (m_state == 0 ? "normal" : (m_state == 1 ? "min" : "max")), GD_INK, 11); y += 18;
      Txt(x, y, Tg("Instancia: ", "Instance: ") + m_key, GD_INK, 11); y += 18;
      Txt(x, y, Tg("Velas cargadas: ", "Bars loaded: ") + IntegerToString(m_nbt), GD_INK, 11); y += 18;
      Txt(x, y, Tg("Ultimo dibujo: ", "Last draw: ") + IntegerToString((int)m_lastMs) + " ms", GD_INK, 11); y += 26;
      Txt(x, y, Tg("Dibujo por software: sin GPU ni DirectX.", "Software drawing: no GPU or DirectX needed."), GD_MUTED, 10); y += 15;
      Txt(x, y, Tg("Cerrar el widget no detiene el indicador.", "Closing the widget does not stop the indicator."), GD_MUTED, 10);
     }
  };
#endif
