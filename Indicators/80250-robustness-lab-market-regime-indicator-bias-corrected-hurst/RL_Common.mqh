//+------------------------------------------------------------------+
//|                                                    RL_Common.mqh |
//|        Robustness Lab - shared statistics, colours, HTML helpers |
//|                                                                  |
//| Part of the "Robustness Lab" toolkit:                            |
//|   - RL_OptimizationMap.mqh  (plateau heatmap for optimisations)  |
//|   - RL_MonteCarlo.mqh       (Monte Carlo drawdown analysis)      |
//|   - RL_Seasonality.mq5      (hour x weekday seasonality map)     |
//|   - RL_Regime.mq5           (market regime: Hurst/ER/volatility) |
//+------------------------------------------------------------------+
#ifndef RL_COMMON_MQH
#define RL_COMMON_MQH

#define RL_FOLDER "RobustnessLab"

//+------------------------------------------------------------------+
//| Basic statistics                                                 |
//+------------------------------------------------------------------+
double RL_Mean(const double &a[],int n=-1)
  {
   if(n<0)
      n=ArraySize(a);
   if(n<=0)
      return(0.0);
   double s=0.0;
   for(int i=0; i<n; i++)
      s+=a[i];
   return(s/n);
  }

double RL_StdDev(const double &a[],int n=-1)
  {
   if(n<0)
      n=ArraySize(a);
   if(n<2)
      return(0.0);
   double m=RL_Mean(a,n);
   double s=0.0;
   for(int i=0; i<n; i++)
      s+=(a[i]-m)*(a[i]-m);
   return(MathSqrt(s/(n-1)));
  }

//--- percentile of an ascending-sorted array, p in [0,1], linear interpolation
double RL_PercentileSorted(const double &sorted[],double p)
  {
   int n=ArraySize(sorted);
   if(n==0)
      return(0.0);
   if(p<=0.0)
      return(sorted[0]);
   if(p>=1.0)
      return(sorted[n-1]);
   double pos=p*(n-1);
   int    lo =(int)MathFloor(pos);
   int    hi =MathMin(lo+1,n-1);
   double w  =pos-lo;
   return(sorted[lo]*(1.0-w)+sorted[hi]*w);
  }

//--- percentile of an unsorted array (copies and sorts internally)
double RL_Percentile(const double &a[],double p)
  {
   double tmp[];
   if(ArrayCopy(tmp,a)<=0)
      return(0.0);
   ArraySort(tmp);
   return(RL_PercentileSorted(tmp,p));
  }

//+------------------------------------------------------------------+
//| Colours                                                          |
//+------------------------------------------------------------------+
color RL_RGB(int r,int g,int b)
  {
   r=MathMax(0,MathMin(255,r));
   g=MathMax(0,MathMin(255,g));
   b=MathMax(0,MathMin(255,b));
   return((color)((b<<16)|(g<<8)|r));
  }

//--- 3-stop scale: t=0 red, t=0.5 amber, t=1 green
color RL_HeatColor(double t)
  {
   if(t<0.0)
      t=0.0;
   if(t>1.0)
      t=1.0;
   int r1,g1,b1,r2,g2,b2;
   double u;
   if(t<0.5)
     {
      r1=192; g1=48;  b1=48;
      r2=236; g2=196; b2=84;
      u=t/0.5;
     }
   else
     {
      r1=236; g1=196; b1=84;
      r2=46;  g2=158; b2=88;
      u=(t-0.5)/0.5;
     }
   return(RL_RGB((int)MathRound(r1+(r2-r1)*u),
                 (int)MathRound(g1+(g2-g1)*u),
                 (int)MathRound(b1+(b2-b1)*u)));
  }

//--- diverging scale around zero: v<0 red, 0 neutral grey, v>0 green; vmax = |max|
color RL_DivergingColor(double v,double vmax)
  {
   if(vmax<=0.0)
      return(RL_RGB(70,74,82));
   double t=v/vmax;
   if(t>1.0)
      t=1.0;
   if(t<-1.0)
      t=-1.0;
   int nr=70,ng=74,nb=82;              // neutral (dark theme friendly)
   if(t>=0.0)
      return(RL_RGB((int)(nr+(46-nr)*t),(int)(ng+(170-ng)*t),(int)(nb+(90-nb)*t)));
   t=-t;
   return(RL_RGB((int)(nr+(205-nr)*t),(int)(ng+(55-ng)*t),(int)(nb+(55-nb)*t)));
  }

string RL_ColorHex(color c)
  {
   int r=(int)(c&0xFF);
   int g=(int)((c>>8)&0xFF);
   int b=(int)((c>>16)&0xFF);
   return(StringFormat("#%02X%02X%02X",r,g,b));
  }

//--- readable text colour (black/white) for a background colour
color RL_TextOn(color bg)
  {
   int r=(int)(bg&0xFF);
   int g=(int)((bg>>8)&0xFF);
   int b=(int)((bg>>16)&0xFF);
   double lum=0.299*r+0.587*g+0.114*b;
   return(lum>150.0 ? clrBlack : clrWhite);
  }

//+------------------------------------------------------------------+
//| Strings / files                                                  |
//+------------------------------------------------------------------+
string RL_HtmlEscape(string s)
  {
   StringReplace(s,"&","&amp;");
   StringReplace(s,"<","&lt;");
   StringReplace(s,">","&gt;");
   StringReplace(s,"\"","&quot;");
   return(s);
  }

string RL_FileSafe(string s)
  {
   string bad[]= {"\\","/",":","*","?","\"","<",">","|"," ","."};
   for(int i=0; i<ArraySize(bad); i++)
      StringReplace(s,bad[i],"_");
   return(s);
  }

