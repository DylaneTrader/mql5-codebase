//+------------------------------------------------------------------+
//| TesterVsLive.mq5                                                 |
//| Free utility: does your live account trade like your backtest?   |
//|                                                                  |
//| TesterVsLive (c) 2026 Trung - MIT License.                       |
//| MQL5 port (c) 2026 Trung. Free to use, modify and share,         |
//| no warranty, not trading advice.                                 |
//|                                                                  |
//| Doc 1 bao cao Strategy Tester (.htm, MT5 hoac MT4) -> ghep tung  |
//| lenh voi lich su tai khoan that (hoac 1 bao cao thu 2) -> do:    |
//|   - ty le khop lenh (Jaccard), lenh bi lo / lenh thua ra         |
//|   - truot gia vao / ra, do tre, ly do dong lech                  |
//|   - % loi nhuan backtest con giu duoc tren live                  |
//|   - phi that (commission + swap)                                 |
//| Chi DOC du lieu, khong dat / sua / dong lenh.                    |
//| Thuat toan ghep = TesterVsLive.mq4 v1.01 (tvl_reference_mt5.py). |
//|                                                                  |
//| MT5: bao cao co bang Deals (in / out / in-out / out by) -> moi   |
//| deal "in" la 1 lenh; deal out dong lenh nguoc chieu (bao cao     |
//| khong co cot Position: >= 2 lenh du khoi luong thi chon lenh co  |
//| loi nhuan ly thuyet gan cot Profit nhat). Lich su tai khoan ghep |
//| theo DEAL_POSITION_ID (hedging va netting).                       |
//+------------------------------------------------------------------+
#property copyright "TesterVsLive (c) 2026 Trung - MIT License. MQL5 port (c) 2026 Trung"
#property link      "https://www.mql5.com/en/users/pa_babyboy14288/seller"
#property version   "1.00"
#property description "Match every trade of a Strategy Tester report against your real account history (or a second report)."
#property description "Shows match rate, missed / extra trades, entry and exit slippage, delay, real costs and how much of the backtest edge survives live."
#property description "Read-only: never opens, modifies or closes orders. Reads MT5 and MT4 tester reports (.htm)."
#property indicator_chart_window
#property indicator_buffers 0
#property indicator_plots   0

#define PFX  "TVL_"
#define EPS  1e-8
#define MAXC 16

enum ENUM_TVL_UNIT
{
   TVL_UNIT_POINTS = 0,    // Points
   TVL_UNIT_PRICE  = 1     // Price (e.g. $ per oz on gold)
};

enum ENUM_TVL_MODE
{
   TVL_LIVE_HISTORY  = 0,  // Report vs account history
   TVL_SECOND_REPORT = 1   // Report vs a second report
};

//--- inputs (names, meaning and defaults as in the MT4 version)
input group "Reports"
input string           Report_File         = "report.htm";      // Tester report (.htm) in MQL5\Files
input ENUM_TVL_MODE    Compare_Mode        = TVL_LIVE_HISTORY;  // Compare with
input string           Second_Report_File  = "";                // Second report (mode 2)
input bool             Use_Common_Folder   = false;             // Read files from Common\Files
input group "Matching"
input string           Symbol_Filter       = "";                // Live symbol ("" = chart symbol)
input int              Magic_Filter        = -1;                // Live magic number (-1 = all)
input int              Tester_Shift_Min    = 0;                 // Minutes added to report times
input int              Match_Tolerance_Sec = 180;               // Max open-time gap to match (s)
input datetime         From_Time           = 0;                 // Window start (0 = auto overlap)
input datetime         To_Time             = 0;                 // Window end (0 = auto overlap)
input group "Display"
input ENUM_TVL_UNIT    Display_Unit        = TVL_UNIT_POINTS;   // Show distances in
input bool             Draw_Marks          = true;              // Draw trades on chart
input int              Max_Marks           = 1500;              // Max trades drawn
input bool             Export_CSV          = true;              // Write TVL_matches.csv
input ENUM_BASE_CORNER Panel_Corner        = CORNER_LEFT_UPPER; // Panel corner
input int              Panel_X             = 10;                // Panel X offset
input int              Panel_Y             = 20;                // Panel Y offset
input int              Font_Size           = 9;                 // Panel font size

//--- 1 lenh (tu bao cao hoac lich su)
struct TvlTrade
{
   long     ticket;    // MT5: order mo lenh (= position id khi hedging); MT4: ticket
   long     posId;     // lich su MT5: DEAL_POSITION_ID
   datetime tOpen;
   datetime tClose;
   int      dir;       // 1 buy, -1 sell
   double   lots;
   double   pOpen;
   double   pClose;    // MT5: trung binh theo khoi luong cac deal dong
   double   profit;
   double   costs;     // commission + swap (+ fee)
   string   reason;    // sl / tp / close / end / stopout
   bool     closed;
   bool     pending;   // MT4: lenh cho chua khop
   int      match;     // chi so ben kia, -1 = khong khop
   double   rem;       // khoi luong con mo (luc dung lenh)
   double   xv;        // khoi luong da dong
   double   xpv;       // tong khoi luong x gia dong
};

//--- 1 deal MT5 (bao cao hoac lich su)
struct TvlDeal
{
   datetime t;
   long     ticket;    // order
   long     posId;     // 0 = khong biet (bao cao)
   int      dir;       // loai deal: 1 buy, -1 sell
   int      entry;     // 0 in, 1 out, 2 in/out, 3 out by
   double   vol;
   double   price;
   double   profit;
   double   cost;
   string   reason;
   bool     keep;      // lich su: deal mo qua bo loc magic
};

//--- 1 dong cua bang
struct PItem
{
   int    kind;        // 0 kv, 1 section, 2 line, 3 verdict, 4 gap, 5 message, 6 foot
   string k;
   string v;
   color  ck;
   color  cv;
   string tip;
   int    click;       // >=0: so thu tu dong gap (bam de xem tren chart)
};

TvlTrade A[];   // ben tester (bao cao 1)
TvlTrade B[];   // ben live (hoac bao cao 2)
int nA=0, nB=0;

//--- ket qua
string   g_repSymbol="", g_repEA="", g_repServer="", g_fmtA="", g_fmtB="", g_eaB="", g_sideB="";
string   g_err="", g_hint="", g_status="", g_lastPrinted="";
datetime g_from=0, g_to=0;
int      g_tA=0, g_tB=0, g_m=0, g_missed=0, g_extra=0, g_reasonMis=0;
double   g_jac=0, g_slipIn=0, g_slipOut=0, g_delay=0, g_ptsA=0, g_ptsB=0;
double   g_missedPts=0, g_extraPts=0, g_costA=0, g_costB=0, g_costPtsA=0, g_costPtsB=0, g_retained=0;
double   g_allPtsA=0, g_allPtsB=0, g_kA=0, g_kB=0;
double   g_point=0.00001, g_mppLot=0;   // tien moi point moi 1.00 lot
int      g_digits=5;
string   g_ptSym="";
int      g_worst[5];
double   WorstD[5];
int      g_nWorst=0;
bool     g_min=false, g_marks=true, g_ran=false;
int      g_histCount=-1;
ulong    g_lastHistCheck=0;
datetime g_lastBarChk=0;
color    g_chartBg=clrNONE;
color    C_BG,C_HEAD,C_TXT,C_MUTED,C_LINE,C_GOOD,C_WARN,C_BAD,C_ACC,C_VGOOD,C_VWARN,C_VBAD,C_MA,C_MB,C_MX,C_ME;
PItem    g_it[];
int      g_nit=0;

//+------------------------------------------------------------------+
//| Moi truong                                                       |
//+------------------------------------------------------------------+
// tester khong-visual: khong ve gi (khong ai nhin thay, va de chay nhanh)
bool CanDraw()
{
   if(MQLInfoInteger(MQL_TESTER) && !MQLInfoInteger(MQL_VISUAL_MODE)) return(false);
   return(true);
}

string GvName() { return(PFX+"min_"+IntegerToString(ChartID())); }

string FilesDir() { return(Use_Common_Folder ? "Terminal\\Common\\Files" : "MQL5\\Files"); }

//+------------------------------------------------------------------+
//| Tien ich chuoi / file                                            |
//+------------------------------------------------------------------+
bool ReadText(string name,string &out)
{
   out="";
   if(name=="") return(false);
   int flags=FILE_READ|FILE_BIN|FILE_SHARE_READ|FILE_SHARE_WRITE;
   if(Use_Common_Folder) flags|=FILE_COMMON;
   ResetLastError();
   int h=FileOpen(name,flags);
   if(h==INVALID_HANDLE) return(false);
   int sz=(int)FileSize(h);
   uchar buf[];
   if(sz>0)
   {
      ArrayResize(buf,sz);
      FileReadArray(h,buf,0,sz);
   }
   FileClose(h);
   if(sz>=2 && buf[0]==0xFF && buf[1]==0xFE)        // UTF-16 LE (bao cao MT5)
   {
      int n=(sz-2)/2;
      ushort w[];
      ArrayResize(w,n);
      for(int i=0;i<n;i++) w[i]=(ushort)(buf[2+2*i]|(buf[3+2*i]<<8));
      out=ShortArrayToString(w);
   }
   else if(sz>0)
   {
      int st=(sz>=3 && buf[0]==0xEF && buf[1]==0xBB && buf[2]==0xBF) ? 3 : 0;
      out=CharArrayToString(buf,st,sz-st,(st==3) ? CP_UTF8 : CP_ACP);
   }
   return(StringLen(out)>0);
}

string CleanCell(string s)
{
   // bo the con, &nbsp;, &amp;, khoang trang 2 dau
   string r=s;
   if(StringFind(s,"<")>=0 || StringFind(s,">")>=0)
   {
      ushort tmp[];
      int n=StringLen(s), m=0;
      ArrayResize(tmp,n+1);
      bool tag=false;
      for(int i=0;i<n;i++)
      {
         ushort c=StringGetCharacter(s,i);
         if(c=='<') { tag=true; continue; }
         if(c=='>') { tag=false; continue; }
         if(!tag) tmp[m++]=c;
      }
      tmp[m]=0;
      r=ShortArrayToString(tmp,0,m);
   }
   if(StringFind(r,"&")>=0)
   {
      StringReplace(r,"&nbsp;"," ");
      StringReplace(r,"&amp;","&");
   }
   StringTrimLeft(r);
   StringTrimRight(r);
   return(r);
}

