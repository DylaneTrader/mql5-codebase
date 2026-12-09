// MATRIX LAB - Session Analyzer Lite v3.21 RC4
// Read-only account history dashboard. No trading operations.
#property copyright "MATRIX LAB"
#property version "3.21"
#property strict
#property description "Analyze completed position lifecycles by entry hour. No trading."
input int LookbackDays=90;
int activeLookback=90;
input string SymbolFilter=""; // empty = all symbols
input long MagicFilter=-1;     // -1 = all magic numbers (deal-level)
input bool DarkTheme=true;
input int RefreshSeconds=120;
input bool ExportCSVOnStart=false;
input int MinHourSamples=5; // minimum completed positions for best/worst hour
input int ValidationMinSamples=10; // per hour, per chronological split
input int AsiaStart=0; // broker server time, not automatic DST
input int LondonStart=8;
input int NewYorkStart=13;
input int WalkForwardFolds=3; // expanding training, non-overlapping validation
input int RiskMinPositions=20;
input int MonteCarloRuns=500;
input int MonteCarloSeed=2026;
input double RealizedDrawdownAlert=0; // account currency; 0 disables
input int LiveRefreshSeconds=2; // live page refresh, independent of history scan
input double UIFontScale=1.0; // adjust text only, 0.7 to 1.3
input int LiveFrameMs=250; // lightweight live refresh
input bool DraggablePanel=true;
input bool AutoWeekend=true; // hide empty weekend rows in valid history
bool autoWeekendActive=true;
input bool ReducedMotion=false; // disable live value highlights
bool minimized=false;
string hoverButton="";
color hoverOriginal=clrNONE;
int panelX=8,panelY=20,dragX=0,dragY=0;
bool dragging=false,oldMouseEvents=false,oldScroll=true,dragScroll=true;
bool dragScrollLocked=false,dragMouseDown=false;
void LockPanelScroll() {if(dragScrollLocked)return;dragScroll=(bool)ChartGetInteger(0,CHART_MOUSE_SCROLL);ChartSetInteger(0,CHART_MOUSE_SCROLL,false);dragScrollLocked=true;}
//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
void UnlockPanelScroll() {if(!dragScrollLocked)return;ChartSetInteger(0,CHART_MOUSE_SCROLL,dragScroll);dragScrollLocked=false;}
struct DragItem {string name; int x; int y; long periods;};
DragItem dragItems[];
int dragOriginX=0,dragOriginY=0,dragWidth=0;
int dragChartW=0,dragChartH=0,dragPaintX=0,dragPaintY=0;
long lastChartW=-1,lastChartH=-1;

ulong lastLiveDraw=0,lastDragDraw=0;
string livePrevious[6];
ulong liveFlashUntil[6];
ulong scanMillis=0;
int scanDeals=0, scanTradeDeals=0, scanOutside=0;
color HeatTone(double value,double scale)
  {
   double t=MathSqrt(MathMin(1.0,MathAbs(value)/MathMax(scale,0.000001)));
   int r,g,b;
   if(dark)
     {
      if(value>0)
        {
         r=(int)(28-13*t);
         g=(int)(73+124*t);
         b=(int)(65+35*t);
        }
      else
        {
         r=(int)(84+144*t);
         g=(int)(43+25*t);
         b=(int)(57+22*t);
        }
     }
   else
     {
      if(value>0)
        {
         r=(int)(226-151*t);
         g=(int)(244-61*t);
         b=(int)(235-115*t);
        }
      else
        {
         r=(int)(252-26*t);
         g=(int)(232-127*t);
         b=(int)(234-115*t);
        }
     }
   return (color)(r|(g<<8)|(b<<16));
  }

int lastPage=-1;
bool rebuildPage=true;
bool botPage=false;
bool diagnosticsPage=false;
bool helpPage=false;
bool lastConnected=false;
int botOffset=0;
long activeMagic=-1;
bool centerProfitSort=false;
string centerSearch="";
input string BotAliases=""; // Example: 10001=Momentum;10002=Candle Box
struct BotCenterRow {long magic; int closed; int opened; double net; double floating; int wins; double gains; double losses; double dd; bool ddKnown;};
BotCenterRow centerRows[];
struct BotAlias {long magic; string name;};
BotAlias aliases[];
string aliasStatus="";
bool simulation=false,mcReady=false,alertLatched=false,livePage=false;
ulong lastHistoryScan=0;
double observedEquityPeak=0;
bool equityObserved=false;
double mcPaths[2][6][25];
double mcBaseDD[],mcFilteredDD[],mcBaseNet[],mcFilteredNet[];
int mcBaseN=0,mcFilteredN=0,mcHorizon=0;
input bool EqualMonteCarloHorizon=true; // compare identical numbers of resampled groups
string mcMessage="";
uint mcState=1;

struct PositionLife { ulong id; string symbol; long magic; datetime opened; datetime closed; double volume; double net; bool started; bool invalid; bool mixed; int direction; };
PositionLife lives[];
struct ClosedRecord { datetime opened; datetime closed; double net; int hour; long magic; string symbol; };
ClosedRecord records[];
struct RiskStats { double net; double peak; double dd; int streak; int maxStreak; int count; };
struct MonthStats { int key; double net; int count; };
MonthStats months[];
bool analytics=false;
bool intelligence=false;
bool research=false;
struct FoldResult { datetime start; datetime finish; int count; int kept; int hours; int supported; double base; double filtered; };
FoldResult folds[];
struct RiskBot { long magic; int count; double net; double peak; double dd; };
RiskBot riskBots[];
int eligibleFolds=0,positiveFolds=0;



int skipped=0, incomplete=0;
double earlyNet=0,lateNet=0;
int earlyCount=0,lateCount=0;


string P="MXSA31_";
bool dark;
bool excluded[24];
color panel,accent;
struct Bucket { double net; double gain; double loss; int exits; int wins; int losses; int flat; int deals; };
Bucket cells[7][24], hours[24], matrixCohortTotals, sessions[3];
struct BotStats { long magic; double net; double gains; double losses; int count; int wins; };
BotStats bots[];
Bucket train[24], validation[24], exitHours[24];
bool candidate[24];
color bg,fg,muted,neutral,pos,neg;
datetime fromTime,toTime;
string status="";
bool valid=false;
void Add(Bucket &b,double net,bool exitDeal)
  {
   b.net+=net;
   b.deals++;
   if(exitDeal)
     {
      b.exits++;
      if(net>0.0000001)
        {
         b.wins++;
         b.gain+=net;
        }
      else
         if(net< -0.0000001)
           {
            b.losses++;
            b.loss-=net;
           }
         else
            b.flat++;
     }
  }
//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
string Money(double v) {return DoubleToString(v,2);}
// Display only: preserve machine-readable numeric CSV fields.
string DisplayMoney(double v)
  {
   if(MathAbs(v)<0.005)
      v=0;
   string raw=DoubleToString(MathAbs(v),2),out="";
   int dot=StringFind(raw,".");
   if(dot<0)
      return Money(v);
   for(int i=0;i<dot;i++)
     {
      if(i>0&&(dot-i)%3==0)
         out+=",";
      out+=StringSubstr(raw,i,1);
     }
   return (v<0?"-":"")+out+StringSubstr(raw,dot);
  }
//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
string PF(Bucket &b) {if(b.loss>0)return DoubleToString(b.gain/b.loss,2);return b.gain>0?"INF":"N/A";}
//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
string Win(Bucket &b) {return b.exits>0?DoubleToString(100.0*b.wins/b.exits,1)+"%":"N/A";}
//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
string Day(int d) {string names[]= {"Sun","Mon","Tue","Wed","Thu","Fri","Sat"};return names[d];}
void Reset() {ZeroMemory(matrixCohortTotals);for(int d=0;d<7;d++)for(int h=0;h<24;h++)ZeroMemory(cells[d][h]);for(int h=0;h<24;h++)ZeroMemory(hours[h]);}
//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
int FindLife(ulong id)
  {
   int n=ArraySize(lives);
   for(int i=n-1;i>=0;i--)
      if(lives[i].id==id)
         return i;
   if(ArrayResize(lives,n+1,1024)!=n+1)
      return -1;
   lives[n].id=id;
   lives[n].symbol="";
   lives[n].magic=0;
   lives[n].opened=0;
   lives[n].closed=0;
   lives[n].volume=0;
   lives[n].net=0;
   lives[n].started=false;
   lives[n].invalid=false;
   lives[n].mixed=false;
   lives[n].direction=0;
   return n;
  }
int SessionIndex(int h) {if(h>=NewYorkStart||h<AsiaStart)return 2;if(h>=LondonStart)return 1;return 0;}
//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
bool SortRecords()
  {
   int n=ArraySize(records);
   ClosedRecord tmp[];
   if(ArrayResize(tmp,n)!=n)
      return false;
   for(int width=1;width<n;width*=2)
     {
      for(int left=0;left<n;left+=2*width)
        {
         int mid=(int)MathMin(left+width,n),right=(int)MathMin(left+2*width,n),a=left,b=mid;
         for(int k=left;k<right;k++)
           {
            if(a<mid&&(b>=right||records[a].closed<=records[b].closed))
              {
               tmp[k]=records[a];
               a++;
              }
            else
              {
               tmp[k]=records[b];
               b++;
              }
           }
        }
      for(int k=0;k<n;k++)
         records[k]=tmp[k];
     }
   return true;
  }
//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
void Risk(bool filtered,RiskStats &r)
  {
   ZeroMemory(r);
   int n=ArraySize(records),i=0;
   while(i<n)
     {
      datetime t=records[i].closed;
      double group=0;
      int used=0;
      while(i<n&&records[i].closed==t)
        {
         if(!filtered||!excluded[records[i].hour])
           {
            double v=records[i].net;
            group+=v;
            used++;
           }
         i++;
        }
      if(used==0)
         continue;
      r.count+=used;
      r.net+=group;
      r.peak=MathMax(r.peak,r.net);
      r.dd=MathMax(r.dd,r.peak-r.net);
      if(group< -1e-8)
         r.streak++;
      else
         r.streak=0;
      r.maxStreak=(int)MathMax(r.maxStreak,r.streak);
     }
  }
//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
bool ScanCore()
  {
   Reset();
   scanDeals=0;
   scanTradeDeals=0;
   scanOutside=0;
   valid=false;
   mcReady=false;
   mcMessage="";
   ArrayResize(bots,0);
   ArrayResize(riskBots,0);
   ArrayResize(folds,0);
   for(int h=0;h<24;h++)
     {
      ZeroMemory(train[h]);
      ZeroMemory(validation[h]);
      ZeroMemory(exitHours[h]);
      candidate[h]=false;
     }
   ArrayResize(lives,0);
   ArrayResize(records,0);
   ArrayResize(months,0);
   skipped=0;
   incomplete=0;
   earlyNet=0;
   lateNet=0;
   earlyCount=0;
   lateCount=0;
   for(int j=0;j<3;j++)
      ZeroMemory(sessions[j]);
   toTime=TimeTradeServer();
   if(toTime<=0)
      toTime=TimeCurrent();
   if(toTime<=0)
     {
      status="Server time unavailable";
      return false;
     }
   long startSeconds=(long)toTime-(long)activeLookback*86400;
   fromTime=(datetime)(startSeconds<0 ? 0 : startSeconds);
// Select earlier entries too, otherwise closing costs and entry time may be missing.
   if(!TerminalInfoInteger(TERMINAL_CONNECTED)&&!MQLInfoInteger(MQL_TESTER))
     {
      status="Disconnected: history scan deferred";
      return false;
     }
   if(!HistorySelect(0,toTime))
     {
      status="HistorySelect failed: "+IntegerToString(GetLastError());
      return false;
     }
   int count=HistoryDealsTotal();
   scanDeals=count;
   for(int i=0;i<count;i++)
     {
      ulong t=HistoryDealGetTicket(i);
      if(t==0)
        {
         status="Unreadable history deal; scan rejected";
         return false;
        }
      ENUM_DEAL_TYPE type=(ENUM_DEAL_TYPE)HistoryDealGetInteger(t,DEAL_TYPE);
      if(type!=DEAL_TYPE_BUY && type!=DEAL_TYPE_SELL)
         continue;
      scanTradeDeals++;
      string sym=HistoryDealGetString(t,DEAL_SYMBOL);
      if(SymbolFilter!=""&&sym!=SymbolFilter)
         continue;
      ulong id=(ulong)HistoryDealGetInteger(t,DEAL_POSITION_ID);
      if(id==0)
         continue;
      int k=FindLife(id);
      if(k<0)
        {
         status="Allocation failed";
         return false;
        }
      ENUM_DEAL_ENTRY e=(ENUM_DEAL_ENTRY)HistoryDealGetInteger(t,DEAL_ENTRY);
      datetime dt=(datetime)HistoryDealGetInteger(t,DEAL_TIME);
      double vol=HistoryDealGetDouble(t,DEAL_VOLUME);
      long magic=HistoryDealGetInteger(t,DEAL_MAGIC);
      int dir=(type==DEAL_TYPE_BUY?1:-1);
      lives[k].net+=HistoryDealGetDouble(t,DEAL_PROFIT)+HistoryDealGetDouble(t,DEAL_COMMISSION)+HistoryDealGetDouble(t,DEAL_SWAP)+HistoryDealGetDouble(t,DEAL_FEE);
      if(e==DEAL_ENTRY_IN)
        {
         if(!lives[k].started)
           {
            lives[k].started=true;
            lives[k].opened=dt;
            lives[k].symbol=sym;
            lives[k].magic=magic;
            lives[k].direction=dir;
           }
         else
           {
            if(lives[k].volume<=1e-8||lives[k].direction!=dir)
               lives[k].invalid=true;
            if(lives[k].magic!=magic)
               lives[k].mixed=true;
           }
         lives[k].volume+=vol;
        }
      else
         if(e==DEAL_ENTRY_OUT||e==DEAL_ENTRY_OUT_BY)
           {
            if(!lives[k].started||lives[k].volume+1e-8<vol)
               lives[k].invalid=true;
            lives[k].volume-=vol;
            lives[k].closed=dt;
           }
         else
           {
            lives[k].invalid=true;  // netting reversals not safely attributable
            lives[k].closed=dt;
           }
     }
   datetime mid=fromTime+(toTime-fromTime)/2;
   for(int k=0;k<ArraySize(lives);k++)
     {
      if(!lives[k].started)
        {
         if(lives[k].closed>=fromTime&&lives[k].closed<=toTime)
            skipped++;
         continue;
        }
      if(lives[k].opened<fromTime||lives[k].opened>toTime)
        {
         scanOutside++;
         continue;
        }
      if(activeMagic>=0&&lives[k].magic!=activeMagic)
         continue;
      if(lives[k].invalid||lives[k].mixed)
        {
         skipped++;
         continue;
        }
      if(!lives[k].started||MathAbs(lives[k].volume)>1e-8||lives[k].closed<lives[k].opened)
        {
         incomplete++;
         continue;
        }
      MqlDateTime dt;
      if(!TimeToStruct(lives[k].opened,dt))
         continue;
      double net=lives[k].net;
      int r=ArraySize(records);
      if(ArrayResize(records,r+1,1024)!=r+1)
        {
         status="Record allocation failed";
         return false;
        }
      records[r].opened=lives[k].opened;
      records[r].closed=lives[k].closed;
      records[r].net=net;
      records[r].hour=dt.hour;
      records[r].magic=lives[k].magic;
      records[r].symbol=lives[k].symbol;
      int mk=dt.year*100+dt.mon, m=-1;
      for(int j=0;j<ArraySize(months);j++)
         if(months[j].key==mk)
           {
            m=j;
            break;
           }
      if(m<0)
        {
         m=ArraySize(months);
         if(ArrayResize(months,m+1,32)!=m+1)
           {
            status="Month allocation failed";
            return false;
           }
         months[m].key=mk;
         months[m].net=0;
         months[m].count=0;
        }
      months[m].net+=net;
      months[m].count++;

      Add(cells[dt.day_of_week][dt.hour],net,true);
      Add(hours[dt.hour],net,true);
      Add(matrixCohortTotals,net,true);
      Add(sessions[SessionIndex(dt.hour)],net,true);
      if(lives[k].opened<mid)
        {
         earlyNet+=net;
         earlyCount++;
        }
      else
        {
         lateNet+=net;
         lateCount++;
        }
     }
   if(!SortRecords())
     {
      status="Sort allocation failed";
      return false;
     }
   valid=true;
   BuildIntelligence();
   if(!valid)
     {
      status="Bot allocation failed";
      return false;
     }
   BuildResearch();
   status="Closed: "+IntegerToString(matrixCohortTotals.exits)+" | Incomplete: "+IntegerToString(incomplete)+" | Skipped: "+IntegerToString(skipped);
   return true;
  }