string RL_TimeStamp()
  {
   MqlDateTime t;
   TimeToStruct(TimeLocal(),t);
   return(StringFormat("%04d%02d%02d_%02d%02d%02d",t.year,t.mon,t.day,t.hour,t.min,t.sec));
  }

//--- writes text to Terminal\Common\Files\RobustnessLab\<name> (UTF-8). Returns full relative path or "".
string RL_WriteCommonFile(const string name,const string text)
  {
   FolderCreate(RL_FOLDER,FILE_COMMON);
   string path=RL_FOLDER+"\\"+name;
   int h=FileOpen(path,FILE_WRITE|FILE_TXT|FILE_ANSI|FILE_COMMON,0,CP_UTF8);
   if(h==INVALID_HANDLE)
     {
      PrintFormat("RobustnessLab: cannot write %s (error %d)",path,GetLastError());
      return("");
     }
   FileWriteString(h,text);
   FileClose(h);
   return(path);
  }

string RL_HtmlHeader(const string title)
  {
   string s="<!DOCTYPE html><html><head><meta charset=\"utf-8\"><title>"+RL_HtmlEscape(title)+"</title>";
   s+="<style>body{font-family:Segoe UI,Arial,sans-serif;background:#16181d;color:#e6e6e6;margin:24px;max-width:1100px}";
   s+="h1{font-size:22px;margin:0 0 4px}h2{font-size:17px;margin:28px 0 8px;color:#9fd3ff}";
   s+="table{border-collapse:collapse;margin:8px 0}td,th{border:1px solid #333a45;padding:4px 8px;font-size:13px;text-align:right}";
   s+="th{background:#232833}td.l,th.l{text-align:left}.note{color:#9aa3ad;font-size:12px}.good{color:#5fd38d}.bad{color:#ff7a7a}";
   s+="svg{background:#1d2027;border:1px solid #333a45}</style></head><body>";
   s+="<h1>"+RL_HtmlEscape(title)+"</h1>";
   return(s);
  }

string RL_HtmlFooter()
  {
   return("<p class=\"note\">Generated by Robustness Lab for MetaTrader 5 on "+TimeToString(TimeLocal(),TIME_DATE|TIME_MINUTES)+
          ". Statistics describe past data only and are not a forecast.</p></body></html>");
  }

//+------------------------------------------------------------------+
//| Closed-trade loader (deal history)                               |
//| Returns net result per closed position part: profit + swap +     |
//| commission (entry + exit) + fee. Ordered by close time.          |
//+------------------------------------------------------------------+
int RL_LoadClosedTrades(double &pnl[],datetime &closeTime[],datetime from,datetime to,
                        long magic=-1,const string symbol="")
  {
   ArrayResize(pnl,0);
   ArrayResize(closeTime,0);
   if(!HistorySelect(from,to))
      return(0);
   int total=HistoryDealsTotal();
//--- pass 1: entry commissions per position
   long   posIds[];
   double posComm[];
   int    np=0;
   for(int i=0; i<total; i++)
     {
      ulong tk=HistoryDealGetTicket(i);
      if(tk==0)
         continue;
      long type=HistoryDealGetInteger(tk,DEAL_TYPE);
      if(type!=DEAL_TYPE_BUY && type!=DEAL_TYPE_SELL)
         continue;
      if(magic>=0 && HistoryDealGetInteger(tk,DEAL_MAGIC)!=magic)
         continue;
      if(symbol!="" && HistoryDealGetString(tk,DEAL_SYMBOL)!=symbol)
         continue;
      long entry=HistoryDealGetInteger(tk,DEAL_ENTRY);
      if(entry==DEAL_ENTRY_IN)
        {
         ArrayResize(posIds,np+1);
         ArrayResize(posComm,np+1);
         posIds[np] =HistoryDealGetInteger(tk,DEAL_POSITION_ID);
         posComm[np]=HistoryDealGetDouble(tk,DEAL_COMMISSION)+HistoryDealGetDouble(tk,DEAL_FEE);
         np++;
        }
     }
//--- pass 2: closing deals
   int n=0;
   for(int i=0; i<total; i++)
     {
      ulong tk=HistoryDealGetTicket(i);
      if(tk==0)
         continue;
      long type=HistoryDealGetInteger(tk,DEAL_TYPE);
      if(type!=DEAL_TYPE_BUY && type!=DEAL_TYPE_SELL)
         continue;
      if(magic>=0 && HistoryDealGetInteger(tk,DEAL_MAGIC)!=magic)
         continue;
      if(symbol!="" && HistoryDealGetString(tk,DEAL_SYMBOL)!=symbol)
         continue;
      long entry=HistoryDealGetInteger(tk,DEAL_ENTRY);
      if(entry!=DEAL_ENTRY_OUT && entry!=DEAL_ENTRY_INOUT && entry!=DEAL_ENTRY_OUT_BY)
         continue;
      double v=HistoryDealGetDouble(tk,DEAL_PROFIT)+HistoryDealGetDouble(tk,DEAL_SWAP)+
               HistoryDealGetDouble(tk,DEAL_COMMISSION)+HistoryDealGetDouble(tk,DEAL_FEE);
      long pid=HistoryDealGetInteger(tk,DEAL_POSITION_ID);
      for(int k=0; k<np; k++)
         if(posIds[k]==pid)
           {
            v+=posComm[k];
            posComm[k]=0.0;           // charge entry commission only once
            break;
           }
      ArrayResize(pnl,n+1);
      ArrayResize(closeTime,n+1);
      pnl[n]=v;
      closeTime[n]=(datetime)HistoryDealGetInteger(tk,DEAL_TIME);
      n++;
     }
   return(n);
  }

#endif // RL_COMMON_MQH
//+------------------------------------------------------------------+