double Num(string s)
{
   StringReplace(s," ","");
   StringReplace(s,ShortToString(0xA0),"");
   StringReplace(s,",","");
   if(s=="") return(EMPTY_VALUE);
   return(StringToDouble(s));
}

double Num0(string s) { double v=Num(s); return((v==EMPTY_VALUE) ? 0.0 : v); }

bool IsTimeCell(string s)
{
   // "YYYY.MM.DD HH:MM" (MT4) hoac "YYYY.MM.DD HH:MM:SS" (MT5)
   if(StringLen(s)<16) return(false);
   return(StringGetCharacter(s,4)=='.' && StringGetCharacter(s,7)=='.' && StringGetCharacter(s,13)==':');
}

bool IsDigits(string s)
{
   int n=StringLen(s);
   if(n==0) return(false);
   for(int i=0;i<n;i++){ ushort c=StringGetCharacter(s,i); if(c<'0'||c>'9') return(false); }
   return(true);
}

// doc hang <tr ...</tr> tiep theo tu pos -> cac o <td>; -1 = het
int NextRow(const string &txt,int &pos,string &cells[])
{
   int a=StringFind(txt,"<tr",pos);
   if(a<0) return(-1);
   int b=StringFind(txt,"</tr>",a);
   if(b<0) return(-1);
   string row=StringSubstr(txt,a,b-a);
   pos=b+5;
   int nc=0,p=0;
   while(nc<MAXC)
   {
      int c=StringFind(row,"<td",p);
      if(c<0) break;
      int g=StringFind(row,">",c);
      if(g<0) break;
      int e=StringFind(row,"</td>",g);
      if(e<0) break;
      cells[nc++]=CleanCell(StringSubstr(row,g+1,e-g-1));
      p=e+5;
   }
   return(nc);
}

void InitTrade(TvlTrade &t,long tk,datetime tm,int d,double v,double p,long pos)
{
   t.ticket=tk; t.posId=pos; t.tOpen=tm; t.tClose=0; t.dir=d; t.lots=v; t.pOpen=p; t.pClose=0;
   t.profit=0; t.costs=0; t.reason=""; t.closed=false; t.pending=false; t.match=-1;
   t.rem=v; t.xv=0; t.xpv=0;
}

int FindTicket(TvlTrade &arr[],int n,long tk)
{
   for(int i=n-1;i>=0;i--) if(arr[i].ticket==tk) return(i);
   return(-1);
}

void SortByOpen(TvlTrade &arr[],int n)
{
   // insertion sort on dinh (gio vao, roi ticket)
   for(int i=1;i<n;i++)
   {
      TvlTrade x=arr[i];
      int j=i-1;
      while(j>=0 && (arr[j].tOpen>x.tOpen || (arr[j].tOpen==x.tOpen && arr[j].ticket>x.ticket)))
      {
         arr[j+1]=arr[j];
         j--;
      }
      arr[j+1]=x;
   }
}

//+------------------------------------------------------------------+
//| Deal -> lenh (dung chung cho bao cao MT5 va lich su tai khoan)    |
//+------------------------------------------------------------------+
string ReasonFromComment(string c)
{
   string s=c; StringToLower(s);
   if(StringFind(s,"sl")==0) return("sl");
   if(StringFind(s,"tp")==0) return("tp");
   if(StringFind(s,"so")==0) return("stopout");
   if(StringFind(s,"end of test")==0) return("end");
   return("close");
}

// dong q lot cua lenh r bang deal dl (phi / loi nhuan chia theo ty le khoi luong)
void Consume(TvlTrade &r,double q,const TvlDeal &dl)
{
   r.rem-=q;
   r.xv+=q;
   r.xpv+=q*dl.price;
   double share=(dl.vol>0) ? q/dl.vol : 0.0;
   r.costs+=dl.cost*share;
   r.profit+=dl.profit*share;
   r.tClose=dl.t;
   r.reason=dl.reason;
   if(r.rem<=EPS)
   {
      r.rem=0;
      r.closed=true;
      r.pClose=(r.xv>0) ? r.xpv/r.xv : dl.price;
   }
}

// K = tien moi 1.0 gia moi 1.00 lot: trung vi tu cac lan dong khong mo ho (0 = khong du mau)
double EstimateK(TvlDeal &d[],int nd)
{
   int    od[];  double op[];  double orem[];
   int    no=0;
   double smp[]; int ns=0;
   for(int i=0;i<nd;i++)
   {
      if(d[i].entry==0)
      {
         ArrayResize(od,no+1,256); ArrayResize(op,no+1,256); ArrayResize(orem,no+1,256);
         od[no]=d[i].dir; op[no]=d[i].price; orem[no]=d[i].vol; no++;
         continue;
      }
      int c=-d[i].dir;
      int nc=0, one=-1;
      for(int k=0;k<no;k++) if(od[k]==c && orem[k]>EPS){ nc++; if(one<0) one=k; }
      if((d[i].entry==1 || d[i].entry==3) && nc==1 && MathAbs(orem[one]-d[i].vol)<=EPS)
      {
         double dp=d[i].price-op[one];
         if(MathAbs(dp)>1e-4*d[i].price && d[i].vol>0)
         {
            double kk=d[i].profit/(c*dp*d[i].vol);
            if(kk>0){ ArrayResize(smp,ns+1,256); smp[ns++]=kk; }
         }
      }
      double left=d[i].vol;
      for(int k=0;k<no && left>EPS;k++)
      {
         if(od[k]!=c || orem[k]<=EPS) continue;
         double q=MathMin(orem[k],left);
         orem[k]-=q;
         left-=q;
      }
      // bo vi tri da dong
      int w=0;
      for(int k=0;k<no;k++) if(orem[k]>EPS){ od[w]=od[k]; op[w]=op[k]; orem[w]=orem[k]; w++; }
      no=w;
      if(d[i].entry==2 && left>EPS)
      {
         ArrayResize(od,no+1,256); ArrayResize(op,no+1,256); ArrayResize(orem,no+1,256);
         od[no]=d[i].dir; op[no]=d[i].price; orem[no]=left; no++;
      }
   }
   if(ns<3) return(0.0);
   ArrayResize(smp,ns);
   ArraySort(smp);
   return((ns%2==1) ? smp[ns/2] : 0.5*(smp[ns/2-1]+smp[ns/2]));
}

// usePos=true (lich su): deal dong chi dong lenh cung DEAL_POSITION_ID
int BuildTrades(TvlDeal &d[],int nd,double K,bool usePos,TvlTrade &out[])
{
   TvlTrade R[];
   int nR=0;
   int op[];      // chi so lenh dang mo, theo thu tu mo
   int no=0;
   int cand[];
   ArrayResize(cand,0,64);
   for(int i=0;i<nd;i++)
   {
      if(d[i].entry==0)
      {
         if(!d[i].keep) continue;
         ArrayResize(R,nR+1,1024);
         InitTrade(R[nR],d[i].ticket,d[i].t,d[i].dir,d[i].vol,d[i].price,d[i].posId);
         R[nR].costs+=d[i].cost;
         ArrayResize(op,no+1,256); op[no++]=nR;
         nR++;
         continue;
      }
      int c=-d[i].dir;
      int nc=0;
      for(int k=0;k<no;k++)
      {
         int r=op[k];
         if(R[r].dir!=c || R[r].rem<=EPS) continue;
         if(usePos && R[r].posId!=d[i].posId) continue;
         ArrayResize(cand,nc+1,64); cand[nc++]=r;
      }
      double left=d[i].vol;
      if(!usePos && (d[i].entry==1 || d[i].entry==3))
      {
         int pick=-1, nfull=0, exact=-1, firstFull=-1;
         for(int k=0;k<nc;k++)
         {
            int r=cand[k];
            if(R[r].rem<d[i].vol-EPS) continue;
            nfull++;
            if(firstFull<0) firstFull=r;
            if(exact<0 && MathAbs(R[r].rem-d[i].vol)<=EPS) exact=r;
         }
         if(K>0 && nfull>=2)
         {
            double best=-1;
            for(int k=0;k<nc;k++)
            {
               int r=cand[k];
               if(R[r].rem<d[i].vol-EPS) continue;
               double err=MathAbs(c*(d[i].price-R[r].pOpen)*d[i].vol*K-d[i].profit);
               if(best<0 || err<best){ best=err; pick=r; }
            }
         }
         else if(nfull>=1) pick=(exact>=0) ? exact : firstFull;
         if(pick>=0)
         {
            Consume(R[pick],d[i].vol,d[i]);
            left=0;
         }
      }
      for(int k=0;k<nc && left>EPS;k++)
      {
         int r=cand[k];
         if(R[r].rem<=EPS) continue;
         double q=MathMin(R[r].rem,left);
         Consume(R[r],q,d[i]);
         left-=q;
      }
      int w=0;
      for(int k=0;k<no;k++) if(!R[op[k]].closed) op[w++]=op[k];
      no=w;
      if(d[i].entry==2 && left>EPS && d[i].keep)
      {
         ArrayResize(R,nR+1,1024);
         InitTrade(R[nR],d[i].ticket,d[i].t,d[i].dir,left,d[i].price,d[i].posId);
         R[nR].costs+=d[i].cost*((d[i].vol>0) ? left/d[i].vol : 0.0);
         ArrayResize(op,no+1,256); op[no++]=nR;
         nR++;
      }
   }
   int n=0;
   ArrayResize(out,0);
   for(int i=0;i<nR;i++)
   {
      if(!R[i].closed) continue;
      ArrayResize(out,n+1,1024);
      out[n++]=R[i];
   }
   SortByOpen(out,n);
   return(n);
}

