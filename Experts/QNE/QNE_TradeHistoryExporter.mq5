//+------------------------------------------------------------------+
//|                                    QNE_TradeHistoryExporter.mq5 |
//|              QNE Free Tools Factory - Free tool #19              |
//|      Export closed trade history to CSV (MQL5/Files folder)      |
//+------------------------------------------------------------------+
#property copyright "QNE Free Tools Factory"
#property link      "https://github.com/jomickone-glitch/Free-MQL5"
#property version   "1.00"
#property description "Exports closed deals of the selected period to a CSV file."
#property description "Read-only: reads history, never opens trades."

#define UID "QNE_THX_"
#define PX  12
#define PY  140
#define PW  220
#define PH  110

int g_days=30;

int OnInit()
  {
   EventSetTimer(1);
   Draw();
   UpdateInfo("Ready");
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
   QNEHeader(UID,PX,PY,PW,"History Export","READ-ONLY");
   QNERect(UID,"_body",PX,PY+30,PW,PH,QNE_PANEL);
   QNELabel(UID,"_status",PX+10,PY+42,"Ready",QNE_MUTED,9);
   QNELabel(UID,"_hint",PX+10,PY+62,"Files saved in MQL5\\Files",QNE_MUTED,8);
   QNEButton(UID,"_b7",PX+10,PY+86,60,20,"7d");
   QNEButton(UID,"_b30",PX+75,PY+86,60,20,"30d");
   QNEButton(UID,"_b365",PX+140,PY+86,70,20,"1 year");
   ChartRedraw();
  }

void UpdateInfo(const string txt)
  {
   QNESetText(UID,"_status",txt,QNE_ACCENT);
   QNERedraw();
  }

bool ExportCSV(const int days)
  {
   datetime from=TimeCurrent()-days*86400;
   if(!HistorySelect(from,TimeCurrent()+60))
      return false;

   int total=HistoryDealsTotal();
   string fname="QNE_History_"+_Symbol+"_"+string(days)+"d.csv";
   int h=FileOpen(fname,FILE_WRITE|FILE_CSV|FILE_ANSI,';');
   if(h==INVALID_HANDLE)
      return false;

   FileWrite(h,"time","ticket","symbol","type","entry","volume","price","profit","swap","commission");
   int rows=0;
   double net=0.0;
   for(int i=0;i<total;i++)
     {
      ulong ticket=HistoryDealGetTicket(i);
      if(ticket==0)
         continue;
      long entry=HistoryDealGetInteger(ticket,DEAL_ENTRY);
      if(entry!=DEAL_ENTRY_OUT && entry!=DEAL_ENTRY_INOUT)
         continue;                       // only closing deals carry the P/L
      string sym=HistoryDealGetString(ticket,DEAL_SYMBOL);
      long   dtyp=HistoryDealGetInteger(ticket,DEAL_TYPE);
      double vol =HistoryDealGetDouble(ticket,DEAL_VOLUME);
      double prc =HistoryDealGetDouble(ticket,DEAL_PRICE);
      double p   =HistoryDealGetDouble(ticket,DEAL_PROFIT);
      double sw  =HistoryDealGetDouble(ticket,DEAL_SWAP);
      double cm  =HistoryDealGetDouble(ticket,DEAL_COMMISSION);
      datetime t =(datetime)HistoryDealGetInteger(ticket,DEAL_TIME);
      net+=p+sw+cm;
      rows++;
      FileWrite(h,TimeToString(t,TIME_DATE|TIME_MINUTES),
                (string)ticket,sym,
                (dtyp==DEAL_TYPE_BUY?"buy":"sell"),
                "close",DoubleToString(vol,2),DoubleToString(prc,5),
                DoubleToString(p,2),DoubleToString(sw,2),DoubleToString(cm,2));
     }
   FileClose(h);
   UpdateInfo(string(rows)+" deals | net "+DoubleToString(net,2)+" -> "+fname);
   return true;
  }

void OnChartEvent(const int id,const long &lparam,const double &dparam,const string &sparam)
  {
   if(QNEClicked(UID,"_b7",id,sparam))   { g_days=7;   UpdateInfo("Exporting 7d...");   ExportCSV(7);   }
   if(QNEClicked(UID,"_b30",id,sparam))  { g_days=30;  UpdateInfo("Exporting 30d...");  ExportCSV(30);  }
   if(QNEClicked(UID,"_b365",id,sparam)) { g_days=365; UpdateInfo("Exporting 1y...");  ExportCSV(365); }
  }

void OnTimer()
  {
  }

void OnTick()
  {
  }
//+------------------------------------------------------------------+