//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
bool Scan()
  {
   ulong started=GetTickCount64();
   bool ok=ScanCore();
   if(!ok)
      valid=false;
   scanMillis=GetTickCount64()-started;
   rebuildPage=true;
   return ok;
  }
// Discovery uses only positions completed before the split. Validation uses entries after it.
// Crossing positions are excluded from both subsets to avoid look-ahead leakage.
void BuildIntelligence()
  {
   ArrayResize(bots,0);
   for(int h=0;h<24;h++)
     {
      ZeroMemory(train[h]);
      ZeroMemory(validation[h]);
      ZeroMemory(exitHours[h]);
      candidate[h]=false;
     }
   datetime mid=fromTime+(toTime-fromTime)/2;
   for(int i=0;i<ArraySize(records);i++)
     {
      int h=records[i].hour;
      double v=records[i].net;
      if(records[i].closed<mid)
         Add(train[h],v,true);
      else
         if(records[i].opened>=mid)
            Add(validation[h],v,true);
      MqlDateTime dt;
      if(TimeToStruct(records[i].closed,dt))
         Add(exitHours[dt.hour],v,true);
      int b=-1;
      for(int j=0;j<ArraySize(bots);j++)
         if(bots[j].magic==records[i].magic)
           {
            b=j;
            break;
           }
      if(b<0)
        {
         b=ArraySize(bots);
         if(ArrayResize(bots,b+1,32)!=b+1)
           {
            valid=false;
            return;
           }
         ZeroMemory(bots[b]);
         bots[b].magic=records[i].magic;
        }
      bots[b].net+=v;
      bots[b].count++;
      if(v>1e-8)
        {
         bots[b].gains+=v;
         bots[b].wins++;
        }
      else
         if(v< -1e-8)
            bots[b].losses-=v;
     }
   for(int h=0;h<24;h++)
      candidate[h]=(train[h].exits>=ValidationMinSamples && train[h].net<0);
// Rank by realized net profit; no claim of risk-adjusted superiority.
   for(int i=0;i<ArraySize(bots);i++)
      for(int j=i+1;j<ArraySize(bots);j++)
         if(bots[j].net>bots[i].net)
           {
            BotStats t=bots[i];
            bots[i]=bots[j];
            bots[j]=t;
           }
  }
//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
int UIFont(int points)
  {
   int dpi=(int)TerminalInfoInteger(TERMINAL_SCREEN_DPI);
   if(dpi<72)
      dpi=96;
   double factor=0.90*96.0/dpi*MathMax(0.7,MathMin(1.3,UIFontScale));
   return (int)MathMax(4,MathRound(points*factor));
  }