//+------------------------------------------------------------------+
//| Bao cao MT5 (bang Deals). -1 = khong phai dinh dang MT5          |
//+------------------------------------------------------------------+
int ParseMT5(const string &txt,TvlTrade &out[],string &sym,string &ea,string &server,double &K)
{
   string cells[MAXC];
   int dealsAt=StringFind(txt,">Deals<");
   if(dealsAt<0) dealsAt=0;
   //--- phan Settings: Expert / Symbol / server
   string symSet="";
   int pos=0;
   while(true)
   {
      int nc=NextRow(txt,pos,cells);
      if(nc<0) break;
      if(nc>=2 && cells[0]=="Symbol:" && symSet=="") symSet=cells[1];
      if(nc>=2 && cells[0]=="Expert:" && ea=="") ea=cells[1];
      if(nc==1 && server=="")
      {
         int b=StringFind(cells[0]," (Build ");
         if(b>0) server=StringSubstr(cells[0],0,b);
      }
      if((symSet!="" && ea!="") || pos>dealsAt) break;
   }
   //--- bang Deals
   TvlDeal dl[];
   string  ds[];
   int nd=0;
   pos=dealsAt;
   while(true)
   {
      int nc=NextRow(txt,pos,cells);
      if(nc<0) break;
      if(nc<13 || !IsTimeCell(cells[0]) || !IsDigits(cells[1])) continue;
      string typ=cells[3], en=cells[4];
      StringToLower(typ); StringToLower(en);
      if(typ!="buy" && typ!="sell") continue;
      int e=(en=="in") ? 0 : (en=="out") ? 1 : (en=="in/out") ? 2 : (en=="out by") ? 3 : -1;
      if(e<0) continue;
      ArrayResize(dl,nd+1,4096); ArrayResize(ds,nd+1,4096);
      ds[nd]=cells[2];
      dl[nd].t=StringToTime(cells[0])+Tester_Shift_Min*60;
      dl[nd].ticket=IsDigits(cells[7]) ? StringToInteger(cells[7]) : StringToInteger(cells[1]);
      dl[nd].posId=0;
      dl[nd].dir=(typ=="buy") ? 1 : -1;
      dl[nd].entry=e;
      dl[nd].vol=Num0(cells[5]);
      dl[nd].price=Num0(cells[6]);
      dl[nd].profit=Num0(cells[10]);
      dl[nd].cost=Num0(cells[8])+Num0(cells[9]);
      dl[nd].reason=ReasonFromComment(cells[12]);
      dl[nd].keep=true;
      nd++;
   }
   if(nd==0) return(-1);
   //--- simbol chinh: simbol trong Settings neu co deal, neu khong la simbol nhieu deal nhat
   string us[]; int uc[]; int nu=0;
   for(int i=0;i<nd;i++)
   {
      int k=-1;
      for(int j=0;j<nu;j++) if(us[j]==ds[i]){ k=j; break; }
      if(k<0){ ArrayResize(us,nu+1); ArrayResize(uc,nu+1); us[nu]=ds[i]; uc[nu]=0; k=nu; nu++; }
      uc[k]++;
   }
   string main="";
   for(int j=0;j<nu;j++) if(us[j]==symSet) main=symSet;
   if(main=="")
   {
      int best=-1;
      for(int j=0;j<nu;j++) if(best<0 || uc[j]>uc[best]) best=j;
      main=us[best];
   }
   int w=0;
   for(int i=0;i<nd;i++) if(ds[i]==main) dl[w++]=dl[i];
   nd=w;
   sym=main;
   K=EstimateK(dl,nd);
   return(BuildTrades(dl,nd,K,false,out));
}

//+------------------------------------------------------------------+
//| Bao cao MT4 (giu nguyen ban MT4 v1.01)                            |
//+------------------------------------------------------------------+
int ParseMT4(const string &txt,TvlTrade &out[],string &sym,string &ea)
{
   string cells[MAXC];
   int t1=StringFind(txt,"<title>");
   if(t1>=0)
   {
      int t2=StringFind(txt,"</title>",t1);
      if(t2>t1)
      {
         ea=CleanCell(StringSubstr(txt,t1+7,t2-t1-7));
         StringReplace(ea,"Strategy Tester:","");
         StringTrimLeft(ea);
      }
   }
   TvlTrade tmp[];
   int n=0, pos=0;
   ArrayResize(tmp,0,4096);
   while(true)
   {
      int nc=NextRow(txt,pos,cells);
      if(nc<0) break;
      if(nc>=2 && cells[0]=="Symbol" && sym=="")
      {
         sym=cells[1];
         int sp=StringFind(sym," ");
         if(sp>0) sym=StringSubstr(sym,0,sp);
         continue;
      }
      if(nc<8 || !IsDigits(cells[0]) || !IsTimeCell(cells[1])) continue;
      datetime t=StringToTime(cells[1])+Tester_Shift_Min*60;
      string typ=cells[2];
      StringToLower(typ);
      long tk=StringToInteger(cells[3]);
      if(typ=="buy limit" || typ=="sell limit" || typ=="buy stop" || typ=="sell stop")
      {
         ArrayResize(tmp,n+1,4096);
         InitTrade(tmp[n],tk,0,(StringFind(typ,"buy")==0) ? 1 : -1,Num0(cells[4]),0,0);
         tmp[n].pending=true;
         n++;
      }
      else if(typ=="buy" || typ=="sell")
      {
         int k=FindTicket(tmp,n,tk);
         if(k>=0 && tmp[k].pending && tmp[k].tOpen==0)
         {
            tmp[k].tOpen=t; tmp[k].pOpen=Num0(cells[5]); tmp[k].lots=Num0(cells[4]); tmp[k].pending=false;
         }
         else
         {
            ArrayResize(tmp,n+1,4096);
            InitTrade(tmp[n],tk,t,(typ=="buy") ? 1 : -1,Num0(cells[4]),Num0(cells[5]),0);
            n++;
         }
      }
      else if(typ=="close" || typ=="s/l" || typ=="t/p" || typ=="close at stop")
      {
         int k=FindTicket(tmp,n,tk);
         if(k<0) continue;
         double prof=EMPTY_VALUE;
         for(int j=8;j<nc;j++){ double v=Num(cells[j]); if(v!=EMPTY_VALUE){ prof=v; break; } }
         tmp[k].tClose=t;
         tmp[k].pClose=Num0(cells[5]);
         tmp[k].profit=(prof==EMPTY_VALUE) ? 0 : prof;
         tmp[k].closed=(prof!=EMPTY_VALUE);
         tmp[k].reason=(typ=="s/l") ? "sl" : (typ=="t/p") ? "tp" : (typ=="close") ? "close" : "end";
      }
   }
   int m=0;
   ArrayResize(out,0);
   for(int i=0;i<n;i++)
   {
      if(tmp[i].tOpen==0 || !tmp[i].closed) continue;
      ArrayResize(out,m+1,4096);
      out[m++]=tmp[i];
   }
   SortByOpen(out,m);
   return(m);
}

bool ParseReport(string file,TvlTrade &out[],int &nOut,string &sym,string &ea,string &server,string &fmt,double &K,string &err,string &hint)
{
   string txt;
   nOut=0; ArrayResize(out,0); K=0; fmt="";
   if(file=="")
   {
      err="Report_File is empty.";
      hint="Enter the file name of a Strategy Tester report (.htm) saved in "+FilesDir()+".";
      return(false);
   }
   if(StringFind(file,":")>=0)
   {
      err="MetaTrader can only read files inside "+FilesDir()+".";
      hint="Copy '"+ShortName(file)+"' into "+FilesDir()+" (File > Open Data Folder) and enter just the file name.";
      return(false);
   }
   if(!ReadText(file,txt))
   {
      bool second=(Compare_Mode==TVL_SECOND_REPORT && file==Second_Report_File && file!=Report_File);
      err="Cannot open '"+file+"' in "+FilesDir()+".";
      hint="1. In the Strategy Tester, right-click the Backtest tab > Report > HTML.\n"+
           "2. Copy the .htm file into "+FilesDir()+" (File > Open Data Folder).\n"+
           "3. Enter its name in "+(second ? "Second_Report_File" : "Report_File")+", then press Run.";
      return(false);
   }
   int n=ParseMT5(txt,out,sym,ea,server,K);
   if(n>=0) fmt="MT5";
   else
   {
      n=ParseMT4(txt,out,sym,ea);
      fmt="MT4";
   }
   nOut=MathMax(n,0);
   if(nOut==0)
   {
      err="No closed trades in '"+ShortName(file)+"'.";
      hint="Use a Strategy Tester report saved as HTML (.htm) from MT5 or MT4.";
      return(false);
   }
   return(true);
}

//+------------------------------------------------------------------+
//| Lich su tai khoan MT5                                             |
//+------------------------------------------------------------------+
string ReasonFromDeal(long r,string cm)
{
   if(r==DEAL_REASON_SL) return("sl");
   if(r==DEAL_REASON_TP) return("tp");
   if(r==DEAL_REASON_SO) return("stopout");
   return(ReasonFromComment(cm)=="end" ? "end" : "close");
}

