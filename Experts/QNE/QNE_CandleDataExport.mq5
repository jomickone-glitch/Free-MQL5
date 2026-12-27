//+------------------------------------------------------------------+
//|                                          QNE_CandleDataExport.mq5 |
//|              QNE Free Tools Factory - Free tool #28              |
//|    Export historical candles (OHLCV) to CSV for external study   |
//+------------------------------------------------------------------+
#property copyright "QNE Free Tools Factory"
#property link      "https://github.com/jomickone-glitch/Free-MQL5"
#property version   "1.00"
#property description "Exports OHLCV candles of any timeframe to a CSV file."
#property description "Read-only: reads chart data, never trades."

#define UID "QNE_CDX_"
#define PX  12
#define PY  140
#define PW  230
#define PH  110

int g_bars=1000;

int OnInit()
  {
   Draw();
   QNESetText(UID,"_status","Ready",QNE_MUTED);
   ChartRedraw();
   return INIT_SUCCEEDED;
  }

void OnDeinit(const int reason)
  {
   QNEPrefixDelete(UID);
   ChartRedraw();
  }

void Draw()
  {
   QNEHeader(UID,PX,PY,PW,"Candle Export","EXPORT");
   QNERect(UID,"_body",PX,PY+30,PW,PH,QNE_PANEL);
   QNELabel(UID,"_status",PX+10,PY+40,"Ready",QNE_MUTED,9);
   QNELabel(UID,"_hint",PX+10,PY+58,"Saved in MQL5\\Files (CSV)",QNE_MUTED,8);
   QNEButton(UID,"_b500",PX+10,PY+80,65,22,"500");
   QNEButton(UID,"_b1000",PX+80,PY+80,65,22,"1000");
   QNEButton(UID,"_b5000",PX+150,PY+80,70,22,"5000");
   ChartRedraw();
  }

bool ExportCandles(const int bars)
  {
   MqlRates rates[];
   int got=CopyRates(_Symbol,ChartPeriod(0),0,bars,rates);
   if(got<=0)
     {
      QNESetText(UID,"_status","No data loaded yet",QNE_RED);
      QNERedraw();
      return false;
     }

   ArraySetAsSeries(rates,false);          // oldest first
   string tf_name=EnumToString(ChartPeriod(0));
   StringReplace(tf_name,"PERIOD_","");
   string fname="QNE_Candles_"+_Symbol+"_"+tf_name+"_"+string(got)+".csv";
   int h=FileOpen(fname,FILE_WRITE|FILE_CSV|FILE_ANSI,';');
   if(h==INVALID_HANDLE)
     {
      QNESetText(UID,"_status","Cannot open file",QNE_RED);
      QNERedraw();
      return false;
     }

   FileWrite(h,"time","open","high","low","close","tick_volume","spread");
   for(int i=0;i<got;i++)
      FileWrite(h,TimeToString(rates[i].time,TIME_DATE|TIME_MINUTES),
                DoubleToString(rates[i].open,_Digits),
                DoubleToString(rates[i].high,_Digits),
                DoubleToString(rates[i].low,_Digits),
                DoubleToString(rates[i].close,_Digits),
                (string)rates[i].tick_volume,
                (string)rates[i].spread);
   FileClose(h);

   QNESetText(UID,"_status",string(got)+" candles -> "+fname,QNE_GREEN);
   QNERedraw();
   return true;
  }

void OnChartEvent(const int id,const long &lparam,const double &dparam,const string &sparam)
  {
   if(QNEClicked(UID,"_b500",id,sparam))   { QNESetText(UID,"_status","Exporting...",QNE_ACCENT); ExportCandles(500);  }
   if(QNEClicked(UID,"_b1000",id,sparam))  { QNESetText(UID,"_status","Exporting...",QNE_ACCENT); ExportCandles(1000); }
   if(QNEClicked(UID,"_b5000",id,sparam))  { QNESetText(UID,"_status","Exporting...",QNE_ACCENT); ExportCandles(5000); }
  }

void OnTick()
  {
  }
//+------------------------------------------------------------------+