//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
void Rect(string name,int x,int y,int w,int h,color c)
  {
   string n=P+name;
   if(ObjectFind(0,n)<0)
      ObjectCreate(0,n,OBJ_RECTANGLE_LABEL,0,0,0);
   ObjectSetInteger(0,n,OBJPROP_CORNER,CORNER_LEFT_UPPER);
   ObjectSetInteger(0,n,OBJPROP_XDISTANCE,x);
   ObjectSetInteger(0,n,OBJPROP_YDISTANCE,y);
   ObjectSetInteger(0,n,OBJPROP_XSIZE,w);
   ObjectSetInteger(0,n,OBJPROP_YSIZE,h);
   ObjectSetInteger(0,n,OBJPROP_BGCOLOR,c);
   ObjectSetInteger(0,n,OBJPROP_BORDER_TYPE,BORDER_FLAT);
   ObjectSetInteger(0,n,OBJPROP_COLOR,name=="bg"?(dark?C'49,76,104':C'170,190,211'):c);
   ObjectSetInteger(0,n,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(0,n,OBJPROP_HIDDEN,true);
  }
//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
void Label(string name,string s,int x,int y,int size,color c)
  {
   string n=P+name;
   if(ObjectFind(0,n)<0)
      ObjectCreate(0,n,OBJ_LABEL,0,0,0);
   ObjectSetInteger(0,n,OBJPROP_CORNER,CORNER_LEFT_UPPER);
   ObjectSetInteger(0,n,OBJPROP_ANCHOR,ANCHOR_LEFT_UPPER);
   ObjectSetInteger(0,n,OBJPROP_XDISTANCE,x);
   ObjectSetInteger(0,n,OBJPROP_YDISTANCE,y);
   ObjectSetInteger(0,n,OBJPROP_FONTSIZE,UIFont(size));
   ObjectSetInteger(0,n,OBJPROP_COLOR,c);
   ObjectSetString(0,n,OBJPROP_FONT,"Segoe UI");
   ObjectSetString(0,n,OBJPROP_TEXT,s);
   ObjectSetInteger(0,n,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(0,n,OBJPROP_HIDDEN,true);
  }
//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
void Button(string name,string s,int x,int y,int w)
  {
   string n=P+name;
   if(ObjectFind(0,n)<0)
      ObjectCreate(0,n,OBJ_BUTTON,0,0,0);
   ObjectSetInteger(0,n,OBJPROP_CORNER,CORNER_LEFT_UPPER);
   ObjectSetInteger(0,n,OBJPROP_XDISTANCE,x);
   ObjectSetInteger(0,n,OBJPROP_YDISTANCE,y);
   ObjectSetInteger(0,n,OBJPROP_XSIZE,w);
   ObjectSetInteger(0,n,OBJPROP_YSIZE,24);
   ObjectSetInteger(0,n,OBJPROP_BGCOLOR,panel);
   ObjectSetInteger(0,n,OBJPROP_COLOR,fg);
   ObjectSetInteger(0,n,OBJPROP_BORDER_COLOR,panel);
   ObjectSetInteger(0,n,OBJPROP_FONTSIZE,UIFont(8));
   ObjectSetString(0,n,OBJPROP_FONT,"Segoe UI");
   ObjectSetString(0,n,OBJPROP_TEXT,s);
   ObjectSetInteger(0,n,OBJPROP_HIDDEN,true);
   bool nav=(StringFind(name,"nav_")==0||name=="home"||name=="page"||name=="intel"||name=="livepage"||name=="botcenter"||name=="diagnostics"||name=="help");
   if(nav)
     {
      color tab=dark?C'23,52,82':C'223,235,249';
      ObjectSetInteger(0,n,OBJPROP_BGCOLOR,tab);
      ObjectSetInteger(0,n,OBJPROP_BORDER_COLOR,tab);
      ObjectSetInteger(0,n,OBJPROP_COLOR,dark?C'170,211,250':C'0,73,145');
     }
   if(name=="theme")
     {
      ObjectSetInteger(0,n,OBJPROP_FONTSIZE,UIFont(13));
      ObjectSetString(0,n,OBJPROP_FONT,"Segoe UI Symbol");
      ObjectSetString(0,n,OBJPROP_TOOLTIP,dark?"Switch to light theme":"Switch to dark theme");
     }
   if(n==hoverButton)
     {
      hoverOriginal=(color)ObjectGetInteger(0,n,OBJPROP_BGCOLOR);
      ObjectSetInteger(0,n,OBJPROP_BGCOLOR,dark?C'32,78,119':C'201,225,249');
     }
  }
//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
void Palette()
  {
   bg=dark?C'10,23,40':C'240,245,251';
   fg=dark?C'235,241,249':C'20,39,65';
   muted=dark?C'147,166,190':C'75,92,113';
   neutral=dark?C'47,62,82':C'211,221,232';
   pos=dark?C'25,158,106':C'0,122,76';
   neg=dark?C'212,83,85':C'189,48,53';
   panel=dark?C'17,39,64':C'255,255,255';
   accent=dark?C'47,150,245':C'0,91,179';
  }
//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
void Merge(Bucket &a,Bucket &b) {a.net+=b.net;a.gain+=b.gain;a.loss+=b.loss;a.exits+=b.exits;a.wins+=b.wins;a.losses+=b.losses;a.flat+=b.flat;a.deals+=b.deals;}
void Scenario(Bucket &out) {ZeroMemory(out);for(int h=0;h<24;h++)if(!excluded[h])Merge(out,hours[h]);}
//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
void KPI(string key,string title,string value,int x,int y,int w,color c)
  {
   color tile=panel;
   if(StringLen(key)==2 && StringSubstr(key,0,1)=="l")
     {
      int i=(int)StringToInteger(StringSubstr(key,1))-1;
      if(i>=0 && i<6)
        {
         ulong now=GetTickCount64();
         if(livePrevious[i]!="" && livePrevious[i]!=value)
            liveFlashUntil[i]=now+650;
         livePrevious[i]=value;
         if(!ReducedMotion && now<liveFlashUntil[i])
            tile=(c==neg)?(dark?C'75,35,45':C'255,225,225'):(dark?C'22,65,65':C'218,245,230');
        }
     }
// Bottom-anchor the value so its baseline never spills below the tile.
   Rect(key+"bg",x,y,w,50,tile);
   Label(key+"t",title,x+8,y+4,8,muted);
   if(StringSubstr(key,0,1)=="k" && w>=150)
     {
      string glyph=key=="k1"?"$":key=="k2"?"#":key=="k3"?"%":"PF";
      Label(key+"icon",glyph,x+w-8,y+4,9,accent);
      ObjectSetInteger(0,P+key+"icon",OBJPROP_ANCHOR,ANCHOR_RIGHT_UPPER);
     }
   int valueSize=24;
   double scale=MathMax(0.7,MathMin(1.3,UIFontScale));
   int chars=(int)MathMax(1,StringLen(value));
   int widthLimit=(int)MathFloor((w-16)/(chars*0.72*1.2*scale));
   int heightLimit=(int)MathFloor(27/(1.2*scale));
   valueSize=(int)MathMax(8,MathMin(valueSize,MathMin(widthLimit,heightLimit)));
   Label(key+"v",value,x+8,y+45,valueSize,c);
   ObjectSetInteger(0,P+key+"v",OBJPROP_ANCHOR,ANCHOR_LEFT_LOWER);
   ObjectSetString(0,P+key+"v",OBJPROP_FONT,"Segoe UI Semibold");
  }
//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
void DrawAnalytics(int x,int y,int w)
  {
   Rect("bg",x,y,w,508,bg);
   Rect("head",x,y,w,48,panel);
   Label("title","MATRIX SESSION ANALYZER",x+10,y+5,12,fg);
   Label("subtitle","V3.21 | CLOSED P/L RISK | "+AccountInfoString(ACCOUNT_CURRENCY),x+10,y+27,8,accent);
   Button("theme",dark?"☀":"☾",x+w-66,y+10,56);
   Button("page","Next",x+10,y+52,80);
   Button("refresh","Refresh",x+96,y+52,68);
   Button("csv","CSV",x+170,y+52,52);
   Button("home","Home",x+w-76,y+52,66);
   RiskStats a,b;
   Risk(false,a);
   Risk(true,b);
   int kw=(w-24)/4;
   KPI("r1","BASE P/L",valid?DisplayMoney(a.net):"N/A",x+8,y+84,kw-3,a.net>=0?pos:neg);
   KPI("r2","FILTERED P/L",valid?DisplayMoney(b.net):"N/A",x+8+kw,y+84,kw-3,b.net>=0?pos:neg);
   KPI("r3","BASE MAX DD",valid?DisplayMoney(a.dd):"N/A",x+8+kw*2,y+84,kw-3,neg);
   KPI("r4","FILTERED MAX DD",valid?DisplayMoney(b.dd):"N/A",x+8+kw*3,y+84,kw-3,neg);
   Label("curveTitle","CUMULATIVE CLOSED P/L | Blue: original | Green: filtered",x+10,y+145,8,accent);
   int gx=x+10,gy=y+166,gw=w-20,gh=125;
   Rect("curvebg",gx,gy,gw,gh,panel);
// Pixel columns sample cumulative P/L at evenly spaced close-time groups by record index.
   int n=ArraySize(records);
   double lo=0,hi=0,aa=0,bb=0;
   int i=0;
   while(i<n)
     {
      datetime t=records[i].closed;
      while(i<n&&records[i].closed==t)
        {
         aa+=records[i].net;
         if(!excluded[records[i].hour])
            bb+=records[i].net;
         i++;
        }
      lo=MathMin(lo,MathMin(aa,bb));
      hi=MathMax(hi,MathMax(aa,bb));
     }
   double span=MathMax(hi-lo,0.01);
   int zero=gy+gh-1-(int)((0-lo)/span*(gh-2));
   Rect("zero",gx,zero,gw,1,muted);
   int cols=(int)MathMin(100,gw/3);
   aa=0;
   bb=0;
   i=0;
   int prevA=zero,prevB=zero;
   for(int c=0;c<cols;c++)
     {
      int target=(int)MathCeil((double)(c+1)*n/cols);
      while(i<target&&i<n)
        {
         datetime t=records[i].closed;
         while(i<n&&records[i].closed==t)
           {
            aa+=records[i].net;
            if(!excluded[records[i].hour])
               bb+=records[i].net;
            i++;
           }
        }
      int xx=gx+c*(gw-2)/cols, ya=gy+gh-1-(int)((aa-lo)/span*(gh-2)),yb=gy+gh-1-(int)((bb-lo)/span*(gh-2));
      int ww=(int)MathMax(1,gw/cols);
      if(valid&&n>0)
        {
         Rect("ca"+IntegerToString(c),xx,(int)MathMin(ya,prevA),ww,(int)MathMax(2,MathAbs(ya-prevA)+1),accent);
         Rect("cb"+IntegerToString(c),xx,(int)MathMin(yb,prevB),ww,(int)MathMax(2,MathAbs(yb-prevB)+1),pos);
        }
      prevA=ya;
      prevB=yb;
     }
   Label("ddchange",a.dd>1e-8?"DD reduction: "+DoubleToString(100*(a.dd-b.dd)/a.dd,2)+"%":"DD reduction: N/A",x+w*2/3,y+299,8,b.dd<=a.dd?pos:neg);
   Label("risknote","Loss streak: "+IntegerToString(a.maxStreak)+" / "+IntegerToString(b.maxStreak)+" | Recovery: "+(a.dd>1e-8?DoubleToString(a.net/a.dd,2):"N/A")+" / "+(b.dd>1e-8?DoubleToString(b.net/b.dd,2):"N/A"),x+10,y+299,8,fg);
   int positive=0,negative=0,flat=0;
   for(int m=0;m<ArraySize(months);m++)
     {
      if(months[m].net>1e-8)
         positive++;
      else
         if(months[m].net< -1e-8)
            negative++;
         else
            flat++;
     }
   Label("monthTitle","MONTHLY STABILITY | Entry month | Active months only",x+10,y+322,9,accent);
   Label("monthCount",valid?"Positive: "+IntegerToString(positive)+" | Negative: "+IntegerToString(negative)+" | Flat: "+IntegerToString(flat):"N/A",x+10,y+343,9,fg);
   double monthFiltered[];
   int monthKept[];
   int mn=ArraySize(months);
   ArrayResize(monthFiltered,mn);
   ArrayResize(monthKept,mn);
   ArrayInitialize(monthFiltered,0);
   ArrayInitialize(monthKept,0);
   for(int k=0;k<ArraySize(records);k++)
     {
      if(excluded[records[k].hour])
         continue;
      MqlDateTime mt;
      TimeToStruct(records[k].opened,mt);
      int mk=mt.year*100+mt.mon;
      for(int m=0;m<mn;m++)
         if(months[m].key==mk)
           {
            monthFiltered[m]+=records[k].net;
            monthKept[m]++;
            break;
           }
     }
   Label("mhead1","Month",x+10,y+362,8,muted);
   Label("mhead2","Original P/L",x+w/5,y+362,8,muted);
   Label("mhead3","Filtered P/L",x+w/2,y+362,8,muted);
   Label("mhead4","Kept / All",x+4*w/5,y+362,8,muted);
   int last=999999;
   for(int row=0;row<5;row++)
     {
      int best=-1;
      for(int m=0;m<mn;m++)
         if(months[m].key<last&&(best<0||months[m].key>months[best].key))
            best=m;
      if(best<0)
         break;
      last=months[best].key;
      int yy=y+379+row*18;
      string k="mrow"+IntegerToString(row);
      Rect(k+"bg",x+8,yy-1,w-16,17,row%2==0?panel:bg);
      Label(k+"a",StringFormat("%04d-%02d",last/100,last%100),x+10,yy,8,fg);
      Label(k+"b",DisplayMoney(months[best].net),x+w/5,yy,8,months[best].net>=0?pos:neg);
      Label(k+"c",DisplayMoney(monthFiltered[best]),x+w/2,yy,8,monthFiltered[best]>=0?pos:neg);
      Label(k+"d",StringFormat("%d / %d",monthKept[best],months[best].count),x+4*w/5,yy,8,fg);
     }
   Label("limit","Closed P/L only, not floating equity | What-if is not a retest",x+10,y+483,7,muted);
  }
//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
void DrawIntelligence(int x,int y,int w)
  {
   Rect("bg",x,y,w,508,bg);
   Rect("head",x,y,w,48,panel);
   Label("title","MATRIX SESSION ANALYZER",x+10,y+5,12,fg);
   Label("subtitle","V3.21 | INTELLIGENCE | "+AccountInfoString(ACCOUNT_CURRENCY),x+10,y+27,8,accent);
   Button("theme",dark?"☀":"☾",x+w-66,y+10,56);
   Button("page","Research",x+10,y+52,80);
   Button("refresh","Refresh",x+96,y+52,68);
   Button("csv","CSV",x+170,y+52,52);
   Button("home","Home",x+w-76,y+52,66);
   if(!valid)
     {
      Label("unavailable",status,x+10,y+90,9,neg);
      return;
     }
   Bucket vb,vf;
   ZeroMemory(vb);
   ZeroMemory(vf);
   int selected=0,supported=0,agree=0;
   string list="";
   for(int h=0;h<24;h++)
     {
      Merge(vb,validation[h]);
      if(!candidate[h])
         Merge(vf,validation[h]);
      if(candidate[h])
        {
         selected++;
         list+=StringFormat("%02d ",h);
         if(validation[h].exits>=ValidationMinSamples)
           {
            supported++;
            if(validation[h].net<0)
               agree++;
           }
        }
     }
   Label("disc","DISCOVERY / VALIDATION | chronological split",x+10,y+85,9,accent);
   Label("cand","Candidate exclusions: "+(selected>0?list:"None"),x+10,y+104,8,fg);
   Label("support",StringFormat("Validation support: %d/%d hours | Negative again: %d",supported,selected,agree),x+10,y+121,8,fg);
   int kw=(w-24)/3;
   KPI("i1","VALIDATION BASE",DisplayMoney(vb.net),x+8,y+141,kw-3,fg);
   KPI("i2","VALIDATION FILTERED",DisplayMoney(vf.net),x+8+kw,y+141,kw-3,fg);
   KPI("i3","VALIDATION DELTA",DisplayMoney(vf.net-vb.net),x+8+2*kw,y+141,kw-3,vf.net>=vb.net?pos:neg);
   int trainN=0;
   for(int h=0;h<24;h++)
      trainN+=train[h].exits;
   string warning="No negative candidate hours with sufficient samples";
   if(trainN<ValidationMinSamples||vb.exits<ValidationMinSamples)
      warning="INSUFFICIENT DATA | discovery or validation sample too small";
   else
      if(selected>0)
        {
         if(supported<selected)
            warning="LOW SAMPLE | insufficient validation coverage";
         else
            if(vf.net<=vb.net)
               warning="WARNING | historical improvement not reproduced";
            else
               warning="Positive validation delta | further forward test required";
        }
   Label("warn",warning,x+10,y+199,8,warning=="Positive validation delta | further forward test required"?pos:muted);
   Label("samples",StringFormat("Discovery: %d | Validation: %d | Kept: %d",trainN,vb.exits,vf.exits),x+10,y+216,8,muted);
   Label("rank","MAGIC RANKING | realized net P/L (not risk adjusted)",x+10,y+240,9,accent);
   Label("rankhead","Magic / Net P/L / Positions / PF",x+10,y+258,8,muted);
   for(int i=0;i<(int)MathMin(5,ArraySize(bots));i++)
     {
      string pf=bots[i].losses>0?DoubleToString(bots[i].gains/bots[i].losses,2):(bots[i].gains>0?"INF":"N/A");
      Label("bot"+IntegerToString(i),IntegerToString(bots[i].magic)+"    /    "+DisplayMoney(bots[i].net)+"    /    "+IntegerToString(bots[i].count)+"    /    "+pf,x+10,y+276+i*19,9,bots[i].net>=0?pos:neg);
     }
   int en=-1,ex=-1;
   for(int h=0;h<24;h++)
     {
      if(hours[h].exits>=MinHourSamples&&(en<0||hours[h].net>hours[en].net))
         en=h;
      if(exitHours[h].exits>=MinHourSamples&&(ex<0||exitHours[h].net>exitHours[ex].net))
         ex=h;
     }
   Label("timing","ENTRY VS EXIT | same completed-position cohort",x+10,y+384,9,accent);
   Label("timingval","Best entry: "+(en<0?"N/A":StringFormat("%02d:00 (%s)",en,DisplayMoney(hours[en].net)))+" | Best exit: "+(ex<0?"N/A":StringFormat("%02d:00 (%s)",ex,DisplayMoney(exitHours[ex].net))),x+10,y+405,8,fg);
   Label("lim1","Candidate hours are research suggestions, never auto-applied.",x+10,y+443,8,muted);
   Label("lim2","Historical selection only | No trading | No floating equity",x+10,y+463,8,muted);
  }
// Research only: chronological expanding training; boundary-crossing positions omitted.
void BuildResearch()
  {
   ArrayResize(folds,WalkForwardFolds);
   ArrayResize(riskBots,0);
   eligibleFolds=0;
   positiveFolds=0;
   for(int f=0;f<WalkForwardFolds;f++)
     {
      ZeroMemory(folds[f]);
      datetime a=fromTime+(toTime-fromTime)*(f+1)/(WalkForwardFolds+1);
      datetime b=fromTime+(toTime-fromTime)*(f+2)/(WalkForwardFolds+1);
      folds[f].start=a;
      folds[f].finish=b;
      Bucket tr[24],va[24];
      bool cut[24];
      for(int h=0;h<24;h++)
        {
         ZeroMemory(tr[h]);
         ZeroMemory(va[h]);
         cut[h]=false;
        }
      for(int i=0;i<ArraySize(records);i++)
        {
         int h=records[i].hour;
         if(records[i].closed<a)
            Add(tr[h],records[i].net,true);
         else
            if(records[i].opened>=a && records[i].closed<b)
               Add(va[h],records[i].net,true);
        }
      for(int h=0;h<24;h++)
        {
         cut[h]=(tr[h].exits>=ValidationMinSamples && tr[h].net<0);
         folds[f].count+=va[h].exits;
         folds[f].base+=va[h].net;
         if(cut[h])
           {
            folds[f].hours++;
            if(va[h].exits>=ValidationMinSamples)
               folds[f].supported++;
           }
         else
           {
            folds[f].kept+=va[h].exits;
            folds[f].filtered+=va[h].net;
           }
        }
      if(folds[f].hours>0 && folds[f].supported==folds[f].hours && folds[f].kept>=RiskMinPositions)
        {
         eligibleFolds++;
         if(folds[f].filtered>folds[f].base)
            positiveFolds++;
        }
     }
// Aggregate simultaneous closes for each magic before computing realized P/L drawdown.
   for(int i=0;i<ArraySize(bots);i++)
     {
      RiskBot r;
      ZeroMemory(r);
      r.magic=bots[i].magic;
      int k=0,n=ArraySize(records);
      while(k<n)
        {
         datetime t=records[k].closed;
         double v=0;
         int used=0;
         while(k<n && records[k].closed==t)
           {
            if(records[k].magic==r.magic)
              {
               v+=records[k].net;
               used++;
              }
            k++;
           }
         if(used>0)
           {
            r.count+=used;
            r.net+=v;
            r.peak=MathMax(r.peak,r.net);
            r.dd=MathMax(r.dd,r.peak-r.net);
           }
        }
      int j=ArraySize(riskBots);
      if(ArrayResize(riskBots,j+1,32)==j+1)
         riskBots[j]=r;
     }
// Only sufficiently sampled profitable bots with nonzero drawdown qualify for ratio ranking.
   for(int i=0;i<ArraySize(riskBots);i++)
      for(int j=i+1;j<ArraySize(riskBots);j++)
         if(RiskRatio(riskBots[j])>RiskRatio(riskBots[i]))
           {
            RiskBot t=riskBots[i];
            riskBots[i]=riskBots[j];
            riskBots[j]=t;
           }
  }
double RiskRatio(RiskBot &r) {if(r.count<RiskMinPositions || r.net<=0 || r.dd<=1e-8)return -1;return r.net/r.dd;}
//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
void DrawResearch(int x,int y,int w)
  {
   Rect("bg",x,y,w,508,bg);
   Rect("head",x,y,w,48,panel);
   Label("title","MATRIX RESEARCH LAB",x+10,y+5,12,fg);
   Label("subtitle","V3.21 | WALK-FORWARD / REALIZED RISK",x+10,y+27,8,accent);
   Button("theme",dark?"☀":"☾",x+w-66,y+10,56);
   Button("page","Simulation",x+10,y+52,80);
   Button("refresh","Refresh",x+96,y+52,68);
   Button("csv","CSV",x+170,y+52,52);
   Button("home","Home",x+w-76,y+52,66);
   if(!valid)
     {
      Label("err",status,x+10,y+100,9,neg);
      return;
     }
   Label("wf","EXPANDING TRAINING | NON-OVERLAPPING TEST WINDOWS",x+10,y+85,8,accent);
   Label("score",eligibleFolds==0?"INSUFFICIENT VALIDATION DATA | No supported folds":StringFormat("Positive supported folds: %d / %d | Total folds: %d",positiveFolds,eligibleFolds,WalkForwardFolds),x+10,y+104,9,eligibleFolds==0?muted:fg);
   Label("cols","Test start | Base P/L | Filtered P/L | Kept / All | Hours supported",x+10,y+126,8,muted);
   for(int i=0;i<ArraySize(folds);i++)
     {
      string line=TimeToString(folds[i].start,TIME_DATE)+" | "+DisplayMoney(folds[i].base)+" | "+DisplayMoney(folds[i].filtered)+StringFormat(" | %d/%d | %d/%d",folds[i].kept,folds[i].count,folds[i].supported,folds[i].hours);
      bool ok=folds[i].hours>0 && folds[i].supported==folds[i].hours && folds[i].kept>=RiskMinPositions;
      Label("fold"+IntegerToString(i),line,x+10,y+145+i*19,8,!ok?muted:(folds[i].filtered>folds[i].base?pos:neg));
     }
   Label("rank","RISK-ADJUSTED RANKING | net / realized drawdown",x+10,y+255,9,accent);
   Label("rh","Magic | Net P/L | Drawdown | Positions | Ratio",x+10,y+275,8,muted);
   for(int i=0;i<(int)MathMin(5,ArraySize(riskBots));i++)
     {
      double ratio=RiskRatio(riskBots[i]);
      string rr=ratio<0?(riskBots[i].count<RiskMinPositions?"Low sample":"N/A"):DoubleToString(ratio,2);
      Label("rb"+IntegerToString(i),IntegerToString(riskBots[i].magic)+" | "+DisplayMoney(riskBots[i].net)+" | "+DisplayMoney(riskBots[i].dd)+" | "+IntegerToString(riskBots[i].count)+" | "+rr,x+10,y+295+i*20,9,ratio<0?muted:fg);
     }
   Label("note1","Ranking requires "+IntegerToString(RiskMinPositions)+" positions, profit and nonzero DD.",x+10,y+411,8,muted);
   Label("note2","No floating equity, capital normalization or strategy replay.",x+10,y+430,8,muted);
   Label("note3","Historical subset test only. No future performance guarantee.",x+10,y+449,8,muted);
  }

// Bootstrap completed close-time groups with replacement; fixed sample size.
// No equity forecast: ignores serial dependence and floating P/L.
uint NextRandom() {mcState^=(mcState<<13);mcState^=(mcState>>17);mcState^=(mcState<<5);return mcState;}
//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
void CollectGroups(bool filtered,double &out[])
  {
   ArrayResize(out,0);
   int n=ArraySize(records),i=0;
   while(i<n)
     {
      datetime t=records[i].closed;
      double v=0;
      int used=0;
      while(i<n&&records[i].closed==t)
        {
         if(!filtered||!excluded[records[i].hour])
           {
            v+=records[i].net;
            used++;
           }
         i++;
        }
      if(used>0)
        {
         int j=ArraySize(out);
         if(ArrayResize(out,j+1,1024)!=j+1)
           {
            ArrayResize(out,0);
            return;
           }
         out[j]=v;
        }
     }
  }
//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
bool Bootstrap(double &sample[],double &dds[],double &nets[],int scenario)
  {
   int n=ArraySize(sample);
   if(n<RiskMinPositions)
      return false;
   int draws=EqualMonteCarloHorizon?mcHorizon:n;
// Bound the work to keep the dashboard responsive on large histories.
   if((long)draws*MonteCarloRuns>10000000)
      return false;
   if(ArrayResize(dds,MonteCarloRuns)!=MonteCarloRuns||ArrayResize(nets,MonteCarloRuns)!=MonteCarloRuns)
      return false;
   mcState=(uint)MonteCarloSeed;
   if(mcState==0)
      mcState=1;
   for(int r=0;r<MonteCarloRuns;r++)
     {
      double net=0,peak=0,dd=0;
      int point=1;
      if(r<6)
         mcPaths[scenario][r][0]=0;
      for(int j=0;j<draws;j++)
        {
         int k=(int)(NextRandom()%(uint)n);
         net+=sample[k];
         peak=MathMax(peak,net);
         dd=MathMax(dd,peak-net);
         if(r<6)
            while(point<=24 && (long)(j+1)*24 >= (long)point*draws)
              {
               mcPaths[scenario][r][point]=net;
               point++;
              }
        }
      dds[r]=dd;
      nets[r]=net;
     }
   ArraySort(dds);
   ArraySort(nets);
   return true;
  }
//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
void RunSimulation()
  {
   mcReady=false;
   mcMessage="";
   if(!valid)
      return;
   double a[],b[];
   CollectGroups(false,a);
   CollectGroups(true,b);
   mcBaseN=ArraySize(a);
   mcFilteredN=ArraySize(b);
   mcHorizon=(int)MathMin(mcBaseN,mcFilteredN);
   if(mcBaseN<RiskMinPositions||mcFilteredN<RiskMinPositions)
     {
      mcMessage=StringFormat("INSUFFICIENT GROUPS | Base %d / Filtered %d | Need %d each",mcBaseN,mcFilteredN,RiskMinPositions);
      return;
     }
   if((long)(EqualMonteCarloHorizon?mcHorizon:mcBaseN)*MonteCarloRuns>10000000||(long)(EqualMonteCarloHorizon?mcHorizon:mcFilteredN)*MonteCarloRuns>10000000)
     {
      mcMessage="WORK LIMIT | Reduce runs or date range (10M draws per scenario).";
      return;
     }
   if(!Bootstrap(a,mcBaseDD,mcBaseNet,0)||!Bootstrap(b,mcFilteredDD,mcFilteredNet,1))
     {
      mcMessage="SIMULATION FAILED | Allocation or sample error.";
      return;
     }
   mcReady=true;
  }
double Quantile(double &a[],double q) {int n=ArraySize(a);if(n<1)return 0;double p=q*(n-1);int l=(int)MathFloor(p),h=(int)MathCeil(p);return a[l]+(a[h]-a[l])*(p-l);}
//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
void CheckPerformanceAlert()
  {
   if(!valid||RealizedDrawdownAlert<=0)
      return;
   RiskStats r;
   Risk(false,r);
   double current=r.peak-r.net;
   if(current>=RealizedDrawdownAlert)
     {
      if(!alertLatched)
        {
         Alert("MATRIX: realized drawdown ",Money(current)," ",AccountInfoString(ACCOUNT_CURRENCY));
         alertLatched=true;
        }
     }
   else
      alertLatched=false;
  }
//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
void DrawMCPaths(int x,int y,int w,int h)
  {
   double lo=0,hi=0;
   for(int a=0;a<2;a++)
      for(int r=0;r<6;r++)
         for(int j=0;j<=24;j++)
           {
            lo=MathMin(lo,mcPaths[a][r][j]);
            hi=MathMax(hi,mcPaths[a][r][j]);
           }
   double span=hi-lo;
   if(span<1e-8)
      span=1;
   Rect("mcplot",x,y,w,h,panel);
   for(int g=0;g<=3;g++)
     {
      int yy=y+(h-5)*g/3;
      double level=hi-span*g/3.0;
      Label("mcaxis"+IntegerToString(g),CenterMoney(level),x-70,yy,8,muted);
      Rect("mcgrid"+IntegerToString(g),x,yy,w,1,neutral);
     }

   int zero=y+(int)MathRound((hi/span)*(h-5));
   Rect("mczero",x,zero,w,1,muted);
// Connected step paths using native rectangles; no Canvas switching.
   bool same=true;
   for(int r=0;r<6;r++)
      for(int j=0;j<=24;j++)
         if(MathAbs(mcPaths[0][r][j]-mcPaths[1][r][j])>1e-8)
            same=false;
   int first=same?1:0;
   for(int a=first;a<2;a++)
      for(int r=0;r<6;r++)
         for(int j=1;j<=24;j++)
           {
            int px=x+2+(int)MathRound((w-7)*j/24.0),prevX=x+2+(int)MathRound((w-7)*(j-1)/24.0);
            int py=y+(int)MathRound((hi-mcPaths[a][r][j])*(h-5)/span),prevY=y+(int)MathRound((hi-mcPaths[a][r][j-1])*(h-5)/span);
            string k=StringFormat("mcseg_%d_%d_%d",a,r,j);
            color c=a==0?accent:pos;
            Rect(k+"h",prevX,prevY,(int)MathMax(1,px-prevX+1),1,c);
            Rect(k+"v",px,(int)MathMin(py,prevY),1,(int)MathMax(1,MathAbs(py-prevY)+1),c);
           }
   Label("mclabel",same?"6 overlapping paths | Original = filtered":"6 paths each | Blue: original | Green: filtered",x,y-16,8,muted);
  }
//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
void DrawSimulation(int x,int y,int w)
  {
   Rect("bg",x,y,w,508,bg);
   Rect("head",x,y,w,48,panel);
   Label("title","MATRIX MONTE CARLO",x+10,y+5,12,fg);
   Label("subtitle","V3.21 | HISTORICAL BOOTSTRAP | "+AccountInfoString(ACCOUNT_CURRENCY),x+10,y+27,8,accent);
   Button("theme",dark?"☀":"☾",x+w-66,y+10,56);
   Button("page","Overview",x+10,y+52,80);
   Button("refresh","Refresh",x+96,y+52,68);
   Button("csv","CSV",x+170,y+52,52);
   Button("home","Home",x+w-76,y+52,66);
   Button("simulate","Run MC",x+228,y+52,72);
   if(!valid)
     {
      Label("err",status,x+10,y+100,9,neg);
      return;
     }
   RiskStats a,b;
   Risk(false,a);
   Risk(true,b);
   int kw=(w-24)/3;
   KPI("mc1","REALIZED NET",DisplayMoney(a.net),x+8,y+83,kw-3,a.net>=0?pos:neg);
   KPI("mc2","CURRENT DD",DisplayMoney(a.peak-a.net),x+8+kw,y+83,kw-3,neg);
   KPI("mc3","MAX DD",DisplayMoney(a.dd),x+8+2*kw,y+83,kw-3,neg);
   Label("alert","Alert: "+(RealizedDrawdownAlert>0?DisplayMoney(RealizedDrawdownAlert):"Disabled"),x+10,y+141,8,muted);
   if(!mcReady)
     {
      Label("pending",mcMessage==""?"Click Run MC | Minimum groups: "+IntegerToString(RiskMinPositions):mcMessage,x+10,y+165,8,muted);
     }
   else
     {
      Label("samples",StringFormat("Runs: %d | Source groups: %d / %d",MonteCarloRuns,mcBaseN,mcFilteredN),x+10,y+160,9,fg);
      Label("horizon",EqualMonteCarloHorizon?"Equal draws per run: "+IntegerToString(mcHorizon):StringFormat("Native draws: %d / %d (different horizons)",mcBaseN,mcFilteredN),x+10,y+179,8,accent);
      string hdr[]= {"Scenario","DD P50","DD P95","Net P05","Net P50"};
      string bv[5];
      bv[0]="Original";
      bv[1]=DisplayMoney(Quantile(mcBaseDD,0.50));
      bv[2]=DisplayMoney(Quantile(mcBaseDD,0.95));
      bv[3]=DisplayMoney(Quantile(mcBaseNet,0.05));
      bv[4]=DisplayMoney(Quantile(mcBaseNet,0.50));
      string fv[5];
      fv[0]="Filtered";
      fv[1]=DisplayMoney(Quantile(mcFilteredDD,0.50));
      fv[2]=DisplayMoney(Quantile(mcFilteredDD,0.95));
      fv[3]=DisplayMoney(Quantile(mcFilteredNet,0.05));
      fv[4]=DisplayMoney(Quantile(mcFilteredNet,0.50));
      int cw=(w-110)/4;
      for(int c=0;c<5;c++)
        {
         int xx=c==0?x+12:x+98+(c-1)*cw;
         string k="mct"+IntegerToString(c);
         Label(k+"h",hdr[c],xx,y+201,8,muted);
         Label(k+"b",bv[c],xx,y+222,8,c==1||c==2?neg:fg);
         Label(k+"f",fv[c],xx,y+244,8,c==1||c==2?neg:fg);
        }
      double bp=Quantile(mcBaseDD,0.95),fp=Quantile(mcFilteredDD,0.95);
      Label("note",bp>1e-8&&(EqualMonteCarloHorizon||mcBaseN==mcFilteredN)?"P95 DD reduction: "+DoubleToString(100*(bp-fp)/bp,2)+"% | Historical bootstrap only":"P95 DD reduction: N/A",x+10,y+266,8,fp<=bp?pos:neg);
      DrawMCPaths(x+82,y+306,w-94,133);
     }
   Label("lim1","Closed P/L only | No floating equity or capital model",x+10,y+452,8,muted);
   Label("lim2","IID bootstrap ignores serial dependence | Not a forecast",x+10,y+471,8,muted);
   Label("lim3","Refresh or changing exclusions invalidates results",x+10,y+489,7,muted);
  }

//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
void ObserveEquity()
  {
   if(!TerminalInfoInteger(TERMINAL_CONNECTED))
      return;
   double eq=AccountInfoDouble(ACCOUNT_EQUITY);
   if(!equityObserved)
     {
      observedEquityPeak=eq;
      equityObserved=true;
     }
   else
      observedEquityPeak=MathMax(observedEquityPeak,eq);
  }
struct LiveBot {long magic;int count;double net;double lots;};
//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
void DrawLive(int x,int y,int w)
  {
   Rect("bg",x,y,w,508,bg);
   Rect("head",x,y,w,48,panel);
   Label("title","MATRIX LIVE MONITOR",x+10,y+5,12,fg);
   Label("subtitle","V3.21 | READ ONLY | "+AccountInfoString(ACCOUNT_CURRENCY),x+10,y+27,8,accent);
   Button("theme",dark?"☀":"☾",x+w-66,y+10,56);
   Button("home","Overview",x+10,y+52,80);
   Button("resetpeak","Reset peak",x+96,y+52,88);
   bool connected=(bool)TerminalInfoInteger(TERMINAL_CONNECTED);
   double balance=AccountInfoDouble(ACCOUNT_BALANCE),equity=AccountInfoDouble(ACCOUNT_EQUITY);
   double floating=AccountInfoDouble(ACCOUNT_PROFIT),margin=AccountInfoDouble(ACCOUNT_MARGIN);
   int kw=(w-24)/3;
   KPI("l1","ACCOUNT BALANCE",connected?DisplayMoney(balance):"STALE",x+8,y+85,kw-3,fg);
   KPI("l2","ACCOUNT EQUITY",connected?DisplayMoney(equity):"STALE",x+8+kw,y+85,kw-3,fg);
   KPI("l3","ACCOUNT P/L",connected?DisplayMoney(floating):"STALE",x+8+2*kw,y+85,kw-3,floating>=0?pos:neg);
   double dd=equityObserved?MathMax(0,observedEquityPeak-equity):0;
   string pct=equityObserved&&observedEquityPeak>0?DoubleToString(100*dd/observedEquityPeak,2)+"%":"N/A";
   KPI("l4","OBSERVED EQUITY DD",connected&&equityObserved?DisplayMoney(dd):"N/A",x+8,y+142,kw-3,dd>0?neg:fg);
   KPI("l5","OBSERVED DD %",connected?pct:"STALE",x+8+kw,y+142,kw-3,dd>0?neg:fg);
   KPI("l6","MARGIN LEVEL",connected&&margin>0?DoubleToString(AccountInfoDouble(ACCOUNT_MARGIN_LEVEL),1)+"%":"N/A",x+8+2*kw,y+142,kw-3,fg);
   LiveBot rows[];
   int count=0;
   double net=0;
   int failed=0;
   for(int i=0;i<PositionsTotal();i++)
     {
      ulong ticket=PositionGetTicket(i);
      if(ticket==0)
        {
         failed++;
         continue;
        }
      string sym=PositionGetString(POSITION_SYMBOL);
      long magic=PositionGetInteger(POSITION_MAGIC);
      if(SymbolFilter!=""&&sym!=SymbolFilter)
         continue;
      if(activeMagic>=0&&magic!=activeMagic)
         continue;
      double v=PositionGetDouble(POSITION_PROFIT)+PositionGetDouble(POSITION_SWAP);
      int k=-1;
      for(int j=0;j<ArraySize(rows);j++)
         if(rows[j].magic==magic)
           {
            k=j;
            break;
           }
      if(k<0)
        {
         k=ArraySize(rows);
         if(ArrayResize(rows,k+1,32)!=k+1)
           {
            failed++;
            continue;
           }
         rows[k].magic=magic;
         rows[k].count=0;
         rows[k].net=0;
         rows[k].lots=0;
        }
      rows[k].count++;
      rows[k].net+=v;
      rows[k].lots+=PositionGetDouble(POSITION_VOLUME);
      count++;
      net+=v;
     }
   for(int i=0;i<ArraySize(rows);i++)
      for(int j=i+1;j<ArraySize(rows);j++)
         if(rows[j].net>rows[i].net)
           {
            LiveBot t=rows[i];
            rows[i]=rows[j];
            rows[j]=t;
           }
   Label("filterlive","FILTERED OPEN POSITIONS: "+(connected&&failed==0?IntegerToString(count)+" | P/L + swap: "+DisplayMoney(net):"N/A | stale or partial snapshot"),x+10,y+207,9,accent);
   Label("livecols","Magic                    Positions                 Floating P/L",x+10,y+233,9,muted);
   for(int i=0;i<7;i++)
     {
      string key="lr"+IntegerToString(i);
      int yy=y+255+i*24;
      Rect(key+"bg",x+8,yy,w-16,22,panel);
      Label(key+"a",i<ArraySize(rows)?IntegerToString(rows[i].magic):"-",x+14,yy+3,9,fg);
      Label(key+"b",connected&&failed==0&&i<ArraySize(rows)?IntegerToString(rows[i].count):"-",x+w/3,yy+3,9,fg);
      double v=i<ArraySize(rows)?rows[i].net:0;
      Label(key+"c",connected&&failed==0&&i<ArraySize(rows)?DisplayMoney(v):"-",x+2*w/3,yy+3,9,v>=0?pos:neg);
     }
   Label("livecount",StringFormat("Showing %d of %d magic groups | Unreadable: %d",(int)MathMin(7,ArraySize(rows)),ArraySize(rows),failed),x+10,y+427,8,muted);
   Label("livestate",connected?"CONNECTED | "+TimeToString(TimeTradeServer(),TIME_SECONDS):"DISCONNECTED | cached values may be stale",x+10,y+445,8,connected?pos:neg);
   Label("livelimit1","Account DD since attach/reset; deposits/withdrawals affect it.",x+10,y+463,8,muted);
   Label("livelimit2","Filtered P/L excludes commissions; netting magic may mix strategies.",x+10,y+480,8,muted);

  }

//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
string AccountFileKey() {string server=AccountInfoString(ACCOUNT_SERVER); StringReplace(server,"/","_");StringReplace(server,"\\","_");StringReplace(server,":","_");return server+"_"+IntegerToString(AccountInfoInteger(ACCOUNT_LOGIN));}
//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
string AliasFile() {return "MATRIX_BotAliases_"+AccountFileKey()+".csv";}
void SetAlias(long magic,string name) {StringTrimLeft(name);StringTrimRight(name);StringReplace(name,"\r"," ");StringReplace(name,"\n"," ");StringReplace(name,";"," ");StringReplace(name,","," ");name=StringSubstr(name,0,32);for(int i=0;i<ArraySize(aliases);i++)if(aliases[i].magic==magic) {aliases[i].name=name;return;} int n=ArraySize(aliases);if(ArrayResize(aliases,n+1)==n+1) {aliases[n].magic=magic;aliases[n].name=name;}}
string BotName(long magic) {for(int i=0;i<ArraySize(aliases);i++)if(aliases[i].magic==magic&&aliases[i].name!="")return aliases[i].name;return magic==0?"Magic 0":"Magic "+IntegerToString(magic);}
void LoadAliases() {ArrayResize(aliases,0);int f=FileOpen(AliasFile(),FILE_READ|FILE_CSV|FILE_ANSI,';');if(f!=INVALID_HANDLE) {while(!FileIsEnding(f)) {string m=FileReadString(f),name=FileReadString(f);if(m!="")SetAlias(StringToInteger(m),name);} FileClose(f);} string parts[];int n=StringSplit(BotAliases,';',parts);for(int i=0;i<n;i++) {int eq=StringFind(parts[i],"=");if(eq>0) {long id=StringToInteger(StringSubstr(parts[i],0,eq));bool found=false;for(int j=0;j<ArraySize(aliases);j++)if(aliases[j].magic==id)found=true;if(!found)SetAlias(id,StringSubstr(parts[i],eq+1));}}}
bool SaveAliases() {int f=FileOpen(AliasFile(),FILE_WRITE|FILE_CSV|FILE_ANSI,';');if(f==INVALID_HANDLE)return false;for(int i=0;i<ArraySize(aliases);i++)FileWrite(f,IntegerToString(aliases[i].magic),aliases[i].name);FileClose(f);return true;}
int CenterIndex(long magic) {for(int i=0;i<ArraySize(centerRows);i++)if(centerRows[i].magic==magic)return i;int n=ArraySize(centerRows);if(ArrayResize(centerRows,n+1,32)!=n+1)return -1;ZeroMemory(centerRows[n]);centerRows[n].magic=magic;return n;}
//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
bool BuildCenter()
  {
   ArrayResize(centerRows,0);
   bool ok=true;
   for(int i=0;valid&&i<ArraySize(bots);i++)
     {
      int k=CenterIndex(bots[i].magic);
      if(k<0)
        {
         ok=false;
         continue;
        }
      centerRows[k].closed=bots[i].count;
      centerRows[k].net=bots[i].net;
      centerRows[k].wins=bots[i].wins;
      centerRows[k].gains=bots[i].gains;
      centerRows[k].losses=bots[i].losses;
      for(int j=0;j<ArraySize(riskBots);j++)
         if(riskBots[j].magic==bots[i].magic)
           {
            centerRows[k].dd=riskBots[j].dd;
            centerRows[k].ddKnown=true;
            break;
           }
     }
// Include observed entry magic even when its history is incomplete or excluded.
   for(int i=0;i<ArraySize(lives);i++)
     {
      if(!valid||!lives[i].started||lives[i].opened<fromTime||lives[i].opened>toTime)
         continue;
      if(activeMagic>=0&&lives[i].magic!=activeMagic)
         continue;
      if(CenterIndex(lives[i].magic)<0)
         ok=false;
     }
   for(int i=0;i<PositionsTotal();i++)
     {
      if(PositionGetTicket(i)==0)
        {
         ok=false;
         continue;
        }
      if(SymbolFilter!=""&&PositionGetString(POSITION_SYMBOL)!=SymbolFilter)
         continue;
      long m=PositionGetInteger(POSITION_MAGIC);
      if(activeMagic>=0&&m!=activeMagic)
         continue;
      int k=CenterIndex(m);
      if(k<0)
        {
         ok=false;
         continue;
        }
      centerRows[k].opened++;
      centerRows[k].floating+=PositionGetDouble(POSITION_PROFIT)+PositionGetDouble(POSITION_SWAP);
     }
// Stable order prevents an edited alias from moving to another row.
   for(int i=0;i<ArraySize(centerRows);i++)
      for(int j=i+1;j<ArraySize(centerRows);j++)
         if(centerProfitSort ? centerRows[j].net>centerRows[i].net : centerRows[j].magic<centerRows[i].magic)
           {
            BotCenterRow t=centerRows[i];
            centerRows[i]=centerRows[j];
            centerRows[j]=t;
           }
   return ok;
  }
//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
string CenterMoney(double v) {if(MathAbs(v)>=1000000)return DoubleToString(v/1000000,2)+"M";if(MathAbs(v)>=10000)return DoubleToString(v/1000,2)+"K";return DoubleToString(v,2);}
void CenterEdit(string name,string value,int x,int y,int w) {string n=P+name;if(ObjectFind(0,n)<0) {ObjectCreate(0,n,OBJ_EDIT,0,0,0);ObjectSetString(0,n,OBJPROP_TEXT,value);} ObjectSetInteger(0,n,OBJPROP_CORNER,CORNER_LEFT_UPPER);ObjectSetInteger(0,n,OBJPROP_XDISTANCE,x);ObjectSetInteger(0,n,OBJPROP_YDISTANCE,y);ObjectSetInteger(0,n,OBJPROP_XSIZE,w);ObjectSetInteger(0,n,OBJPROP_YSIZE,20);ObjectSetInteger(0,n,OBJPROP_FONTSIZE,UIFont(9));ObjectSetInteger(0,n,OBJPROP_BGCOLOR,panel);ObjectSetInteger(0,n,OBJPROP_COLOR,fg);ObjectSetInteger(0,n,OBJPROP_BORDER_COLOR,neutral);ObjectSetInteger(0,n,OBJPROP_HIDDEN,true);}
//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
void DrawCenter(int x,int y,int w)
  {
   bool ok=BuildCenter();
   bool connected=(bool)TerminalInfoInteger(TERMINAL_CONNECTED);
   int n=ArraySize(centerRows);
   int shown[];
   int sum=0;
   double sumNet=0;
   string query=centerSearch;
   StringToLower(query);
   for(int i=0;i<n;i++)
     {
      sum+=centerRows[i].closed;
      sumNet+=centerRows[i].net;
      string hay=BotName(centerRows[i].magic)+" "+IntegerToString(centerRows[i].magic);
      StringToLower(hay);
      if(query!=""&&StringFind(hay,query)<0)
         continue;
      int z=ArraySize(shown);
      if(ArrayResize(shown,z+1)==z+1)
         shown[z]=i;
      else
         ok=false;
     }
   int visible=ArraySize(shown);
   botOffset=(int)MathMax(0,MathMin(botOffset,MathMax(0,((visible-1)/7)*7)));
   Rect("bg",x,y,w,508,bg);
   Rect("head",x,y,w,48,panel);
   Label("title","MATRIX BOT CENTER",x+10,y+5,12,fg);
   Label("subtitle","V3.21 | "+AccountInfoString(ACCOUNT_CURRENCY)+" | CLOSED POSITION COHORT",x+10,y+27,8,accent);
   Button("theme",dark?"☀":"☾",x+w-66,y+10,56);
   Button("home","Overview",x+10,y+53,75);
   Button("refresh","Refresh",x+89,y+53,62);
   Button("botprev","Prev",x+155,y+53,42);
   Button("botnext","Next",x+201,y+53,42);
   Button("botcsv","CSV",x+247,y+53,44);
   Button("botsort",centerProfitSort?"P/L sort":"ID sort",x+295,y+53,64);
   Button("botall","Reset ID",x+363,y+53,58);
   Label("searchlabel","Search",x+10,y+84,8,muted);
   CenterEdit("botsearch",centerSearch,x+65,y+80,w-75);
   Label("bcsummary",StringFormat("IDs: %d | Matches: %d | Rows %d-%d | %s",n,visible,visible>0?botOffset+1:0,(int)MathMin(visible,botOffset+7),connected?"CONNECTED":"STALE"),x+10,y+104,8,accent);
   int c1=x+(int)(w*.31),c2=x+(int)(w*.40),c3=x+(int)(w*.56),c4=x+(int)(w*.65),c5=x+(int)(w*.74),c6=x+(int)(w*.88);
   Label("bcname","Name / Magic",x+12,y+126,8,muted);
   Label("bccl","Closed",c1,y+126,8,muted);
   Label("bcnet","Net P/L",c2,y+126,8,muted);
   Label("bcwr","Win %",c3,y+126,8,muted);
   Label("bcpf","PF",c4,y+126,8,muted);
   Label("bcdd","DD",c5,y+126,8,muted);
   Label("bcopen","Open",c6,y+126,8,muted);
   for(int i=0;i<7;i++)
     {
      int z=botOffset+i,yy=y+145+i*34;
      string key="bcrow"+IntegerToString(i);
      Rect(key,x+8,yy,w-16,32,panel);
      if(z<visible)
        {
         int k=shown[z];
         string m=IntegerToString(centerRows[k].magic);
         CenterEdit("alias_"+m,BotName(centerRows[k].magic),x+12,yy+1,c1-x-22);
         Button("focus_"+m,m+" >",x+12,yy+18,c1-x-22);
         ObjectSetInteger(0,P+"focus_"+m,OBJPROP_YSIZE,13);
         ObjectSetInteger(0,P+"focus_"+m,OBJPROP_FONTSIZE,UIFont(7));
         ObjectSetString(0,P+"focus_"+m,OBJPROP_TOOLTIP,"Analyze this Magic ID only");
         Label(key+"c",valid?IntegerToString(centerRows[k].closed):"N/A",c1,yy+8,9,fg);
         Label(key+"n",valid?CenterMoney(centerRows[k].net):"N/A",c2,yy+8,9,centerRows[k].net>=0?pos:neg);
         ObjectSetString(0,P+key+"n",OBJPROP_TOOLTIP,Money(centerRows[k].net)+" "+AccountInfoString(ACCOUNT_CURRENCY));
         Label(key+"wr",valid&&centerRows[k].closed>0?DoubleToString(100.0*centerRows[k].wins/centerRows[k].closed,1):"N/A",c3,yy+8,8,fg);
         Label(key+"pf",valid&&centerRows[k].losses>1e-8?DoubleToString(centerRows[k].gains/centerRows[k].losses,2):valid&&centerRows[k].gains>0?"INF":"N/A",c4,yy+8,8,fg);
         Label(key+"dd",valid&&centerRows[k].ddKnown?CenterMoney(centerRows[k].dd):"N/A",c5,yy+8,8,muted);
         Label(key+"o",connected&&ok?IntegerToString(centerRows[k].opened):"N/A",c6,yy+8,9,fg);
         ObjectSetString(0,P+key+"o",OBJPROP_TOOLTIP,"Floating + swap: "+Money(centerRows[k].floating));
        }
      else
        {
         string suffix[]= {"c","n","wr","pf","dd","o"};
         for(int j=0;j<6;j++)
            ObjectDelete(0,P+key+suffix[j]);
        }
     }
   for(int j=ObjectsTotal(0)-1;j>=0;j--)
     {
      string name=ObjectName(0,j);
      if(StringFind(name,P+"alias_")!=0&&StringFind(name,P+"focus_")!=0)
         continue;
      bool keep=false;
      for(int i=botOffset;i<visible&&i<botOffset+7;i++)
        {
         string m=IntegerToString(centerRows[shown[i]].magic);
         if(name==P+"alias_"+m||name==P+"focus_"+m)
            keep=true;
        }
      if(!keep)
         ObjectDelete(0,name);
     }
   bool match=valid&&ok&&sum==matrixCohortTotals.exits&&MathAbs(sumNet-matrixCohortTotals.net)<MathMax(0.01,MathAbs(sumNet)*1e-10);
   Label("bcinfo","Edit alias + Enter | Click Magic ID > for full analysis | K/M = thousands/millions",x+10,y+389,8,muted);
   Label("bcstate",aliasStatus,x+10,y+409,8,accent);
   Label("bcwarn",AccountInfoInteger(ACCOUNT_MARGIN_MODE)==ACCOUNT_MARGIN_MODE_RETAIL_HEDGING?"Hedging | Unique magic per EA required":"Netting | Attribution may be unreliable",x+10,y+429,8,accent);
   Label("bclim","Magic 0 may include manual trades | Open positions do not prove EA is running",x+10,y+450,8,muted);
   Label("bcvalid",valid?StringFormat("Same snapshot: Bots %d / Overview %d | %s",sum,matrixCohortTotals.exits,match?"MATCH":"CHECK"):"History unavailable",x+10,y+471,9,match?pos:neg);
  }
void ExportCenter() {if(!valid||!TerminalInfoInteger(TERMINAL_CONNECTED)||!BuildCenter()) {aliasStatus="CSV blocked: incomplete or stale data";return;} int f=FileOpen("MATRIX_BotCenter_V31_"+AccountFileKey()+".csv",FILE_WRITE|FILE_CSV|FILE_ANSI,',');if(f==INVALID_HANDLE) {aliasStatus="CSV failed";return;} FileWrite(f,"magic","alias","closed_positions","closed_net","open_positions","floating_profit_plus_swap","currency","server_from","server_to","symbol_filter","magic_filter");for(int i=0;i<ArraySize(centerRows);i++)FileWrite(f,centerRows[i].magic,BotName(centerRows[i].magic),centerRows[i].closed,Money(centerRows[i].net),centerRows[i].opened,Money(centerRows[i].floating),AccountInfoString(ACCOUNT_CURRENCY),TimeToString(fromTime,TIME_DATE|TIME_SECONDS),TimeToString(toTime,TIME_DATE|TIME_SECONDS),SymbolFilter,activeMagic);FileClose(f);aliasStatus="Bot Center CSV saved";}


// Diagnostic consistency checks, not a substitute for broker reconciliation.
void DiagRow(int x,int y,int w,int row,string name,string result,string detail,color c)
  {
   int yy=y+91+row*39;
   string key="diag"+IntegerToString(row);
   Rect(key,x+8,yy,w-16,36,panel);
   Label(key+"n",name,x+15,yy+2,9,fg);
   Label(key+"s",result,x+w-105,yy+2,9,c);
   Label(key+"d",detail,x+15,yy+17,7,muted);
  }
//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
void DrawDiagnostics(int x,int y,int w)
  {
   Rect("bg",x,y,w,508,bg);
   Rect("head",x,y,w,48,panel);
   Label("title","MATRIX DIAGNOSTICS",x+10,y+5,12,fg);
   Label("subtitle","V3.21 RC4 | INTERNAL CHECKS ONLY",x+10,y+27,8,accent);
   Button("theme",dark?"☀":"☾",x+w-66,y+10,56);
   Button("home","Overview",x+10,y+53,80);
   Button("refresh","Run checks",x+96,y+53,95);
   bool connected=(bool)TerminalInfoInteger(TERMINAL_CONNECTED);
   bool tester=(bool)MQLInfoInteger(MQL_TESTER);
   DiagRow(x,y,w,0,"Terminal connection",connected?"PASS":tester?"TESTER":"WARNING",connected?"Terminal reports connected":"Live connection not confirmed",connected?pos:accent);
   DiagRow(x,y,w,1,"History scan",valid?"PASS":"FAIL",valid?"Last scan returned successfully": "Last scan failed or is unavailable",valid?pos:neg);
   double sum=0,absSum=0;
   int n=ArraySize(records);
   bool ordered=true,fields=true;
   for(int i=0;i<n;i++)
     {
      sum+=records[i].net;
      absSum+=MathAbs(records[i].net);
      if(i>0&&records[i].closed<records[i-1].closed)
         ordered=false;
      if(records[i].hour<0||records[i].hour>23||records[i].closed<records[i].opened||!MathIsValidNumber(records[i].net))
         fields=false;
     }
   double tol=MathMax(0.000001,absSum*1e-10);
   bool totals=fields&&MathAbs(sum-matrixCohortTotals.net)<=tol&&n==matrixCohortTotals.exits;
   double gridNet=0,hourNet=0,botNet=0;
   int gridN=0,hourN=0,botN=0;
   for(int h=0;h<24;h++)
     {
      hourNet+=hours[h].net;
      hourN+=hours[h].exits;
      for(int d=0;d<7;d++)
        {
         gridNet+=cells[d][h].net;
         gridN+=cells[d][h].exits;
        }
     }
   for(int i=0;i<ArraySize(bots);i++)
     {
      botNet+=bots[i].net;
      botN+=bots[i].count;
     }
   bool aggregates=fields&&MathAbs(gridNet-sum)<=tol&&MathAbs(hourNet-sum)<=tol&&MathAbs(botNet-sum)<=tol&&gridN==n&&hourN==n&&botN==n;
   bool hasData=valid&&n>0;
   DiagRow(x,y,w,2,"Record consistency",!hasData?"N/A":totals&&ordered?"PASS":"FAIL",IntegerToString(n)+" completed records | sum / count / chronology",!hasData?muted:totals&&ordered?pos:neg);
   DiagRow(x,y,w,3,"Aggregate reconciliation",!hasData?"N/A":aggregates?"PASS":"FAIL","Heatmap / hours / magic totals vs records",!hasData?muted:aggregates?pos:neg);
   bool hedge=AccountInfoInteger(ACCOUNT_MARGIN_MODE)==ACCOUNT_MARGIN_MODE_RETAIL_HEDGING;
   DiagRow(x,y,w,4,"Position attribution",!valid?"N/A":(!hedge||skipped>0)?"WARNING":"CHECK", "Skipped: "+IntegerToString(skipped)+" | Incomplete: "+IntegerToString(incomplete)+(hedge?" | Hedging":" | Netting"),accent);
   DiagRow(x,y,w,5,"Magic uniqueness","UNVERIFIED","Same magic may be shared by several EAs; inspect EA inputs",accent);
   DiagRow(x,y,w,6,"Scan duration",valid?"MEASURED":"N/A",IntegerToString((long)scanMillis)+" ms | not a CPU or RAM benchmark",muted);
   DiagRow(x,y,w,7,"CSV / UI / broker P&L","NOT TESTED","Requires export review, UI checks and external history comparison",muted);
   Label("diagcounts",valid?"History deals: "+IntegerToString(scanDeals)+" | Trade deals: "+IntegerToString(scanTradeDeals)+" | Outside entry: "+IntegerToString(scanOutside):"History counters unavailable",x+10,y+421,8,accent);
   Label("diagfoot2","Internal checks do not prove complete history or EA running status.",x+10,y+440,8,muted);
   Label("diagfoot3",StringSubstr(status,0,85),x+10,y+460,8,fg);

  }

//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
void DrawHelp(int x,int y,int w)
  {
   Rect("bg",x,y,w,508,bg);
   Rect("head",x,y,w,48,panel);
   Label("title","MATRIX | QUICK START",x+10,y+5,12,fg);
   Label("subtitle","V3.21 RC4 | FREE | READ ONLY",x+10,y+27,8,accent);
   Button("home","Overview",x+10,y+53,80);
   Button("theme",dark?"☀":"☾",x+w-66,y+10,56);
   string headings[]= {"01  Setup","02  Bot discovery","03  History scope","04  What-if and research","05  Live monitor","06  Export and diagnostics"};
   string details[]= {"Attach to a spare chart. No trading permission required.","Use unique Magic IDs. Edit aliases in Bots and press Enter.","Completed positions opened in lookback; mixed/reversed positions excluded.","Historical exclusions are not a new backtest or profit forecast.","Account equity peak starts at launch/reset; cash flows affect it.","CSV files in MQL5/Files. Check verifies internal consistency only."};
   for(int i=0;i<6;i++)
     {
      int yy=y+90+i*60;
      string k="help"+IntegerToString(i);
      Rect(k,x+8,yy,w-16,55,panel);
      Label(k+"h",headings[i],x+15,yy+5,10,accent);
      Label(k+"d",details[i],x+15,yy+27,8,fg);
     }
   Label("helpnote","Server time | No automatic DST | Netting attribution may be unreliable",x+10,y+470,8,muted);
  }
//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
void DrawBody()
  {
   long cw=ChartGetInteger(0,CHART_WIDTH_IN_PIXELS),ch=ChartGetInteger(0,CHART_HEIGHT_IN_PIXELS);
   int page=helpPage?8:diagnosticsPage?7:botPage?6:livePage?5:simulation?4:research?3:intelligence?2:analytics?1:0;
   if(cw<600||ch<540)
     {
      if(lastPage!=-2||rebuildPage)
        {
         ObjectsDeleteAll(0,P);
         lastPage=-2;
         rebuildPage=false;
        }
      Label("small","MATRIX LAB | Enlarge chart to at least 600 x 540 px",8,20,9,accent);
      return;
     }
   if(page!=lastPage||rebuildPage)
     {
      hoverButton="";
      hoverOriginal=clrNONE;
      ObjectsDeleteAll(0,P);
      lastPage=page;
      rebuildPage=false;
     }
   int step=(int)MathMax(14,MathMin(28,(cw-116)/24));
   int w=88+24*step;
   int x=(int)MathMax(0,MathMin(panelX,cw-w)),y=(int)MathMax(0,MathMin(panelY,ch-508));
   if(helpPage)
     {
      DrawHelp(x,y,w);
      return;
     }
   if(diagnosticsPage)
     {
      DrawDiagnostics(x,y,w);
      return;
     }
   if(botPage)
     {
      DrawCenter(x,y,w);
      return;
     }
   if(livePage)
     {
      DrawLive(x,y,w);
      return;
     }
   if(simulation)
     {
      DrawSimulation(x,y,w);
      return;
     }
   if(research)
     {
      DrawResearch(x,y,w);
      return;
     }
   if(intelligence)
     {
      DrawIntelligence(x,y,w);
      return;
     }
   if(analytics)
     {
      DrawAnalytics(x,y,w);
      return;
     }
   Rect("bg",x,y,w,508,bg);
   Rect("head",x,y,w,48,panel);
   Label("title","MATRIX SESSION ANALYZER",x+10,y+5,12,fg);
   Label("subtitle","MATRIX LAB  |  V3.21  |  SERVER TIME",x+10,y+27,8,accent);
   Button("theme",dark?"☀":"☾",x+w-66,y+10,56);
   string filter=(SymbolFilter==""?"ALL":SymbolFilter)+" | Magic: "+(activeMagic<0?"ALL":IntegerToString(activeMagic));
   Label("filter",IntegerToString(activeLookback)+" days | "+StringSubstr(filter,0,32),x+10,y+54,8,muted);
   Button("period",IntegerToString(activeLookback)+"d >",x+w-76,y+50,66);
   ObjectSetInteger(0,P+"period",OBJPROP_YSIZE,20);
   ObjectSetString(0,P+"period",OBJPROP_TOOLTIP,"Cycle analysis period: 30 / 90 / 180 / 365 days");
   int kw=(w-24)/4;
   KPI("k1","NET P/L ("+AccountInfoString(ACCOUNT_CURRENCY)+")",valid?DisplayMoney(matrixCohortTotals.net):"N/A",x+8,y+73,kw-3,matrixCohortTotals.exits==0?muted:matrixCohortTotals.net>=0?pos:neg);
   KPI("k2","CLOSED TRADES",valid?IntegerToString(matrixCohortTotals.exits):"N/A",x+8+kw,y+73,kw-3,fg);
   KPI("k3","WIN RATE",valid?Win(matrixCohortTotals):"N/A",x+8+kw*2,y+73,kw-3,fg);
   KPI("k4","POSITION PF",valid?PF(matrixCohortTotals):"N/A",x+8+kw*3,y+73,kw-3,fg);
   bool showDay[7];
   int visibleDays=0;
   for(int d=0;d<7;d++)
     {
      int samples=0;
      for(int h=0;h<24;h++)
         samples+=cells[d][h].deals;
      showDay[d]=!autoWeekendActive||!valid||(d!=0&&d!=6)||samples>0;
      if(showDay[d])
         visibleDays++;
     }
   int rowStep=126/visibleDays;
   Label("heat","ENTRY HOUR P/L  |  Select hours",x+10,y+133,9,accent);
   Button("weekend",autoWeekendActive?"Weekend: AUTO":"Weekend: ALL",x+w-130,y+128,120);
   ObjectSetInteger(0,P+"weekend",OBJPROP_YSIZE,21);
   ObjectSetString(0,P+"weekend",OBJPROP_TOOLTIP,"Toggle automatic hiding of empty weekend rows");
   int gx=x+40,gy=y+177;
   double heatScale=0;
   for(int dd=0;dd<7;dd++)
      for(int hh=0;hh<24;hh++)
         if(!excluded[hh])
            heatScale=MathMax(heatScale,MathAbs(cells[dd][hh].net));
   for(int h=0;h<24;h++)
     {
      string key="hour"+IntegerToString(h);
      Button(key,StringFormat("%02d",h),gx+h*step,gy-24,step-2);
      ObjectSetInteger(0,P+key,OBJPROP_YSIZE,20);
      ObjectSetInteger(0,P+key,OBJPROP_FONTSIZE,UIFont(7));
      ObjectSetInteger(0,P+key,OBJPROP_BGCOLOR,excluded[h]?neg:panel);
      ObjectSetString(0,P+key,OBJPROP_TOOLTIP,"Toggle exclusion of server hour "+StringFormat("%02d",h));
     }
   int visualRow=0;
   for(int d=0;d<7;d++)
     {
      if(!showDay[d])
        {
         // Remove hidden rows only if present, preserving other chart objects.
         string dayKey=IntegerToString(d);
         if(ObjectFind(0,P+"d"+dayKey)>=0)
            ObjectDelete(0,P+"d"+dayKey);
         if(ObjectFind(0,P+"dt"+dayKey)>=0)
            ObjectDelete(0,P+"dt"+dayKey);
         for(int h=0;h<24;h++)
           {
            string oldKey=P+"c"+dayKey+"_"+IntegerToString(h);
            if(ObjectFind(0,oldKey)>=0)
               ObjectDelete(0,oldKey);
           }
         continue;
        }
      int rowY=gy+visualRow*rowStep;
      Label("d"+IntegerToString(d),Day(d),x+9,rowY+(rowStep-16)/2+1,8,muted);
      double dn=0;
      for(int h=0;h<24;h++)
        {
         string key="c"+IntegerToString(d)+"_"+IntegerToString(h);
         double n=cells[d][h].net;
         dn+=n;
         color c=(!valid||cells[d][h].deals==0||MathAbs(n)<0.0000001)?neutral:HeatTone(n,heatScale);
         if(excluded[h])
            c=neutral;
         Rect(key,gx+h*step,rowY,step-2,rowStep-2,c);
         ObjectSetString(0,P+key,OBJPROP_TOOLTIP,Day(d)+" "+StringFormat("%02d:00 - %02d:00",h,(h+1)%24)+(valid?" | Net P/L: "+DisplayMoney(n)+" | Positions: "+IntegerToString(cells[d][h].deals)+" | Win: "+Win(cells[d][h])+" | PF: "+PF(cells[d][h]):" | History unavailable"));
        }
      Label("dt"+IntegerToString(d),valid?CenterMoney(dn):"-",gx+24*step+2,rowY+(rowStep-16)/2+1,7,MathAbs(dn)<0.0000001?muted:dn>0?pos:neg);
      ObjectSetString(0,P+"dt"+IntegerToString(d),OBJPROP_TOOLTIP,DisplayMoney(dn)+" "+AccountInfoString(ACCOUNT_CURRENCY));
      visualRow++;
     }
   int best=-1,worst=-1;
   for(int h=0;h<24;h++)
      if(hours[h].deals>=MinHourSamples)
        {
         if(best<0||hours[h].net>hours[best].net)
            best=h;
         if(worst<0||hours[h].net<hours[worst].net)
            worst=h;
        }
   string extremes="Best/Worst: insufficient samples";
   if(valid&&best>=0)
      extremes=StringFormat("Best %02d:00 (%s) | Worst %02d:00 (%s)",best,DisplayMoney(hours[best].net),worst,DisplayMoney(hours[worst].net));
   if(valid&&matrixCohortTotals.exits==0)
      extremes=scanTradeDeals==0?"No trade deals in loaded account history":"No eligible closed positions in entry window";
   Label("ext",extremes,x+10,y+306,8,fg);
   Rect("scenario",x+8,y+326,w-16,46,panel);
   Bucket sim;
   Scenario(sim);
   Label("what","WHAT-IF  |  Historical entry-hour exclusion",x+15,y+331,8,accent);
   Label("sim",valid?"After: "+DisplayMoney(sim.net)+" | Delta: "+DisplayMoney(sim.net-matrixCohortTotals.net)+" | Positions: "+IntegerToString(sim.exits):"After: N/A",x+15,y+349,9,sim.exits==0?muted:sim.net-matrixCohortTotals.net>=0?pos:neg);
// Evenly spaced action and navigation controls across the available width.
   string actionKeys[]= {"refresh","csv","clear","page","intel","livepage","botcenter","diagnostics"};
   string actionNames[]= {"Refresh","CSV","Reset","Risk","Intel","Live","Bots","Check"};
   string actionIcons[]= {"↻","↓","↶","◇","≡","▷","▦","✓"};
   int actionStep=(w-16)/8;
   for(int ai=0;ai<8;ai++)
     {
      Button(actionKeys[ai],(actionStep>=82?actionIcons[ai]+"  ":"")+actionNames[ai],x+8+ai*actionStep,y+379,actionStep-4);
      ObjectSetString(0,P+actionKeys[ai],OBJPROP_FONT,"Segoe UI Symbol");
     }
   Button("help","Help",x+w-124,y+10,52);
// Compact overview: detailed scan counters are available in Check.
   Rect("footer_rule",x+8,y+409,w-16,1,dark?C'49,76,104':C'170,190,211');
   string stateText=!valid?"HISTORY UNAVAILABLE":scanTradeDeals==0?"NO TRADE DEALS":matrixCohortTotals.exits==0?"NO ELIGIBLE POSITIONS":"HISTORY READY";
   Label("status",stateText,x+10,y+417,9,!valid?neg:matrixCohortTotals.exits==0?muted:pos);
   ObjectSetString(0,P+"status",OBJPROP_TOOLTIP,status+" | Scan: "+IntegerToString((long)scanMillis)+" ms");
   Label("sessions", "SERVER TIME SESSIONS",x+10,y+438,8,accent);
   Label("sessionvals",valid?"Asia "+DisplayMoney(sessions[0].net)+" | London "+DisplayMoney(sessions[1].net)+" | NY "+DisplayMoney(sessions[2].net):"Session results unavailable",x+10,y+455,9,valid?fg:muted);
   Label("limit","READ ONLY | Historical analysis, not a retest | Details: Check / Bots",x+10,y+483,8,muted);
  }
//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
void Draw()
  {
   if(dragging)
      return;
   lastChartW=ChartGetInteger(0,CHART_WIDTH_IN_PIXELS);
   lastChartH=ChartGetInteger(0,CHART_HEIGHT_IN_PIXELS);
   if(rebuildPage)
     {
      hoverButton="";
      hoverOriginal=clrNONE;
     }
   if(minimized)
     {
      if(rebuildPage||lastPage!=-3)
        {
         ObjectsDeleteAll(0,P);
         lastPage=-3;
         rebuildPage=false;
        }
      int x=(int)MathMax(0,MathMin(panelX,ChartGetInteger(0,CHART_WIDTH_IN_PIXELS)-360));
      int y=(int)MathMax(0,MathMin(panelY,ChartGetInteger(0,CHART_HEIGHT_IN_PIXELS)-48));
      Rect("bg",x,y,360,48,bg);
      Rect("head",x,y,360,48,panel);
      Label("title","M | MATRIX LAB",x+12,y+5,13,accent);
      Label("subtitle","SESSION ANALYZER",x+12,y+26,8,fg);
      Button("minimize","Restore",x+284,y+10,68);
      ChartRedraw();
      return;
     }
   DrawBody();
   if(lastPage==-2||ObjectFind(0,P+"head")<0)
     {
      ChartRedraw();
      return;
     }
   int x=(int)ObjectGetInteger(0,P+"head",OBJPROP_XDISTANCE),y=(int)ObjectGetInteger(0,P+"head",OBJPROP_YDISTANCE),w=(int)ObjectGetInteger(0,P+"head",OBJPROP_XSIZE);
// Native rectangles form a compact geometric M; included in unified drag snapshot.
   for(int i=0;i<7;i++)
     {
      int rise=(i<=3?i:6-i);
      Rect("markL"+IntegerToString(i),x+10+i*2,y+23-rise*4,3,8,accent);
      Rect("markR"+IntegerToString(i),x+22+i*2,y+23-rise*4,3,8,dark?C'74,190,255':C'0,110,210');
     }
   ObjectSetInteger(0,P+"title",OBJPROP_XDISTANCE,x+43);
   ObjectSetInteger(0,P+"subtitle",OBJPROP_XDISTANCE,x+43);
   ObjectSetInteger(0,P+"title",OBJPROP_FONTSIZE,UIFont(13));
   ObjectSetString(0,P+"title",OBJPROP_FONT,"Segoe UI Semibold");
   Rect("headerline",x,y+46,w,2,accent);
// Persistent active-page indicator, without adding another navigation row.
   string pageName=lastPage==0?"OVERVIEW":lastPage==1?"RISK":lastPage==2?"INTEL":lastPage==3?"RESEARCH":lastPage==4?"MONTE CARLO":lastPage==5?"LIVE":lastPage==6?"BOTS":lastPage==7?"CHECK":"HELP";
   int badgeW=w>=680?105:78;
   int badgeX=x+w-193-badgeW;
   Label("activepage",pageName,badgeX,y+27,8,accent);
   ObjectSetInteger(0,P+"activepage",OBJPROP_TIMEFRAMES,OBJ_ALL_PERIODS);
   Rect("activepage_line",badgeX,y+43,badgeW-8,2,accent);

   Button("minimize","-",x+w-158,y+10,28);
   DrawConnection();
   ChartRedraw();
  }
//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
void DrawConnection()
  {
   if(minimized||ObjectFind(0,P+"head")<0)
      return;
   int x=(int)ObjectGetInteger(0,P+"head",OBJPROP_XDISTANCE),y=(int)ObjectGetInteger(0,P+"head",OBJPROP_YDISTANCE),w=(int)ObjectGetInteger(0,P+"head",OBJPROP_XSIZE);
   bool connected=(bool)TerminalInfoInteger(TERMINAL_CONNECTED);
   color c=connected?pos:neg;
   Label("connection","●",x+w-187,y+9,15,c);
   ObjectSetInteger(0,P+"connection",OBJPROP_TIMEFRAMES,OBJ_ALL_PERIODS);
   ObjectSetString(0,P+"connection",OBJPROP_FONT,"Segoe UI Symbol");
   ObjectSetString(0,P+"connection",OBJPROP_TOOLTIP,connected?"Broker connected":"Broker disconnected");
  }
//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
void PulseConnection()
  {
   if(minimized||ObjectFind(0,P+"connection")<0)
      return;
   bool connected=(bool)TerminalInfoInteger(TERMINAL_CONNECTED);
   color c=connected?(ReducedMotion||(GetTickCount64()/500)%2==0?(dark?C'65,235,150':C'0,145,75'):(dark?C'31,165,101':C'0,112,65')):neg;
   if((color)ObjectGetInteger(0,P+"connection",OBJPROP_COLOR)!=c)
     {
      ObjectSetInteger(0,P+"connection",OBJPROP_COLOR,c);
      ChartRedraw();
     }
  }
//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
void Export()
  {
   if(!valid||(!TerminalInfoInteger(TERMINAL_CONNECTED)&&!MQLInfoInteger(MQL_TESTER)))
     {
      status="Export unavailable: history not loaded or disconnected";
      Draw();
      return;
     }
   string fn="MATRIX_Session_V31_"+AccountFileKey()+".csv";
   int f=FileOpen(fn,FILE_WRITE|FILE_CSV|FILE_ANSI,',');
   if(f==INVALID_HANDLE)
     {
      status="CSV failed: "+IntegerToString(GetLastError());
      Draw();
      return;
     }
   FileWrite(f,"weekday","entry_server_hour","net_closed_pl","position_count","closed_positions","winning_positions","losing_positions","flat_positions","position_profit_factor","currency","from_server","to_server","symbol_filter","magic_filter","excluded_in_scenario");
   for(int d=0;d<7;d++)
      for(int h=0;h<24;h++)
         FileWrite(f,Day(d),h,Money(cells[d][h].net),cells[d][h].deals,cells[d][h].exits,cells[d][h].wins,cells[d][h].losses,cells[d][h].flat,PF(cells[d][h]),AccountInfoString(ACCOUNT_CURRENCY),TimeToString(fromTime,TIME_DATE|TIME_SECONDS),TimeToString(toTime,TIME_DATE|TIME_SECONDS),SymbolFilter,activeMagic,excluded[h]?1:0);
   FileClose(f);
   string rf="MATRIX_Positions_V31_"+AccountFileKey()+".csv";
   int g=FileOpen(rf,FILE_WRITE|FILE_CSV|FILE_ANSI,',');
   if(g==INVALID_HANDLE)
     {
      status="Heatmap saved; position CSV failed";
      Draw();
      return;
     }
   FileWrite(g,"entry_server","close_server","entry_hour","net_closed_pl","included_in_scenario","currency","magic","symbol");
   for(int i=0;i<ArraySize(records);i++)
      FileWrite(g,TimeToString(records[i].opened,TIME_DATE|TIME_SECONDS),TimeToString(records[i].closed,TIME_DATE|TIME_SECONDS),records[i].hour,Money(records[i].net),excluded[records[i].hour]?0:1,AccountInfoString(ACCOUNT_CURRENCY),records[i].magic,records[i].symbol);
   FileClose(g);
   int z=FileOpen("MATRIX_Intelligence_V31_"+AccountFileKey()+".csv",FILE_WRITE|FILE_CSV|FILE_ANSI,',');
   if(z==INVALID_HANDLE)
     {
      status="Heatmap + positions saved; Intel CSV failed";
      Draw();
      return;
     }
   FileWrite(z,"entry_hour","discovery_positions","discovery_net","validation_positions","validation_net","candidate_exclusion","exit_hour_positions","exit_hour_net");
   for(int h=0;h<24;h++)
      FileWrite(z,h,train[h].exits,Money(train[h].net),validation[h].exits,Money(validation[h].net),candidate[h]?1:0,exitHours[h].exits,Money(exitHours[h].net));
   FileClose(z);
   int q=FileOpen("MATRIX_Research_V31_"+AccountFileKey()+".csv",FILE_WRITE|FILE_CSV|FILE_ANSI,',');
   if(q==INVALID_HANDLE)
     {
      status="Three CSV saved; Research CSV failed";
      Draw();
      return;
     }
   FileWrite(q,"test_start","test_end_exclusive","base_net","filtered_net","positions","kept","candidate_hours","supported_hours");
   for(int i=0;i<ArraySize(folds);i++)
      FileWrite(q,TimeToString(folds[i].start,TIME_DATE|TIME_SECONDS),TimeToString(folds[i].finish,TIME_DATE|TIME_SECONDS),Money(folds[i].base),Money(folds[i].filtered),folds[i].count,folds[i].kept,folds[i].hours,folds[i].supported);
   FileWrite(q,"magic","net","realized_drawdown","positions","net_to_drawdown");
   for(int i=0;i<ArraySize(riskBots);i++)
      FileWrite(q,riskBots[i].magic,Money(riskBots[i].net),Money(riskBots[i].dd),riskBots[i].count,RiskRatio(riskBots[i])<0?"N/A":DoubleToString(RiskRatio(riskBots[i]),4));
   FileClose(q);
   status="Four CSV reports saved";
   if(mcReady)
     {
      string excludedList="";
      for(int h=0;h<24;h++)
         if(excluded[h])
            excludedList+=(excludedList==""?"":";")+IntegerToString(h);
      int m=FileOpen("MATRIX_MonteCarlo_V31_"+AccountFileKey()+".csv",FILE_WRITE|FILE_CSV|FILE_ANSI,',');
      if(m!=INVALID_HANDLE)
        {
         FileWrite(m,"scenario","runs","groups","dd_p50","dd_p95","net_p05","net_p50","currency","draws_per_run","equal_horizon","seed","from_server","to_server","symbol_filter","magic_filter","excluded_entry_hours");
         FileWrite(m,"original",MonteCarloRuns,mcBaseN,Money(Quantile(mcBaseDD,0.5)),Money(Quantile(mcBaseDD,0.95)),Money(Quantile(mcBaseNet,0.05)),Money(Quantile(mcBaseNet,0.5)),AccountInfoString(ACCOUNT_CURRENCY),EqualMonteCarloHorizon?mcHorizon:mcBaseN,EqualMonteCarloHorizon?1:0,MonteCarloSeed,TimeToString(fromTime,TIME_DATE|TIME_SECONDS),TimeToString(toTime,TIME_DATE|TIME_SECONDS),SymbolFilter,activeMagic,excludedList);
         FileWrite(m,"filtered",MonteCarloRuns,mcFilteredN,Money(Quantile(mcFilteredDD,0.5)),Money(Quantile(mcFilteredDD,0.95)),Money(Quantile(mcFilteredNet,0.05)),Money(Quantile(mcFilteredNet,0.5)),AccountInfoString(ACCOUNT_CURRENCY),EqualMonteCarloHorizon?mcHorizon:mcFilteredN,EqualMonteCarloHorizon?1:0,MonteCarloSeed,TimeToString(fromTime,TIME_DATE|TIME_SECONDS),TimeToString(toTime,TIME_DATE|TIME_SECONDS),SymbolFilter,activeMagic,excludedList);
         FileClose(m);
         status="Five CSV reports saved";
        }
      else
         status="Four reports saved; MC export failed";
     }
   Draw();
  }
//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
int OnInit()
  {
   if(LiveFrameMs<100||LiveFrameMs>1000||LiveRefreshSeconds<1||LiveRefreshSeconds>60||MonteCarloRuns<100||MonteCarloRuns>2000||RealizedDrawdownAlert<0||WalkForwardFolds<2||WalkForwardFolds>5||RiskMinPositions<1||LookbackDays<1||LookbackDays>3650||RefreshSeconds<1||MagicFilter< -1||MinHourSamples<1||ValidationMinSamples<1||AsiaStart<0||AsiaStart>=LondonStart||LondonStart>=NewYorkStart||NewYorkStart>23)
      return INIT_PARAMETERS_INCORRECT;
   activeMagic=MagicFilter;
   activeLookback=LookbackDays;
   autoWeekendActive=AutoWeekend;
   dark=DarkTheme;
   Palette();
   LoadAliases();
   string pk="MXSA.pos."+IntegerToString(AccountInfoInteger(ACCOUNT_LOGIN))+"."+IntegerToString(ChartID());
   if(GlobalVariableCheck(pk+".x")&&GlobalVariableCheck(pk+".y"))
     {
      panelX=(int)GlobalVariableGet(pk+".x");
      panelY=(int)GlobalVariableGet(pk+".y");
     }
   lastConnected=(bool)TerminalInfoInteger(TERMINAL_CONNECTED);
   Scan();
   lastHistoryScan=GetTickCount64();
   ObserveEquity();
   Draw();
   if(ExportCSVOnStart)
      Export();
   oldMouseEvents=(bool)ChartGetInteger(0,CHART_EVENT_MOUSE_MOVE);
   oldScroll=(bool)ChartGetInteger(0,CHART_MOUSE_SCROLL);
   ChartSetInteger(0,CHART_EVENT_MOUSE_MOVE,true);
   if(!EventSetMillisecondTimer((int)MathMax(100,MathMin(1000,LiveFrameMs))))
     {
      Print("Timer setup failed: ",GetLastError());
      return INIT_FAILED;
     }
   return INIT_SUCCEEDED;
  }
//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
void FinishPanelDrag();
void PaintPanelDrag();
void OnDeinit(const int reason) {EventKillTimer();FinishPanelDrag();UnlockPanelScroll();ChartSetInteger(0,CHART_EVENT_MOUSE_MOVE,oldMouseEvents);ChartSetInteger(0,CHART_MOUSE_SCROLL,oldScroll);ObjectsDeleteAll(0,P);ChartRedraw();}
//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
void OnTimer()
  {
   if(dragging)
     {
      PaintPanelDrag();
      return;
     }
   ObserveEquity();
   bool connected=(bool)TerminalInfoInteger(TERMINAL_CONNECTED);
   bool changed=connected!=lastConnected;
   lastConnected=connected;
   if(changed&&!connected&&!MQLInfoInteger(MQL_TESTER))
     {
      valid=false;
      mcReady=false;
      mcMessage="";
      status="Disconnected: history marked unavailable";
      rebuildPage=true;
     }
   bool due=GetTickCount64()-lastHistoryScan>=(ulong)RefreshSeconds*1000;
   if(due||(changed&&connected))
     {
      Scan();
      if(botPage)
         rebuildPage=false;
      lastHistoryScan=GetTickCount64();
      CheckPerformanceAlert();
     }
   ulong now=GetTickCount64();
   if(!ReducedMotion&&!minimized&&!due&&!changed&&now/500!=(now-(ulong)MathMin(500,LiveFrameMs))/500)
     {
      PulseConnection();
     }
   if(due||changed||(livePage&&now-lastLiveDraw>=(ulong)MathMax(100,LiveFrameMs))||(botPage&&now-lastLiveDraw>=(ulong)LiveRefreshSeconds*1000))
     {
      lastLiveDraw=now;
      Draw();
     }
  }
// Move the existing controls as one redraw batch; never hide or recreate them.
bool BeginPanelDrag(int hx,int hy,int hw)
  {
   LockPanelScroll();
   ArrayResize(dragItems,0);
   int count=ObjectsTotal(0,0,-1);
   for(int i=0;i<count;i++)
     {
      string n=ObjectName(0,i,0,-1);
      if(StringFind(n,P)!=0)
         continue;
      int k=ArraySize(dragItems);
      if(ArrayResize(dragItems,k+1,256)!=k+1)
        {
         ArrayResize(dragItems,0);
         return false;
        }
      dragItems[k].name=n;
      dragItems[k].x=(int)ObjectGetInteger(0,n,OBJPROP_XDISTANCE);
      dragItems[k].y=(int)ObjectGetInteger(0,n,OBJPROP_YDISTANCE);
     }
   if(ArraySize(dragItems)==0)
      return false;
   dragOriginX=hx;
   dragOriginY=hy;
   dragWidth=hw;
   panelX=hx;
   panelY=hy;
   dragPaintX=hx;
   dragPaintY=hy;
   dragChartW=(int)ChartGetInteger(0,CHART_WIDTH_IN_PIXELS);
   dragChartH=(int)ChartGetInteger(0,CHART_HEIGHT_IN_PIXELS);
   dragging=true;
   lastDragDraw=0;
   return true;
  }
//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
void PaintPanelDrag()
  {
   if(!dragging||(panelX==dragPaintX&&panelY==dragPaintY))
      return;
   int dx=panelX-dragOriginX,dy=panelY-dragOriginY;
   for(int i=0;i<ArraySize(dragItems);i++)
     {
      ObjectSetInteger(0,dragItems[i].name,OBJPROP_XDISTANCE,dragItems[i].x+dx);
      ObjectSetInteger(0,dragItems[i].name,OBJPROP_YDISTANCE,dragItems[i].y+dy);
     }
   dragPaintX=panelX;
   dragPaintY=panelY;
   lastDragDraw=GetTickCount64();
   ChartRedraw();
  }
//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
void FinishPanelDrag()
  {
   if(!dragging)
      return;
   PaintPanelDrag();
   ArrayResize(dragItems,0);
   dragging=false;
   string pk="MXSA.pos."+IntegerToString(AccountInfoInteger(ACCOUNT_LOGIN))+"."+IntegerToString(ChartID());
   GlobalVariableSet(pk+".x",panelX);
   GlobalVariableSet(pk+".y",panelY);
  }
//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
void UpdateButtonHover(int mx,int my)
  {
   if(dragging||ReducedMotion)
      return;
   string found="";
// Only navigation and action buttons, excluding heatmap hour controls.
   string keys[]= {"theme","minimize","help","period","weekend","refresh","csv","clear","page","intel","livepage","botcenter","diagnostics","home","simulate","resetpeak","botprev","botnext","botcsv"};
   for(int i=0;i<ArraySize(keys);i++)
     {
      string n=P+keys[i];
      if(ObjectFind(0,n)<0)
         continue;
      int x=(int)ObjectGetInteger(0,n,OBJPROP_XDISTANCE),y=(int)ObjectGetInteger(0,n,OBJPROP_YDISTANCE);
      int w=(int)ObjectGetInteger(0,n,OBJPROP_XSIZE),h=(int)ObjectGetInteger(0,n,OBJPROP_YSIZE);
      if(mx>=x&&mx<x+w&&my>=y&&my<y+h)
        {
         found=n;
         break;
        }
     }
   if(found==hoverButton)
      return;
   if(hoverButton!=""&&ObjectFind(0,hoverButton)>=0&&hoverOriginal!=clrNONE)
      ObjectSetInteger(0,hoverButton,OBJPROP_BGCOLOR,hoverOriginal);
   hoverButton=found;
   hoverOriginal=clrNONE;
   if(found!="")
     {
      hoverOriginal=(color)ObjectGetInteger(0,found,OBJPROP_BGCOLOR);
      ObjectSetInteger(0,found,OBJPROP_BGCOLOR,dark?C'32,78,119':C'201,225,249');
     }
   ChartRedraw();
  }
//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
void OnChartEvent(const int id,const long &lparam,const double &dparam,const string &sparam)
  {
   if(id==CHARTEVENT_MOUSE_MOVE)
     {
      int mx=(int)lparam,my=(int)dparam;
      bool down=(StringToInteger(sparam)&1)!=0;
      bool wasDown=dragMouseDown;
      dragMouseDown=down;
      int hx=0,hy=0,hw=0;
      bool onHeader=false;
      if(!dragging&&DraggablePanel&&ObjectFind(0,P+"head")>=0)
        {
         hx=(int)ObjectGetInteger(0,P+"head",OBJPROP_XDISTANCE);
         hy=(int)ObjectGetInteger(0,P+"head",OBJPROP_YDISTANCE);
         hw=(int)ObjectGetInteger(0,P+"head",OBJPROP_XSIZE);
         onHeader=(mx>=hx&&mx<=hx+hw-(minimized?80:180)&&my>=hy&&my<hy+48);
        }
      if(!down)
        {
         FinishPanelDrag();
         // Keep scrolling disabled over the drag handle, restore it elsewhere.
         if(wasDown)
           {
            UnlockPanelScroll();
            return;
           }
         if(onHeader)
            LockPanelScroll();
         else
            UnlockPanelScroll();
         UpdateButtonHover(mx,my);
         return;
        }
      if(!DraggablePanel)
        {
         UnlockPanelScroll();
         return;
        }
      if(!dragging)
        {
         if(wasDown||!onHeader)
           {
            UnlockPanelScroll();
            return;
           }
         LockPanelScroll();
         dragX=mx-hx;
         dragY=my-hy;
         if(!BeginPanelDrag(hx,hy,hw))
           {
            UnlockPanelScroll();
            return;
           }
        }
      int nx=(int)MathMax(0,MathMin(mx-dragX,dragChartW-dragWidth));
      int ny=(int)MathMax(0,MathMin(my-dragY,dragChartH-(minimized?48:508)));
      panelX=nx;
      panelY=ny;
      ulong now=GetTickCount64();
      if(now-lastDragDraw<33)
         return;
      PaintPanelDrag();
      return;
     }
   if(id==CHARTEVENT_CHART_CHANGE)
     {
      if(dragging)
         return;
      long cw=ChartGetInteger(0,CHART_WIDTH_IN_PIXELS),ch=ChartGetInteger(0,CHART_HEIGHT_IN_PIXELS);
      if(cw==lastChartW&&ch==lastChartH)
         return;
      lastChartW=cw;
      lastChartH=ch;
      rebuildPage=true;
      Draw();
      return;
     }
   if(dragging)
      return;
   if(id==CHARTEVENT_OBJECT_ENDEDIT&&sparam==P+"botsearch")
     {
      centerSearch=ObjectGetString(0,sparam,OBJPROP_TEXT);
      botOffset=0;
      rebuildPage=true;
      Draw();
      return;
     }
   if(id==CHARTEVENT_OBJECT_ENDEDIT&&StringFind(sparam,P+"alias_")==0)
     {
      long m=StringToInteger(StringSubstr(sparam,StringLen(P+"alias_")));
      SetAlias(m,ObjectGetString(0,sparam,OBJPROP_TEXT));
      aliasStatus=SaveAliases()?"Alias saved":"Alias save failed";
      Draw();
      return;
     }
   if(id!=CHARTEVENT_OBJECT_CLICK)
      return;
   if(StringFind(sparam,P)==0 && ObjectGetInteger(0,sparam,OBJPROP_TYPE)==OBJ_BUTTON)
      ObjectSetInteger(0,sparam,OBJPROP_STATE,false);
   if(sparam==P+"minimize")
     {
      minimized=!minimized;
      rebuildPage=true;
      Draw();
      return;
     }
   if(sparam==P+"help")
     {
      helpPage=true;
      rebuildPage=true;
      Draw();
      return;
     }
   if(sparam==P+"diagnostics")
     {
      diagnosticsPage=true;
      botPage=false;
      livePage=false;
      rebuildPage=true;
      Draw();
      return;
     }
   if(sparam==P+"botcenter")
     {
      diagnosticsPage=false;
      botPage=true;
      livePage=false;
      rebuildPage=true;
      Draw();
      return;
     }
   if(sparam==P+"botsort")
     {
      centerProfitSort=!centerProfitSort;
      botOffset=0;
      rebuildPage=true;
      Draw();
      return;
     }
   if(sparam==P+"botall"||StringFind(sparam,P+"focus_")==0)
     {
      activeMagic=sparam==P+"botall"?MagicFilter:StringToInteger(StringSubstr(sparam,StringLen(P+"focus_")));
      centerSearch="";
      botOffset=0;
      for(int h=0;h<24;h++)
         excluded[h]=false;
      helpPage=false;
      diagnosticsPage=false;
      botPage=false;
      livePage=false;
      simulation=false;
      research=false;
      intelligence=false;
      analytics=false;
      Scan();
      lastHistoryScan=GetTickCount64();
      Draw();
      return;
     }
   if(sparam==P+"botprev"||sparam==P+"botnext")
     {
      botOffset+=(sparam==P+"botprev"?-7:7);
      rebuildPage=true;
      Draw();
      return;
     }
   if(sparam==P+"botcsv")
     {
      ExportCenter();
      ObjectSetInteger(0,sparam,OBJPROP_STATE,false);
      Draw();
      return;
     }
   if(sparam==P+"livepage")
     {
      livePage=true;
      for(int i=0;i<6;i++)
        {
         livePrevious[i]="";
         liveFlashUntil[i]=0;
        }
      rebuildPage=true;
      ObserveEquity();
      Draw();
     }
   else
      if(sparam==P+"home")
        {
         helpPage=false;
         diagnosticsPage=false;
         botPage=false;
         livePage=false;
         simulation=false;
         research=false;
         intelligence=false;
         analytics=false;
         ObjectsDeleteAll(0,P);
         Draw();
        }
      else
         if(sparam==P+"resetpeak")
           {
            equityObserved=false;
            ObserveEquity();
            ObjectSetInteger(0,sparam,OBJPROP_STATE,false);
            Draw();
           }
         else
            if(sparam==P+"page")
              {
               if(simulation)
                 {
                  simulation=false;
                  research=false;
                  intelligence=false;
                  analytics=false;
                 }
               else
                  if(research)
                    {
                     research=false;
                     intelligence=false;
                     analytics=false;
                     simulation=true;
                    }
                  else
                     if(intelligence)
                       {
                        intelligence=false;
                        analytics=false;
                        research=true;
                       }
                     else
                        if(analytics)
                          {
                           analytics=false;
                           intelligence=true;
                          }
                        else
                           analytics=true;
               ObjectsDeleteAll(0,P);
               Draw();
              }
            else
               if(sparam==P+"simulate")
                 {
                  mcReady=false;
                  mcMessage="RUNNING | Calculating bootstrap scenarios...";
                  rebuildPage=true;
                  Draw();
                  RunSimulation();
                  rebuildPage=true;
                  Draw();
                 }
               else
                  if(sparam==P+"intel")
                    {
                     intelligence=true;
                     analytics=false;
                     research=false;
                     ObjectsDeleteAll(0,P);
                     Draw();
                    }
                  else
                     if(sparam==P+"weekend")
                       {
                        autoWeekendActive=!autoWeekendActive;
                        Draw();
                       }
                     else
                        if(sparam==P+"period")
                          {
                           activeLookback=activeLookback<30?30:activeLookback<90?90:activeLookback<180?180:activeLookback<365?365:30;
                           Scan();
                           lastHistoryScan=GetTickCount64();
                           Draw();
                          }
                        else
                           if(sparam==P+"refresh")
                             {
                              ObjectSetInteger(0,sparam,OBJPROP_STATE,false);
                              Scan();
                              lastHistoryScan=GetTickCount64();
                              CheckPerformanceAlert();
                              Draw();
                             }
                           else
                              if(sparam==P+"csv")
                                {
                                 ObjectSetInteger(0,sparam,OBJPROP_STATE,false);
                                 Export();
                                }
                              else
                                 if(sparam==P+"theme")
                                   {
                                    ObjectSetInteger(0,sparam,OBJPROP_STATE,false);
                                    dark=!dark;
                                    Palette();
                                    rebuildPage=true;
                                    Draw();
                                   }
                                 else
                                    if(sparam==P+"clear")
                                      {
                                       ObjectSetInteger(0,sparam,OBJPROP_STATE,false);
                                       for(int h=0;h<24;h++)
                                          excluded[h]=false;
                                       mcReady=false;
                                       mcMessage="";
                                       rebuildPage=true;
                                       Draw();
                                      }
                                    else
                                       if(StringFind(sparam,P+"hour")==0)
                                         {
                                          int h=(int)StringToInteger(StringSubstr(sparam,StringLen(P+"hour")));
                                          if(h>=0&&h<24)
                                            {
                                             excluded[h]=!excluded[h];
                                             mcReady=false;
                                             mcMessage="";
                                             ObjectSetInteger(0,sparam,OBJPROP_STATE,false);
                                             Draw();
                                            }
                                         }
  }
//+------------------------------------------------------------------+