bool LoadLive(string sym,TvlTrade &out[],int &nOut,string &err,string &hint)
{
   nOut=0; ArrayResize(out,0);
   if(!HistorySelect(0,TimeCurrent()+86400))
   {
      err="The account history is not available yet.";
      hint="Wait for the terminal to connect, then press Run.";
      return(false);
   }
   int h=HistoryDealsTotal();
   g_histCount=h;
   TvlDeal dl[];
   long    ms[];
   int nd=0;
   for(int i=0;i<h;i++)
   {
      ulong tk=HistoryDealGetTicket(i);
      if(tk==0) continue;
      if(HistoryDealGetString(tk,DEAL_SYMBOL)!=sym) continue;
      long ty=HistoryDealGetInteger(tk,DEAL_TYPE);
      if(ty!=DEAL_TYPE_BUY && ty!=DEAL_TYPE_SELL) continue;
      long en=HistoryDealGetInteger(tk,DEAL_ENTRY);
      int e=(en==DEAL_ENTRY_IN) ? 0 : (en==DEAL_ENTRY_OUT) ? 1 : (en==DEAL_ENTRY_INOUT) ? 2 : (en==DEAL_ENTRY_OUT_BY) ? 3 : -1;
      if(e<0) continue;
      long mg=HistoryDealGetInteger(tk,DEAL_MAGIC);
      ArrayResize(dl,nd+1,1024); ArrayResize(ms,nd+1,1024);
      dl[nd].t=(datetime)HistoryDealGetInteger(tk,DEAL_TIME);
      ms[nd]=HistoryDealGetInteger(tk,DEAL_TIME_MSC);
      dl[nd].ticket=HistoryDealGetInteger(tk,DEAL_ORDER);
      if(dl[nd].ticket<=0) dl[nd].ticket=(long)tk;
      dl[nd].posId=HistoryDealGetInteger(tk,DEAL_POSITION_ID);
      dl[nd].dir=(ty==DEAL_TYPE_BUY) ? 1 : -1;
      dl[nd].entry=e;
      dl[nd].vol=HistoryDealGetDouble(tk,DEAL_VOLUME);
      dl[nd].price=HistoryDealGetDouble(tk,DEAL_PRICE);
      dl[nd].profit=HistoryDealGetDouble(tk,DEAL_PROFIT);
      dl[nd].cost=HistoryDealGetDouble(tk,DEAL_COMMISSION)+HistoryDealGetDouble(tk,DEAL_SWAP)+HistoryDealGetDouble(tk,DEAL_FEE);
      dl[nd].reason=ReasonFromDeal(HistoryDealGetInteger(tk,DEAL_REASON),HistoryDealGetString(tk,DEAL_COMMENT));
      dl[nd].keep=(Magic_Filter<0 || mg==Magic_Filter);
      nd++;
   }
   // thu tu thoi gian (ms), roi ticket order
   for(int i=1;i<nd;i++)
   {
      TvlDeal x=dl[i]; long xm=ms[i];
      int j=i-1;
      while(j>=0 && (ms[j]>xm || (ms[j]==xm && dl[j].ticket>x.ticket)))
      {
         dl[j+1]=dl[j]; ms[j+1]=ms[j];
         j--;
      }
      dl[j+1]=x; ms[j+1]=xm;
   }
   nOut=BuildTrades(dl,nd,0,true,out);
   if(nOut==0)
   {
      err="No closed "+sym+" trades"+(Magic_Filter>=0 ? " with magic "+IntegerToString(Magic_Filter) : "")+" in this account's history.";
      hint="Check Symbol_Filter (brokers often add a suffix, e.g. XAUUSDm) and Magic_Filter (-1 = all trades).";
      return(false);
   }
   return(true);
}

//+------------------------------------------------------------------+
//| Ghep lenh + thong ke                                              |
//+------------------------------------------------------------------+
bool InWin(datetime t){ return(t>=g_from && t<=g_to); }

double CapturedPts(const TvlTrade &t)
{
   return(t.dir*(t.pClose-t.pOpen)/g_point);
}

void InsertWorst(int ai,double d)
{
   int k=g_nWorst;
   if(k<5){ g_worst[k]=ai; WorstD[k]=d; g_nWorst++; }
   else
   {
      if(d>=WorstD[4]) return;
      k=4; g_worst[k]=ai; WorstD[k]=d;
   }
   while(k>0 && WorstD[k]<WorstD[k-1])
   {
      double td=WorstD[k]; WorstD[k]=WorstD[k-1]; WorstD[k-1]=td;
      int ti=g_worst[k]; g_worst[k]=g_worst[k-1]; g_worst[k-1]=ti;
      k--;
   }
}

void SetPointSymbol(string liveSym)
{
   // don vi point: simbol live; che do 2 bao cao: simbol cua bao cao neu terminal co, neu khong la chart
   string s=liveSym;
   if(Compare_Mode==TVL_SECOND_REPORT && Symbol_Filter=="" && g_repSymbol!="")
   {
      bool custom=false;
      if(SymbolExist(g_repSymbol,custom) && SymbolInfoDouble(g_repSymbol,SYMBOL_POINT)>0) s=g_repSymbol;
   }
   g_ptSym=s;
   g_point=SymbolInfoDouble(s,SYMBOL_POINT);
   g_digits=(int)SymbolInfoInteger(s,SYMBOL_DIGITS);
   if(g_point<=0){ g_point=_Point; g_digits=_Digits; g_ptSym=_Symbol; }
   if(g_point<=0){ g_point=0.00001; g_digits=5; }
   double tv=SymbolInfoDouble(g_ptSym,SYMBOL_TRADE_TICK_VALUE), ts=SymbolInfoDouble(g_ptSym,SYMBOL_TRADE_TICK_SIZE);
   g_mppLot=(ts>0) ? tv*g_point/ts : 0;
}

void Compute()
{
   g_err=""; g_hint=""; g_m=0; g_tA=0; g_tB=0; g_missed=0; g_extra=0; g_reasonMis=0;
   g_jac=0; g_slipIn=0; g_slipOut=0; g_delay=0; g_ptsA=0; g_ptsB=0;
   g_missedPts=0; g_extraPts=0; g_costA=0; g_costB=0; g_costPtsA=0; g_costPtsB=0; g_retained=0;
   g_allPtsA=0; g_allPtsB=0; g_nWorst=0; g_kA=0; g_kB=0;
   g_repSymbol=""; g_repEA=""; g_repServer=""; g_fmtA=""; g_fmtB=""; g_eaB="";
   nA=0; nB=0;

   if(!ParseReport(Report_File,A,nA,g_repSymbol,g_repEA,g_repServer,g_fmtA,g_kA,g_err,g_hint)) return;

   string sym=(Symbol_Filter!="") ? Symbol_Filter : _Symbol;
   if(Compare_Mode==TVL_LIVE_HISTORY)
   {
      if(!LoadLive(sym,B,nB,g_err,g_hint)) return;
      g_fmtB="LIVE";
      g_sideB="Live history  "+sym+(Magic_Filter>=0 ? "  magic "+IntegerToString(Magic_Filter) : "  (all magic numbers)");
   }
   else
   {
      string s2="",v2="";
      if(Second_Report_File=="")
      {
         g_err="Second_Report_File is empty.";
         g_hint="Enter the second report's file name, or set Compare with = Report vs account history.";
         return;
      }
      if(!ParseReport(Second_Report_File,B,nB,s2,g_eaB,v2,g_fmtB,g_kB,g_err,g_hint)) return;
      g_sideB=ShortName(Second_Report_File)+(g_eaB!="" ? "  ("+g_eaB+")" : "");
   }
   SetPointSymbol(sym);

   //--- cua so so sanh
   datetime tol=(datetime)Match_Tolerance_Sec;
   if(From_Time>0) g_from=From_Time; else g_from=(datetime)MathMax(A[0].tOpen,B[0].tOpen)-tol;
   if(To_Time>0)   g_to=To_Time;     else g_to=(datetime)MathMin(A[nA-1].tOpen,B[nB-1].tOpen)+tol;
   if(g_to<g_from)
   {
      g_err="The report ("+TimeToString(A[0].tOpen,TIME_DATE)+" - "+TimeToString(A[nA-1].tOpen,TIME_DATE)+
            ") and the other side ("+TimeToString(B[0].tOpen,TIME_DATE)+" - "+TimeToString(B[nB-1].tOpen,TIME_DATE)+
            ") do not overlap in time.";
      g_hint="Run the tester over the period you traded live, or check From_Time / To_Time and Tester_Shift_Min.";
      return;
   }

   //--- chi so trong cua so
   int ia[],ib[];
   ArrayResize(ia,0,4096); ArrayResize(ib,0,4096);
   for(int i=0;i<nA;i++){ A[i].match=-1; if(InWin(A[i].tOpen)){ ArrayResize(ia,g_tA+1,4096); ia[g_tA++]=i; } }
   for(int j=0;j<nB;j++){ B[j].match=-1; if(InWin(B[j].tOpen)){ ArrayResize(ib,g_tB+1,4096); ib[g_tB++]=j; } }

   //--- ghep tham lam (giong read_report_ea.jaccard / TesterVsLive.mq4)
   bool used[];
   ArrayResize(used,g_tB);
   if(g_tB>0) ArrayInitialize(used,false);
   int j0=0;
   for(int x=0;x<g_tA;x++)
   {
      datetime ta=A[ia[x]].tOpen;
      int      da=A[ia[x]].dir;
      while(j0<g_tB && B[ib[j0]].tOpen<ta-tol) j0++;
      int best=-1;
      for(int y=j0;y<g_tB;y++)
      {
         datetime tb=B[ib[y]].tOpen;
         if(tb>ta+tol) break;
         if(!used[y] && B[ib[y]].dir==da)
         {
            if(best<0 || MathAbs((double)(tb-ta))<MathAbs((double)(B[ib[best]].tOpen-ta))) best=y;
         }
      }
      if(best>=0)
      {
         used[best]=true;
         A[ia[x]].match=ib[best];
         B[ib[best]].match=ia[x];
         g_m++;
      }
   }
   int den=g_tA+g_tB-g_m;
   g_jac=(den>0) ? (double)g_m/den : 1.0;

   //--- thong ke
   double lotsA=0, lotsB=0;
   for(int x=0;x<g_tA;x++)
   {
      int i=ia[x];
      double pa=CapturedPts(A[i]);
      g_allPtsA+=pa;
      g_costA+=A[i].costs;
      lotsA+=A[i].lots;
      if(A[i].match<0){ g_missed++; g_missedPts+=pa; continue; }
      int k=A[i].match;
      double pb=CapturedPts(B[k]);
      g_ptsA+=pa; g_ptsB+=pb;
      g_slipIn +=A[i].dir*(B[k].pOpen-A[i].pOpen)/g_point;     // duong = vao xau hon backtest
      g_slipOut+=A[i].dir*(A[i].pClose-B[k].pClose)/g_point;   // duong = ra xau hon backtest
      g_delay  +=(double)(B[k].tOpen-A[i].tOpen);
      string ra=A[i].reason, rb=B[k].reason;
      if((ra=="sl"||ra=="tp") && ra!=rb) g_reasonMis++;
      else if((rb=="sl"||rb=="tp") && ra!=rb) g_reasonMis++;
      InsertWorst(i,pb-pa);
   }
   for(int y=0;y<g_tB;y++)
   {
      int j=ib[y];
      double pb=CapturedPts(B[j]);
      g_allPtsB+=pb;
      g_costB+=B[j].costs;
      lotsB+=B[j].lots;
      if(B[j].match<0){ g_extra++; g_extraPts+=pb; }
   }
   if(g_m>0){ g_slipIn/=g_m; g_slipOut/=g_m; g_delay/=g_m; }
   g_retained=(g_ptsA>0) ? 100.0*g_ptsB/g_ptsA : EMPTY_VALUE;
   // chi phi quy ra point cho 1 lenh 1.00 lot (duong = ton phi)
   g_costPtsA=(lotsA>0 && g_mppLot>0) ? -g_costA/(lotsA*g_mppLot) : 0;
   g_costPtsB=(lotsB>0 && g_mppLot>0) ? -g_costB/(lotsB*g_mppLot) : 0;

   if(Export_CSV) WriteCsv();
}

