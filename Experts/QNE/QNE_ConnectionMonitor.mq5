//+------------------------------------------------------------------+
//|                                         QNE_ConnectionMonitor.mq5 |
//|              QNE Free Tools Factory - Free tool #27              |
//|   Terminal health monitor: connection, ping, trade allowed flag  |
//+------------------------------------------------------------------+
#property copyright "QNE Free Tools Factory"
#property link      "https://github.com/jomickone-glitch/Free-MQL5"
#property version   "1.00"
#property description "Watches terminal connection, server ping and AutoTrading state."
#property description "Read-only: monitors, never trades."

#define UID "QNE_CONN_"
#define PX  12
#define PY  140
#define PW  210
#define PH  150

int g_drop_count=0;
bool  g_was_connected=true;

int OnInit()
  {
   EventSetTimer(2);
   Draw();
   Update();
   return INIT_SUCCEEDED;
  }

void OnDeinit(const int reason)
  {
   EventKillTimer();
   QNEPrefixDelete(UID);
   ChartRedraw();
  }

void Draw()
  {
   QNEHeader(UID,PX,PY,PW,"Connection","MONITOR");
   QNERect(UID,"_body",PX,PY+30,PW,PH,QNE_PANEL);
   int y=PY+40;
   QNELabel(UID,"_l0",PX+10,y,"Server connection",QNE_MUTED,9); y+=22;
   QNELabel(UID,"_l1",PX+10,y,"Ping to server",QNE_MUTED,9);    y+=22;
   QNELabel(UID,"_l2",PX+10,y,"Terminal / EA",QNE_MUTED,9);     y+=22;
   QNELabel(UID,"_l3",PX+10,y,"AutoTrading flag",QNE_MUTED,9);  y+=22;
   QNELabel(UID,"_l4",PX+10,y,"Drops this session",QNE_MUTED,9);y+=22;
   QNELabel(UID,"_l5",PX+10,y,"Last quote time",QNE_MUTED,9);
   ChartRedraw();
  }

void Update()
  {
   bool connected=(TerminalInfoInteger(TERMINAL_CONNECTED)!=0);
   int  ping=(int)TerminalInfoInteger(TERMINAL_PING_LAST);
   bool terminal_ok=(TerminalInfoInteger(TERMINAL_CONNECTED)!=0 &&
                     TerminalInfoInteger(TERMINAL_DISCONNECTED)==0);
   bool ea_allowed=(TerminalInfoInteger(TERMINAL_TRADE_ALLOWED)!=0);

   if(!connected && g_was_connected)
      g_drop_count++;
   g_was_connected=connected;

   QNESetText(UID,"_v0",connected?"ONLINE":"OFFLINE",
              connected?QNE_GREEN:QNE_RED);
   QNESetText(UID,"_v1",(ping>0?string(ping)+" ms":"--"),
              (ping>0 && ping<200)?QNE_GREEN:(ping>=200?QNE_YELLOW:QNE_TEXT));
   QNESetText(UID,"_v2",terminal_ok?"OK":"PROBLEM",
              terminal_ok?QNE_GREEN:QNE_RED);
   QNESetText(UID,"_v3",ea_allowed?"Enabled":"Disabled",
              ea_allowed?QNE_TEXT:QNE_YELLOW);
   QNESetText(UID,"_v4",string(g_drop_count),
              g_drop_count==0?QNE_TEXT:QNE_RED);
   QNESetText(UID,"_v5",TimeToString(SymbolInfoInteger(_Symbol,SYMBOL_TIME),TIME_MINUTES),QNE_TEXT);
   QNERedraw();
  }

void OnTimer()
  {
   Update();
  }

void OnTick()
  {
   Update();
  }
//+------------------------------------------------------------------+