string F6(double v){ return((v==EMPTY_VALUE) ? "na" : DoubleToString(v,6)); }

void PrintSummary()
{
   string s;
   if(g_err!="") s="TesterVsLive: "+g_err+(g_hint!="" ? " | "+g_hint : "");
   else
      s=StringFormat("TVL SUMMARY fmtA=%s fmtB=%s nA=%d nB=%d tA=%d tB=%d m=%d jac=%s missed=%d missedPts=%s extra=%d "+
                     "extraPts=%s slipIn=%s slipOut=%s delay=%s reasonMis=%d ptsA=%s ptsB=%s retained=%s allA=%s allB=%s "+
                     "costA=%s costB=%s point=%s kA=%s kB=%s from=%I64d to=%I64d",
                     g_fmtA,g_fmtB,nA,nB,g_tA,g_tB,g_m,F6(g_jac),g_missed,F6(g_missedPts),g_extra,F6(g_extraPts),
                     F6(g_slipIn),F6(g_slipOut),F6(g_delay),g_reasonMis,F6(g_ptsA),F6(g_ptsB),F6(g_retained),
                     F6(g_allPtsA),F6(g_allPtsB),F6(g_costA),F6(g_costB),DoubleToString(g_point,8),F6(g_kA),F6(g_kB),
                     (long)g_from,(long)g_to);
   StringReplace(s,"\n"," ");
   if(s==g_lastPrinted) return;     // khong lap lai cung 1 dong
   g_lastPrinted=s;
   Print(s);
}

string CsvP(double p){ return(DoubleToString(p,5)); }
string CsvT(datetime t){ return(TimeToString(t,TIME_DATE|TIME_SECONDS)); }

bool WriteCsv()
{
   int flags=FILE_WRITE|FILE_CSV|FILE_ANSI;
   if(Use_Common_Folder) flags|=FILE_COMMON;
   int h=FileOpen("TVL_matches.csv",flags,',');
   if(h==INVALID_HANDLE) return(false);
   FileWrite(h,"status","dir","tester_ticket","tester_open","tester_open_price","tester_close","tester_close_price","tester_reason","tester_pts",
             "other_ticket","other_open","other_open_price","other_close","other_close_price","other_reason","other_pts",
             "entry_slip_pts","exit_slip_pts","delay_sec","other_costs_money","tester_costs_money","tester_lots","other_lots");
   for(int i=0;i<nA;i++)
   {
      if(!InWin(A[i].tOpen)) continue;
      if(A[i].match>=0)
      {
         int k=A[i].match;
         FileWrite(h,"matched",IntegerToString(A[i].dir),IntegerToString(A[i].ticket),CsvT(A[i].tOpen),CsvP(A[i].pOpen),
                   CsvT(A[i].tClose),CsvP(A[i].pClose),A[i].reason,DoubleToString(CapturedPts(A[i]),1),
                   IntegerToString(B[k].ticket),CsvT(B[k].tOpen),CsvP(B[k].pOpen),CsvT(B[k].tClose),CsvP(B[k].pClose),
                   B[k].reason,DoubleToString(CapturedPts(B[k]),1),
                   DoubleToString(A[i].dir*(B[k].pOpen-A[i].pOpen)/g_point,1),
                   DoubleToString(A[i].dir*(A[i].pClose-B[k].pClose)/g_point,1),
                   IntegerToString((long)(B[k].tOpen-A[i].tOpen)),DoubleToString(B[k].costs,2),
                   DoubleToString(A[i].costs,2),DoubleToString(A[i].lots,2),DoubleToString(B[k].lots,2));
      }
      else
         FileWrite(h,"missed",IntegerToString(A[i].dir),IntegerToString(A[i].ticket),CsvT(A[i].tOpen),CsvP(A[i].pOpen),
                   CsvT(A[i].tClose),CsvP(A[i].pClose),A[i].reason,DoubleToString(CapturedPts(A[i]),1),
                   "","","","","","","","","","","",DoubleToString(A[i].costs,2),DoubleToString(A[i].lots,2),"");
   }
   for(int j=0;j<nB;j++)
   {
      if(!InWin(B[j].tOpen) || B[j].match>=0) continue;
      FileWrite(h,"extra",IntegerToString(B[j].dir),"","","","","","","",
                IntegerToString(B[j].ticket),CsvT(B[j].tOpen),CsvP(B[j].pOpen),CsvT(B[j].tClose),
                CsvP(B[j].pClose),B[j].reason,DoubleToString(CapturedPts(B[j]),1),"","","",DoubleToString(B[j].costs,2),
                "","",DoubleToString(B[j].lots,2));
   }
   FileClose(h);
   return(true);
}

//+------------------------------------------------------------------+
//| Mau: theo nen chart (sang / toi)                                  |
//+------------------------------------------------------------------+
int Lum(color c) { return((int)(0.299*(c&0xFF)+0.587*((c>>8)&0xFF)+0.114*((c>>16)&0xFF))); }

color Mix(color a,color b,double t)       // t=0 -> a, t=1 -> b
{
   int r=(int)MathRound((1-t)*(a&0xFF)+t*(b&0xFF));
   int g=(int)MathRound((1-t)*((a>>8)&0xFF)+t*((b>>8)&0xFF));
   int bl=(int)MathRound((1-t)*((a>>16)&0xFF)+t*((b>>16)&0xFF));
   return((color)(r|(g<<8)|(bl<<16)));
}

void Theme()
{
   color bg=(color)ChartGetInteger(0,CHART_COLOR_BACKGROUND);
   g_chartBg=bg;
   bool dark=(Lum(bg)<128);
   C_TXT  = dark ? C'230,233,238' : C'28,32,38';
   C_BG   = dark ? Mix(bg,clrWhite,0.07) : Mix(bg,clrBlack,0.04);
   C_HEAD = dark ? Mix(bg,clrWhite,0.14) : Mix(bg,clrBlack,0.09);
   C_LINE = dark ? Mix(bg,clrWhite,0.22) : Mix(bg,clrBlack,0.18);
   C_MUTED= Mix(C_TXT,bg,0.42);
   C_GOOD = dark ? C'52,211,153'  : C'4,120,87';
   C_WARN = dark ? C'251,191,36'  : C'180,83,9';
   C_BAD  = dark ? C'248,113,113' : C'185,28,28';
   C_ACC  = dark ? C'96,165,250'  : C'29,78,216';
   C_VGOOD= C'16,128,90';
   C_VWARN= C'190,112,10';
   C_VBAD = C'196,48,56';
   C_MA   = dark ? C'59,130,246'  : C'37,99,235';     // A: tester
   C_MB   = dark ? C'249,146,60'  : C'234,88,12';     // B: live / bao cao 2
   C_MX   = dark ? C'248,113,113' : C'220,38,38';     // lenh bi lo
   C_ME   = dark ? C'232,121,249' : C'192,38,211';    // lenh thua ra
}

//+------------------------------------------------------------------+
//| Chu: do rong, cat, xuong dong                                    |
//+------------------------------------------------------------------+
int FS() { return(MathMax(7,MathMin(16,Font_Size))); }

int TW(string s,int size,bool bold)
{
   TextSetFont(bold ? "Segoe UI Semibold" : "Segoe UI",-size*10);
   uint w=0,h=0;
   TextGetSize(s,w,h);
   return((int)w);
}

string Fit(string s,int size,bool bold,int maxW)
{
   if(TW(s,size,bold)<=maxW) return(s);
   int n=StringLen(s);
   while(n>4)
   {
      n--;
      string t=StringSubstr(s,0,n)+"...";
      if(TW(t,size,bold)<=maxW) return(t);
   }
   return(StringSubstr(s,0,4)+"...");
}

int Wrap(string s,int size,int maxW,string &out[])
{
   int n=0;
   string paras[];
   int np=StringSplit(s,'\n',paras);
   for(int p=0;p<np;p++)
   {
      string words[];
      int nw=StringSplit(paras[p],' ',words);
      string line="";
      for(int i=0;i<nw;i++)
      {
         string t=(line=="") ? words[i] : line+" "+words[i];
         if(line!="" && TW(t,size,false)>maxW)
         {
            ArrayResize(out,n+1); out[n++]=line;
            line=words[i];
         }
         else line=t;
      }
      if(line!=""){ ArrayResize(out,n+1); out[n++]=Fit(line,size,false,maxW); }
   }
   return(n);
}

string F1(double v,int d=1){ return(DoubleToString(v,d)); }
string Sgn(double v,int d=1){ return((v>0 ? "+" : "")+DoubleToString(v,d)); }

// so co dau + phan cach hang nghin
string Thou(double v,int d)
{
   string s=DoubleToString(MathAbs(v),d);
   int dot=StringFind(s,".");
   string ip=(dot>=0) ? StringSubstr(s,0,dot) : s;
   string fp=(dot>=0) ? StringSubstr(s,dot) : "";
   string r="";
   int n=StringLen(ip);
   for(int i=0;i<n;i++)
   {
      if(i>0 && (n-i)%3==0) r+=",";
      r+=StringSubstr(ip,i,1);
   }
   bool zero=(DoubleToString(MathAbs(v),d)==DoubleToString(0,d));
   string sg=(v>0 && !zero) ? "+" : (v<0 && !zero) ? "-" : "";
   return(sg+r+fp);
}

// khoang cach gia (dau vao tinh bang point) theo don vi hien thi
string UV(double pts,int dPts=0)
{
   if(Display_Unit==TVL_UNIT_PRICE) return(Thou(pts*g_point,(g_digits>=4) ? g_digits : 2));
   return(Thou(pts,dPts)+" pts");
}

string ShortName(string f)
{
   int p=-1, q;
   string g=f;
   StringReplace(g,"/","\\");
   while((q=StringFind(g,"\\",p+1))>=0) p=q;
   return(StringSubstr(g,p+1));
}

string Cur()
{
   string c=AccountInfoString(ACCOUNT_CURRENCY);
   return((c=="") ? "USD" : c);
}

//+------------------------------------------------------------------+
//| Bang: gom dong roi ve                                            |
//+------------------------------------------------------------------+
void Add(int kind,string k,string v,color ck,color cv,string tip="",int click=-1)
{
   ArrayResize(g_it,g_nit+1,64);
   g_it[g_nit].kind=kind; g_it[g_nit].k=k; g_it[g_nit].v=v; g_it[g_nit].ck=ck; g_it[g_nit].cv=cv;
   g_it[g_nit].tip=tip; g_it[g_nit].click=click;
   g_nit++;
}

void KV(string key,string val,color vc,string tip=""){ Add(0,key,val,C_MUTED,vc,tip); }
void Section(string title){ Add(1,title,"",C_ACC,C_ACC); }

void BuildItems()
{
   g_nit=0;
   ArrayResize(g_it,0,64);
   if(g_err!="")
   {
      Add(3,"NOTHING TO COMPARE YET","see below",C_VWARN,C_VWARN);
      Add(5,g_err,"",C_TXT,C_TXT);
      if(g_hint!="") Add(5,g_hint,"",C_MUTED,C_MUTED);
      Add(6,"Read-only tool: it never touches your orders.","",C_MUTED,C_MUTED);
      return;
   }
   //--- ket luan
   bool live=(Compare_Mode==TVL_LIVE_HISTORY);
   string vt; color vc;
   if(g_jac>=0.90 && g_retained!=EMPTY_VALUE && g_retained>=80)      { vc=C_VGOOD; vt=live ? "LIVE MATCHES BACKTEST" : "REPORTS MATCH"; }
   else if(g_jac>=0.70 && g_retained!=EMPTY_VALUE && g_retained>=50) { vc=C_VWARN; vt=live ? "PARTLY MATCHES - CHECK" : "REPORTS PARTLY MATCH - CHECK"; }
   else                                                             { vc=C_VBAD;  vt=live ? "LIVE DIFFERS FROM BACKTEST" : "REPORTS DIFFER"; }
   string vs=(g_m<20) ? "only "+IntegerToString(g_m)+" matched trades - treat as preliminary" :
                        IntegerToString(g_m)+" matched trades";
   Add(3,vt,vs,vc,vc);

   string fa=(g_fmtA=="MT4") ? "  [MT4]" : "";
   string fb=(g_fmtB=="MT4") ? "  [MT4]" : "";
   Add(2,"A: "+ShortName(Report_File)+(g_repEA!="" ? "  ("+g_repEA+")" : "")+fa,"",C_MA,C_MA,
       "A = the backtest"+(g_repServer!="" ? " ("+g_repServer+")" : "")+(g_repSymbol!="" ? ", symbol "+g_repSymbol : ""));
   Add(2,"B: "+g_sideB+fb,"",C_MB,C_MB,live ? "B = your account history (read-only)" : "B = the second report");
   Add(2,"Window: "+TimeToString(g_from,TIME_DATE|TIME_MINUTES)+"  ->  "+TimeToString(g_to,TIME_DATE|TIME_MINUTES),"",C_MUTED,C_MUTED,
       "Trades opened inside this window are compared (automatic overlap of both sides +- tolerance).");

   //--- khop lenh
   Section("TRADE MATCH");
   color jc=(g_jac>=0.9) ? C_GOOD : (g_jac>=0.7) ? C_WARN : C_BAD;
   KV("Trades  A / B",IntegerToString(g_tA)+"  /  "+IntegerToString(g_tB),C_TXT);
   KV("Matched (Jaccard)",IntegerToString(g_m)+"   ("+F1(100*g_jac,1)+"%)",jc,
      "Matched / (A + B - matched). Same direction, open time within "+IntegerToString(Match_Tolerance_Sec)+" s.");
   KV("Missed on B (A only)",IntegerToString(g_missed)+"   "+UV(g_missedPts),(g_missedPts>0) ? C_BAD : C_TXT,
      "Trades the backtest took but B did not. Positive = profit B did not get.");
   KV("Extra on B (B only)",IntegerToString(g_extra)+"   "+UV(g_extraPts),C_TXT,
      "Trades on B that the backtest never took (manual trades, other EAs, restarts).");

   //--- thuc thi
   Section("EXECUTION  (matched trades, average)");
   KV("Entry slippage",UV(g_slipIn,1),(g_slipIn>0) ? C_BAD : C_GOOD,"Positive = B entered at a worse price than A.");
   KV("Exit slippage",UV(g_slipOut,1),(g_slipOut>0) ? C_BAD : C_GOOD,"Positive = B exited at a worse price than A.");
   KV("Entry delay",Sgn(g_delay,0)+" s",C_TXT,"B open time minus A open time.");
   KV("Exit reason differs",IntegerToString(g_reasonMis)+" of "+IntegerToString(g_m),(g_reasonMis>0) ? C_WARN : C_TXT,
      "One side hit SL / TP, the other closed differently.");

   //--- ket qua
   Section("RESULT  (price distance, lot-independent)");
   KV("Matched: A  ->  B",UV(g_ptsA)+"  ->  "+UV(g_ptsB),C_TXT,"Sum of direction x (exit - entry) on matched trades.");
   string rt=(g_retained==EMPTY_VALUE) ? "n/a" : F1(g_retained,0)+"%";
   color rc=(g_retained==EMPTY_VALUE) ? C_MUTED : (g_retained>=80) ? C_GOOD : (g_retained>=50) ? C_WARN : C_BAD;
   KV("Edge retained on B",rt,rc,"B points / A points on matched trades (only when A > 0).");
   KV("All trades: A  ->  B",UV(g_allPtsA)+"  ->  "+UV(g_allPtsB),C_TXT,"Every trade in the window, matched or not.");
   string ca=(g_fmtA=="MT4") ? "n/a" : Thou(g_costA,2);
   string cb=(g_fmtB=="MT4") ? "n/a" : Thou(g_costB,2);
   string tipC="Commission + swap of every trade in the window, in "+Cur()+". About "+
               (g_fmtA=="MT4" ? "n/a" : UV(g_costPtsA))+" (A) and "+(g_fmtB=="MT4" ? "n/a" : UV(g_costPtsB))+
               " (B) per 1.00 lot. MT4 tester reports have no commission column.";
   KV("Commission + swap  A / B",ca+"  /  "+cb+" "+Cur(),C_TXT,tipC);

   //--- top 5
   if(g_nWorst>0)
   {
      Section("LARGEST GAPS  (B minus A)");
      for(int i=0;i<g_nWorst;i++)
      {
         int ai=g_worst[i];
         int bi=A[ai].match;
         string k=TimeToString(A[ai].tOpen,TIME_DATE|TIME_MINUTES)+(A[ai].dir>0 ? "  BUY" : "  SELL");
         string tip="A "+A[ai].reason+" "+UV(CapturedPts(A[ai]))+"  |  B "+B[bi].reason+" "+UV(CapturedPts(B[bi]))+
                    ". Click to show it on the chart.";
         Add(4,k,UV(WorstD[i]),C_MUTED,(WorstD[i]<0) ? C_BAD : C_TXT,tip,i);
      }
   }
   Add(6,(g_status!="") ? g_status : "Read-only. Hover a row for details, click a gap row to see it.","",C_MUTED,C_MUTED);
}

//--- toa do trong bang (dx, dy tinh tu goc tren-trai cua bang) -> khoang cach tu goc chart da chon
//    (dung goc that cua MT5: goc phai / duoi tu tranh thang gia, khong can biet kich thuoc chart)
int g_pW=330, g_pH=100;
bool PRight()  { return(Panel_Corner==CORNER_RIGHT_UPPER || Panel_Corner==CORNER_RIGHT_LOWER); }
bool PBottom() { return(Panel_Corner==CORNER_LEFT_LOWER  || Panel_Corner==CORNER_RIGHT_LOWER); }
int  XD(int dx){ return(PRight()  ? Panel_X+g_pW-dx : Panel_X+dx); }
int  YD(int dy){ return(PBottom() ? Panel_Y+g_pH-dy : Panel_Y+dy); }

void ObjRect(string nm,int x,int y,int w,int h,color bg,color border,string tip="")
{
   string n=PFX+"P_"+nm;
   ObjectCreate(0,n,OBJ_RECTANGLE_LABEL,0,0,0);
   ObjectSetInteger(0,n,OBJPROP_CORNER,Panel_Corner);
   ObjectSetInteger(0,n,OBJPROP_XDISTANCE,XD(x));
   ObjectSetInteger(0,n,OBJPROP_YDISTANCE,YD(y));
   ObjectSetInteger(0,n,OBJPROP_XSIZE,w);
   ObjectSetInteger(0,n,OBJPROP_YSIZE,h);
   ObjectSetInteger(0,n,OBJPROP_BGCOLOR,bg);
   ObjectSetInteger(0,n,OBJPROP_BORDER_TYPE,BORDER_FLAT);
   ObjectSetInteger(0,n,OBJPROP_COLOR,border);
   ObjectSetInteger(0,n,OBJPROP_BACK,false);
   ObjectSetInteger(0,n,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(0,n,OBJPROP_HIDDEN,true);
   ObjectSetString(0,n,OBJPROP_TOOLTIP,(tip=="") ? "\n" : tip);
}

void ObjText(string nm,int x,int y,string txt,color c,int size,bool bold,bool right,string tip="")
{
   string n=PFX+"P_"+nm;
   ObjectCreate(0,n,OBJ_LABEL,0,0,0);
   ObjectSetInteger(0,n,OBJPROP_CORNER,Panel_Corner);
   ObjectSetInteger(0,n,OBJPROP_ANCHOR,right ? ANCHOR_RIGHT_UPPER : ANCHOR_LEFT_UPPER);
   ObjectSetInteger(0,n,OBJPROP_XDISTANCE,XD(x));
   ObjectSetInteger(0,n,OBJPROP_YDISTANCE,YD(y));
   ObjectSetString(0,n,OBJPROP_TEXT,(txt=="") ? " " : txt);
   ObjectSetString(0,n,OBJPROP_FONT,bold ? "Segoe UI Semibold" : "Segoe UI");
   ObjectSetInteger(0,n,OBJPROP_FONTSIZE,size);
   ObjectSetInteger(0,n,OBJPROP_COLOR,c);
   ObjectSetInteger(0,n,OBJPROP_BACK,false);
   ObjectSetInteger(0,n,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(0,n,OBJPROP_HIDDEN,true);
   ObjectSetString(0,n,OBJPROP_TOOLTIP,(tip=="") ? "\n" : tip);
}

void ObjButton(string nm,int x,int y,int w,int h,string txt,color tc,string tip)
{
   string n=PFX+"P_B_"+nm;
   ObjectCreate(0,n,OBJ_BUTTON,0,0,0);
   ObjectSetInteger(0,n,OBJPROP_CORNER,Panel_Corner);
   ObjectSetInteger(0,n,OBJPROP_XDISTANCE,XD(x));
   ObjectSetInteger(0,n,OBJPROP_YDISTANCE,YD(y));
   ObjectSetInteger(0,n,OBJPROP_XSIZE,w);
   ObjectSetInteger(0,n,OBJPROP_YSIZE,h);
   ObjectSetString(0,n,OBJPROP_TEXT,txt);
   ObjectSetString(0,n,OBJPROP_FONT,"Segoe UI");
   ObjectSetInteger(0,n,OBJPROP_FONTSIZE,MathMax(7,FS()-1));
   ObjectSetInteger(0,n,OBJPROP_COLOR,tc);
   ObjectSetInteger(0,n,OBJPROP_BGCOLOR,C_BG);
   ObjectSetInteger(0,n,OBJPROP_BORDER_COLOR,C_LINE);
   ObjectSetInteger(0,n,OBJPROP_STATE,false);
   ObjectSetInteger(0,n,OBJPROP_BACK,false);
   ObjectSetInteger(0,n,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(0,n,OBJPROP_HIDDEN,true);
   ObjectSetString(0,n,OBJPROP_TOOLTIP,tip);
}

void DrawPanel()
{
   if(!CanDraw()) return;
   ObjectsDeleteAll(0,PFX+"P_");
   Theme();
   int fs=FS();
   int pad=12, lh=fs+9, hh=2*fs+16;
   //--- do rong: du cho dong dai nhat (gioi han 340..620 o co chu 9)
   int W=MathMax(330,(int)MathRound(fs*36.7));
   int Wmax=(int)MathRound(fs*69.0);
   BuildItems();
   for(int i=0;i<g_nit;i++)
   {
      if(g_it[i].kind==0 || g_it[i].kind==4)
      {
         int ks=(g_it[i].kind==4) ? fs-1 : fs;
         int need=pad+TW(g_it[i].k,ks,false)+18+TW(g_it[i].v,ks,true)+pad;
         if(need>W) W=MathMin(need,Wmax);
      }
   }
   //--- chieu cao
   int H=hh;
   if(!g_min)
   {
      H+=10;
      for(int i=0;i<g_nit;i++)
      {
         int kd=g_it[i].kind;
         if(kd==0) H+=lh;
         else if(kd==1) H+=6+fs+8+6;
         else if(kd==2) H+=fs+6;
         else if(kd==3) H+=2*fs+22+8;
         else if(kd==4) H+=fs+7;
         else if(kd==5)
         {
            string ln[]; int nl=Wrap(g_it[i].k,fs,W-2*pad,ln);
            H+=nl*(fs+8)+6;
         }
         else if(kd==6) H+=10+fs+8;
      }
   }
   //--- goc: moi object dat theo goc da chon (XD / YD), toa do duoi day tinh tu goc tren-trai cua bang
   g_pW=W; g_pH=H;
   int x0=0, y0=0;
   string tipFold="Click to fold / unfold the panel";

   //--- khung + tieu de
   ObjRect("bg",x0,y0,W,H,C_BG,C_LINE,g_min ? tipFold : "");
   ObjRect("hd",x0,y0,W,hh,C_HEAD,C_LINE,tipFold);
   string title="TESTER  vs  LIVE";
   int ty=y0+(hh-(int)MathRound(fs*1.55))/2;
   ObjText("title",x0+pad,ty,title,C_TXT,fs+1,true,false,tipFold);
   //--- nut (phai -> trai)
   int bh=2*fs+2, by=y0+(hh-bh)/2, bx=x0+W-8, gap=4;
   string bt[5], bn[5], btip[5];
   bn[0]="min";   bt[0]=g_min ? "+" : "-";  btip[0]="Fold / unfold the panel";
   bn[1]="go";    bt[1]="Go";               btip[1]="Scroll the chart to the last compared trade";
   bn[2]="marks"; bt[2]="Marks";            btip[2]=g_marks ? "Hide the trade marks on the chart" : "Show the trade marks on the chart";
   bn[3]="csv";   bt[3]="CSV";              btip[3]="Write "+FilesDir()+"\\TVL_matches.csv (one row per trade)";
   bn[4]="run";   bt[4]="Run";              btip[4]="Re-read the report(s)"+(Compare_Mode==TVL_LIVE_HISTORY ? " and the account history" : "");
   int titleEnd=x0+pad+TW(title,fs+1,true)+10;
   for(int i=0;i<5;i++)
   {
      if(g_min && (i==1 || i==3)) continue;      // thu gon: bo Go / CSV de con cho cho ty le khop
      int w=(i==0) ? bh : TW(bt[i],MathMax(7,fs-1),false)+14;
      bx-=w;
      if(bx<titleEnd) break;
      color tc=(i==2 && !g_marks) ? C_MUTED : C_TXT;
      if(i==1 && g_err!="") tc=C_MUTED;
      ObjButton(bn[i],bx,by,w,bh,bt[i],tc,btip[i]);
      bx-=gap;
   }
   if(g_min)
   {
      //--- gon: them tom tat ngay sau tieu de
      if(g_err=="")
      {
         color jc=(g_jac>=0.9) ? C_GOOD : (g_jac>=0.7) ? C_WARN : C_BAD;
         string sm=F1(100*g_jac,1)+"% match";
         if(titleEnd+TW(sm,fs,true)<bx) ObjText("fsum",titleEnd,ty+1,sm,jc,fs,true,false,"Match rate (Jaccard)");
      }
      ChartRedraw(0);
      return;
   }

   //--- noi dung
   int y=y0+hh+10;
   int nRow=0;
   for(int i=0;i<g_nit;i++)
   {
      int kd=g_it[i].kind;
      string id=IntegerToString(nRow++);
      if(kd==3)
      {
         int vh=2*fs+22;
         ObjRect("vd"+id,x0+pad,y,W-2*pad,vh,g_it[i].ck,g_it[i].ck);
         ObjText("vt"+id,x0+W/2,y+5,g_it[i].k,clrWhite,fs+1,true,false);
         ObjectSetInteger(0,PFX+"P_vt"+id,OBJPROP_ANCHOR,ANCHOR_UPPER);
         ObjText("vs"+id,x0+W/2,y+fs+11,Fit(g_it[i].v,fs-1,false,W-2*pad-12),clrWhite,MathMax(7,fs-1),false,false);
         ObjectSetInteger(0,PFX+"P_vs"+id,OBJPROP_ANCHOR,ANCHOR_UPPER);
         y+=vh+8;
      }
      else if(kd==2)
      {
         ObjText("ln"+id,x0+pad,y,Fit(g_it[i].k,MathMax(7,fs-1),false,W-2*pad),g_it[i].ck,MathMax(7,fs-1),false,false,g_it[i].tip);
         y+=fs+6;
      }
      else if(kd==1)
      {
         y+=6;
         ObjText("se"+id,x0+pad,y,g_it[i].k,C_ACC,MathMax(7,fs-1),true,false);
         y+=fs+8;
         ObjRect("sl"+id,x0+pad,y,W-2*pad,1,C_LINE,C_LINE);
         y+=6;
      }
      else if(kd==0)
      {
         int vw=TW(g_it[i].v,fs,true);
         string key=Fit(g_it[i].k,fs,false,MathMax(40,W-2*pad-vw-14));
         ObjText("k"+id,x0+pad,y,key,g_it[i].ck,fs,false,false,g_it[i].tip);
         ObjText("v"+id,x0+W-pad,y,g_it[i].v,g_it[i].cv,fs,true,true,g_it[i].tip);
         y+=lh;
      }
      else if(kd==4)
      {
         int s=MathMax(7,fs-1);
         ObjText("wk"+IntegerToString(g_it[i].click),x0+pad,y,g_it[i].k,g_it[i].ck,s,false,false,g_it[i].tip);
         ObjText("wv"+IntegerToString(g_it[i].click),x0+W-pad,y,g_it[i].v,g_it[i].cv,s,true,true,g_it[i].tip);
         y+=fs+7;
      }
      else if(kd==5)
      {
         string ln[]; int nl=Wrap(g_it[i].k,fs,W-2*pad,ln);
         for(int j=0;j<nl;j++){ ObjText("m"+id+"_"+IntegerToString(j),x0+pad,y,ln[j],g_it[i].ck,fs,false,false); y+=fs+8; }
         y+=6;
      }
      else if(kd==6)
      {
         y+=10;
         ObjText("ft"+id,x0+pad,y,Fit(g_it[i].k,MathMax(7,fs-1),false,W-2*pad),g_it[i].ck,MathMax(7,fs-1),false,false);
         y+=fs+8;
      }
   }
   ChartRedraw(0);
}

//+------------------------------------------------------------------+
//| Danh dau tren chart                                               |
//+------------------------------------------------------------------+
// ky hieu Wingdings dat GIUA dung (thoi gian, gia) - OBJ_ARROW chi neo tren / duoi
void Mark(string nm,datetime t,double p,int code,color c,int size,string tip)
{
   string n=PFX+"M"+nm;
   ObjectCreate(0,n,OBJ_TEXT,0,t,p);
   ObjectSetString(0,n,OBJPROP_TEXT,ShortToString((ushort)(0xF000+code)));   // Wingdings = vung ky hieu U+F0xx
   ObjectSetString(0,n,OBJPROP_FONT,"Wingdings");
   ObjectSetInteger(0,n,OBJPROP_FONTSIZE,size);
   ObjectSetInteger(0,n,OBJPROP_COLOR,c);
   ObjectSetInteger(0,n,OBJPROP_ANCHOR,ANCHOR_CENTER);
   ObjectSetInteger(0,n,OBJPROP_BACK,false);
   ObjectSetInteger(0,n,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(0,n,OBJPROP_HIDDEN,true);
   ObjectSetString(0,n,OBJPROP_TOOLTIP,tip);
}

void Link(string nm,datetime t1,double p1,datetime t2,double p2,color c,string tip)
{
   string n=PFX+"M"+nm;
   ObjectCreate(0,n,OBJ_TREND,0,t1,p1,t2,p2);
   ObjectSetInteger(0,n,OBJPROP_RAY_RIGHT,false);
   ObjectSetInteger(0,n,OBJPROP_RAY_LEFT,false);
   ObjectSetInteger(0,n,OBJPROP_STYLE,STYLE_DOT);
   ObjectSetInteger(0,n,OBJPROP_COLOR,c);
   ObjectSetInteger(0,n,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(0,n,OBJPROP_HIDDEN,true);
   ObjectSetInteger(0,n,OBJPROP_BACK,false);
   ObjectSetString(0,n,OBJPROP_TOOLTIP,tip);
}

string TipTrade(string side,const TvlTrade &t)
{
   return(side+" #"+IntegerToString(t.ticket)+(t.dir>0 ? " BUY " : " SELL ")+DoubleToString(t.lots,2)+
          "\nopen "+TimeToString(t.tOpen,TIME_DATE|TIME_SECONDS)+" @ "+DoubleToString(t.pOpen,g_digits)+
          "\nclose "+TimeToString(t.tClose,TIME_DATE|TIME_SECONDS)+" @ "+DoubleToString(t.pClose,g_digits)+" ("+t.reason+")"+
          "\n"+UV(CapturedPts(t)));
}

void DrawMarks()
{
   if(!CanDraw()) return;
   ObjectsDeleteAll(0,PFX+"M");
   if(!g_marks || g_err!="") { ChartRedraw(0); return; }
   Theme();
   int drawn=0;
   string sideB=(Compare_Mode==TVL_LIVE_HISTORY) ? "B (live)" : "B (report 2)";
   // A = vong xanh + duong vao->ra cham xanh; B = cham cam + duong cam; lo = X do; thua = X tim
   for(int i=nA-1;i>=0 && drawn<Max_Marks;i--)
   {
      if(!InWin(A[i].tOpen)) continue;
      string id=IntegerToString(i);
      string ta=TipTrade("A (tester)",A[i]);
      if(A[i].match>=0)
      {
         int k=A[i].match;
         string tb=TipTrade(sideB,B[k])+"\nentry slip "+UV(A[i].dir*(B[k].pOpen-A[i].pOpen)/g_point,1)+
                   ", delay "+IntegerToString((long)(B[k].tOpen-A[i].tOpen))+" s";
         Link("pa"+id,A[i].tOpen,A[i].pOpen,A[i].tClose,A[i].pClose,C_MA,ta);
         Link("pb"+id,B[k].tOpen,B[k].pOpen,B[k].tClose,B[k].pClose,C_MB,tb);
         Mark("a"+id,A[i].tOpen,A[i].pOpen,161,C_MA,16,ta);
         Mark("b"+id,B[k].tOpen,B[k].pOpen,108,C_MB,8,tb);
      }
      else
      {
         string tm="MISSED on B\n"+ta;
         Link("px"+id,A[i].tOpen,A[i].pOpen,A[i].tClose,A[i].pClose,C_MX,tm);
         Mark("x"+id,A[i].tOpen,A[i].pOpen,251,C_MX,16,tm);
      }
      drawn++;
   }
   for(int j=nB-1;j>=0 && drawn<Max_Marks;j--)
   {
      if(!InWin(B[j].tOpen) || B[j].match>=0) continue;
      string id=IntegerToString(j);
      string te="EXTRA on B (not in the backtest)\n"+TipTrade(sideB,B[j]);
      Link("pe"+id,B[j].tOpen,B[j].pOpen,B[j].tClose,B[j].pClose,C_ME,te);
      Mark("e"+id,B[j].tOpen,B[j].pOpen,251,C_ME,16,te);
      drawn++;
   }
   ChartRedraw(0);
}

// cuon chart toi thoi diem t (giua man hinh)
void GoTo(datetime t)
{
   if(t<=0) return;
   int sh=iBarShift(_Symbol,_Period,t,false);
   if(sh<0) return;
   ChartSetInteger(0,CHART_AUTOSCROLL,false);
   int vis=(int)ChartGetInteger(0,CHART_VISIBLE_BARS);
   int target=sh-vis/2;
   if(target<0) target=0;
   ChartNavigate(0,CHART_END,-target);
   ChartRedraw(0);
}

datetime LastTradeTime()
{
   datetime t=0;
   for(int i=nA-1;i>=0;i--) if(InWin(A[i].tOpen)){ t=A[i].tOpen; break; }
   for(int j=nB-1;j>=0;j--) if(InWin(B[j].tOpen)){ if(B[j].tOpen>t) t=B[j].tOpen; break; }
   return(t);
}

//+------------------------------------------------------------------+
void RunAll()
{
   g_ran=true;
   Compute();
   if(Compare_Mode==TVL_LIVE_HISTORY && g_histCount<0)
   {
      if(HistorySelect(0,TimeCurrent()+86400)) g_histCount=HistoryDealsTotal();
   }
   if(g_histCount<0) g_histCount=0;
   PrintSummary();
   DrawMarks();       // dau lenh truoc -> bang ve sau, nam tren cung
   DrawPanel();
}

int OnInit()
{
   if(Match_Tolerance_Sec<0 || Match_Tolerance_Sec>86400)
   {
      Print("TesterVsLive: Match_Tolerance_Sec must be between 0 and 86400 seconds.");
      return(INIT_PARAMETERS_INCORRECT);
   }
   if(Max_Marks<0)
   {
      Print("TesterVsLive: Max_Marks must be 0 or more.");
      return(INIT_PARAMETERS_INCORRECT);
   }
   if(Font_Size<6 || Font_Size>24)
   {
      Print("TesterVsLive: Font_Size must be between 6 and 24.");
      return(INIT_PARAMETERS_INCORRECT);
   }
   if(Magic_Filter<-1)
   {
      Print("TesterVsLive: Magic_Filter must be -1 (all trades) or a magic number.");
      return(INIT_PARAMETERS_INCORRECT);
   }
   if(From_Time>0 && To_Time>0 && To_Time<From_Time)
   {
      Print("TesterVsLive: To_Time must be later than From_Time.");
      return(INIT_PARAMETERS_INCORRECT);
   }
   g_marks=Draw_Marks;
   g_min=(GlobalVariableCheck(GvName()) && GlobalVariableGet(GvName())>0.5);
   g_histCount=-1;
   g_ran=false;
   IndicatorSetString(INDICATOR_SHORTNAME,"TesterVsLive");
   EventSetTimer(1);        // chay lan dau sau khi chart san sang
   return(INIT_SUCCEEDED);
}

void OnDeinit(const int reason)
{
   EventKillTimer();
   ObjectsDeleteAll(0,PFX);
   if(reason==REASON_REMOVE && GlobalVariableCheck(GvName())) GlobalVariableDel(GvName());
   ChartRedraw(0);
}

void OnTimer()
{
   EventKillTimer();
   if(!g_ran) RunAll();
}

int OnCalculate(const int rates_total,const int prev_calculated,const datetime &time[],
                const double &open[],const double &high[],const double &low[],const double &close[],
                const long &tick_volume[],const long &volume[],const int &spread[])
{
   // Strategy Tester: chay lan dau ngay tai day
   if(!g_ran && MQLInfoInteger(MQL_TESTER)) RunAll();
   // tu chay lai khi co deal moi trong lich su: live kiem toi da 1 lan / 3 giay, tester kiem 1 lan / nen moi
   if(g_ran && Compare_Mode==TVL_LIVE_HISTORY && rates_total>0)
   {
      bool check=false;
      if(MQLInfoInteger(MQL_TESTER))
      {
         if(time[rates_total-1]!=g_lastBarChk) { g_lastBarChk=time[rates_total-1]; check=true; }
      }
      else
      {
         ulong now=GetTickCount64();
         if(now-g_lastHistCheck>=3000) { g_lastHistCheck=now; check=true; }
      }
      if(check && HistorySelect(0,TimeCurrent()+86400) && HistoryDealsTotal()!=g_histCount) RunAll();
   }
   return(rates_total);
}

void OnChartEvent(const int id,const long &lparam,const double &dparam,const string &sparam)
{
   if(id==CHARTEVENT_OBJECT_CLICK && StringFind(sparam,PFX+"P_")==0)
   {
      string nm=StringSubstr(sparam,StringLen(PFX+"P_"));
      if(StringFind(nm,"B_")==0)
      {
         string b=StringSubstr(nm,2);
         ObjectSetInteger(0,sparam,OBJPROP_STATE,false);
         if(b=="run") { g_status=""; RunAll(); }
         else if(b=="csv")
         {
            if(g_err=="") g_status=WriteCsv() ? "Saved "+FilesDir()+"\\TVL_matches.csv" : "Could not write TVL_matches.csv (file open in Excel?)";
            else          g_status="";
            DrawPanel();
         }
         else if(b=="marks") { g_marks=!g_marks; DrawMarks(); DrawPanel(); }
         else if(b=="go")    { if(g_err=="") GoTo(LastTradeTime()); }
         else if(b=="min")   { g_min=!g_min; GlobalVariableSet(GvName(),g_min ? 1.0 : 0.0); DrawPanel(); }
         return;
      }
      if(nm=="hd" || nm=="title" || (g_min && nm=="bg") || nm=="fsum")
      {
         g_min=!g_min;
         GlobalVariableSet(GvName(),g_min ? 1.0 : 0.0);
         DrawPanel();
         return;
      }
      if(StringFind(nm,"wk")==0 || StringFind(nm,"wv")==0)
      {
         int i=(int)StringToInteger(StringSubstr(nm,2));
         if(i>=0 && i<g_nWorst && g_err=="") GoTo(A[g_worst[i]].tOpen);
         return;
      }
   }
   else if(id==CHARTEVENT_CHART_CHANGE)
   {
      // ve lai khi doi mau nen chart (goc phai / duoi do MT5 tu giu)
      color bg=(color)ChartGetInteger(0,CHART_COLOR_BACKGROUND);
      if(bg!=g_chartBg) { DrawMarks(); DrawPanel(); }
   }
}
//+------------------------------------------------------------------+
