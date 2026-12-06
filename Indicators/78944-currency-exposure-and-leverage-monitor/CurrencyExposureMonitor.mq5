//+------------------------------------------------------------------+
//|                                      CurrencyExposureMonitor.mq5 |
//|                             Copyright 2026, Radoslaw Karol Lubas |
//|                                            https://www.mql5.com  |
//+------------------------------------------------------------------+
// Splits every open position of the account into its currencies and
// shows the net exposure per currency in account money, the effective
// leverage of the account (gross notional / equity) and how much the
// account gains or loses when a currency rises by a chosen percentage.
// CFDs whose base and profit currency are the same (indices, shares,
// commodities) are shown as assets. Pending orders are not included.
// The layout follows the screen DPI, so the panel keeps its proportions
// on scaled displays.
// It never sends, modifies or closes orders.
#property copyright "Copyright 2026, Radoslaw Karol Lubas"
#property link      "https://www.mql5.com"
#property version   "1.00"
#property description "Net exposure per currency in account money, effective account leverage and currency sensitivity."
#property indicator_chart_window
#property indicator_buffers 0
#property indicator_plots   0

#include <Trade\AccountInfo.mqh>
#include <Trade\PositionInfo.mqh>
#include <ChartObjects\ChartObjectsTxtControls.mqh>

//--- object names start with "CEM_<slot>_": every copy of the indicator on a
//--- chart gets its own free slot, cleanup of one copy is one call. Slots are
//--- registered in temporary global variables, not by the objects, because a
//--- saved chart template or profile brings the objects back without a
//--- running copy; such frozen objects of unregistered slots are removed
#define CEM_PREFIX         "CEM_"
#define CEM_MAX_SLOTS      100      // copies of the indicator on one chart
#define CEM_MAX_TABLE      20       // upper limit for InpMaxRows
#define CEM_TEXT_ROWS      14       // header and footer text rows (5 + up to 9)
#define CEM_SENS_ROWS      3        // largest sensitivities shown
#define CEM_MAX_PARTS      8        // positions listed in a row tooltip
//--- pixel sizes below are for 96 DPI and are scaled by the screen DPI
#define CEM_MARGIN_PX      10       // panel distance from the chart corner
#define CEM_TEXT_X         8        // text indent inside the panel
#define CEM_TEXT_Y         6        // first row offset inside the panel
#define CEM_ROW_EM         1.45     // row height, x font height
#define CEM_GAP_PX         8        // gap between table columns
#define CEM_BAR_UNITS      12       // bar zone width = font size x this
#define CEM_NAME_CHARS     10       // width of the name column, characters
#define CEM_CHAR_EM        0.60     // Consolas advance width (0.55 em) plus a margin for
                                    // terminals without Consolas (e.g. Wine), which fall
                                    // back to wider fonts
#define CEM_BASE_DPI       96.0
#define CEM_MAX_RATES      32       // currencies cached per refresh
#define CEM_ZERO_MONEY     0.5      // smaller amounts round to zero: no sign, no bar
#define CEM_BAR_INSET      6        // bar height = row height - inset
#define CEM_BAR_MIN_H      4        // minimum bar height, pixels
#define CEM_BORDER_COLOR   clrSilver
#define CEM_AXIS_COLOR     clrGray
#define CEM_MUTED_COLOR    clrGray
#define CEM_LEV_OK_COLOR   clrForestGreen
#define CEM_LEV_WARN_COLOR clrDarkOrange
#define CEM_ALERT_COLOR    clrRed

//--- one row of the table: a currency or an asset
struct CemItem
  {
   string            name;
   double            net;     // signed exposure in account money: + long, - short
   bool              asset;   // CFD row, not split into currencies
   bool              account; // the account currency
   int               parts;   // positions contributing to the row
   string            tip;     // tooltip: positions behind the row
  };

//+------------------------------------------------------------------+
//| Inputs                                                           |
//+------------------------------------------------------------------+
input group "Scope"
input long             InpMagic            = -1;                // Magic number filter (-1 = all positions)
input group "Analysis"
input double           InpShockPct         = 1.0;               // Sensitivity: currency move, %
input double           InpLevWarn          = 10.0;              // Effective leverage warning level (x:1)
input double           InpLevHigh          = 20.0;              // Effective leverage high level (x:1)
input double           InpConcentrationPct = 50.0;              // Concentration warning, % of gross exposure
input bool             InpShowAccountCcy   = true;              // Show account currency row
input int              InpMaxRows          = 10;                // Maximum rows in the table
input group "Display"
input ENUM_BASE_CORNER InpCorner           = CORNER_LEFT_UPPER; // Panel corner
input int              InpFontSize         = 9;                 // Panel font size
input color            InpTextColor        = clrBlack;          // Panel text color
input color            InpPanelColor       = clrWhiteSmoke;     // Panel background color
input color            InpLongColor        = clrSeaGreen;       // Long exposure bar color
input color            InpShortColor       = clrCrimson;        // Short exposure bar color
input int              InpRefreshSec       = 1;                 // Refresh interval, seconds

//+------------------------------------------------------------------+
//| Globals                                                          |
//+------------------------------------------------------------------+
CAccountInfo          g_account;
CPositionInfo         g_position;
CChartObjectRectLabel g_panel;
CChartObjectRectLabel g_axis;
CChartObjectLabel     g_text[CEM_TEXT_ROWS];
CChartObjectLabel     g_names[CEM_MAX_TABLE];
CChartObjectLabel     g_values[CEM_MAX_TABLE];
CChartObjectRectLabel g_bars[CEM_MAX_TABLE];
CemItem g_items[];
int     g_order[];                 // indexes of g_items to show, largest |net| first
double  g_gross=0.0;               // sum of position notionals, account money
double  g_equity=0.0;
string  g_acc_ccy="";
int     g_positions=0;             // positions included
int     g_skipped=0;               // positions without usable quotes
int     g_fallback=0;              // positions valued from the broker's tick value
bool    g_alloc_failed=false;      // a row could not be stored (out of memory)
double  g_last_signature=-1.0;
string  g_prefix="";               // object name prefix of this copy
string  g_slot_var="";             // temporary global variable holding the slot
int     g_row_h=0;
int     g_panel_w=0,g_panel_h=0;
double  g_scale=1.0;               // screen DPI / 96: object distances are in pixels
double  g_char_px=0.0;             // width of one panel character, pixels
string  g_rate_ccy[];              // cache of CurrencyRate() for one refresh
double  g_rate_val[];

//+------------------------------------------------------------------+
//| Initialization                                                   |
//+------------------------------------------------------------------+
int OnInit()
  {
   if(InpShockPct<=0.0 || InpShockPct>100.0 || InpLevWarn<=0.0 || InpLevHigh<InpLevWarn ||
      InpConcentrationPct<=0.0 || InpConcentrationPct>100.0 || InpMaxRows<1 ||
      InpMaxRows>CEM_MAX_TABLE || InpFontSize<6 || InpRefreshSec<1)
     {
      Print("CurrencyExposureMonitor: invalid inputs (move 0-100 %, high level >= warning level, ",
            "concentration 0-100 %, rows 1-",CEM_MAX_TABLE,", font >= 6, refresh >= 1 s)");
      return(INIT_PARAMETERS_INCORRECT);
     }
   IndicatorSetString(INDICATOR_SHORTNAME,InpMagic>=0 ?
                      "Currency Exposure Monitor (magic "+IntegerToString(InpMagic)+")" :
                      "Currency Exposure Monitor");
   int dpi=TerminalInfoInteger(TERMINAL_SCREEN_DPI);
   g_scale=(dpi>0) ? dpi/CEM_BASE_DPI : 1.0;
   double em_px=InpFontSize*g_scale*CEM_BASE_DPI/72.0;  // font height at this DPI
   g_char_px=em_px*CEM_CHAR_EM;
   g_row_h=(int)MathCeil(em_px*CEM_ROW_EM);
   g_last_signature=-1.0;
   if(!EventSetTimer(InpRefreshSec))
     {
      Print("CurrencyExposureMonitor: timer failed, error ",GetLastError());
      return(INIT_FAILED);
     }
   g_prefix=FreePrefix();
   if(g_prefix=="")
     {
      Print("CurrencyExposureMonitor: no free slot (",CEM_MAX_SLOTS," copies on this chart)");
      return(INIT_FAILED);
     }
   RemoveFrozenObjects();
   Recalculate();
   return(INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
//| Name of the temporary global variable of a slot on this chart    |
//+------------------------------------------------------------------+
string SlotVar(const int slot)
  {
   return(CEM_PREFIX+IntegerToString(ChartID())+"_"+IntegerToString(slot));
  }

//+------------------------------------------------------------------+
//| Take and register the first slot no running copy holds           |
//+------------------------------------------------------------------+
string FreePrefix()
  {
   for(int k=0;k<CEM_MAX_SLOTS;k++)
     {
      string slot_var=SlotVar(k);
      if(GlobalVariableCheck(slot_var) || !GlobalVariableTemp(slot_var))
         continue;
      g_slot_var=slot_var;
      return(CEM_PREFIX+IntegerToString(k)+"_");
     }
   return("");
  }

//+------------------------------------------------------------------+
//| Objects of slots no running copy holds come from a saved         |
//| template or profile and show frozen numbers: remove them. A copy |
//| that has not started yet draws its panel again when it does      |
//+------------------------------------------------------------------+
void RemoveFrozenObjects()
  {
   for(int k=0;k<CEM_MAX_SLOTS;k++)
     {
      string prefix=CEM_PREFIX+IntegerToString(k)+"_";
      if(prefix==g_prefix || !GlobalVariableCheck(SlotVar(k)))
         ObjectsDeleteAll(0,prefix);
     }
  }

//+------------------------------------------------------------------+
//| Deinitialization                                                 |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   EventKillTimer();
   if(g_prefix!="")
      ObjectsDeleteAll(0,g_prefix);
   if(g_slot_var!="")
      GlobalVariableDel(g_slot_var);
   ChartRedraw();
  }

//+------------------------------------------------------------------+
//| No buffers: the work is done on the timer                        |
//+------------------------------------------------------------------+
int OnCalculate(const int rates_total,const int prev_calculated,const int begin,const double &price[])
  {
   return(rates_total);
  }

//+------------------------------------------------------------------+
//| Timer: positions on any symbol change the picture                |
//+------------------------------------------------------------------+
void OnTimer()
  {
   Recalculate();
  }

//+------------------------------------------------------------------+
//| Full refresh, skipped when nothing has changed                   |
//+------------------------------------------------------------------+
void Recalculate()
  {
//--- another program may delete all global variables: keep the slot taken
   if(g_slot_var!="" && !GlobalVariableCheck(g_slot_var))
      GlobalVariableTemp(g_slot_var);
//--- the panel was removed from outside (e.g. "delete all objects"):
//--- recreate everything, background first so it stays below the text.
//--- Only the panel is watched: the objects are hidden from the object
//--- list, so a single label disappearing alone is not a practical case
   if(g_panel.ChartId()!=-1 && ObjectFind(0,g_prefix+"panel")<0)
     {
      ObjectsDeleteAll(0,g_prefix);
      DetachAll();
      g_last_signature=-1.0;
     }
   double signature=StateSignature();
   if(signature==g_last_signature)
      return;
   g_last_signature=signature;
   CollectExposure();
   SortItems();
   DrawPanel();
   ChartRedraw();
  }

//+------------------------------------------------------------------+
//| One number that changes whenever an input of the calculation     |
//| changes: equity and every position with its current price and    |
//| tick value (the tick value follows the cross rate to the account)|
//+------------------------------------------------------------------+
double StateSignature()
  {
   double sig=g_account.Equity()*13.0+(double)g_account.Leverage()*17.0;
   int total=PositionsTotal();
   for(int i=0;i<total;i++)
     {
      if(!g_position.SelectByIndex(i))
         continue;
      double tick_value=SymbolInfoDouble(g_position.Symbol(),SYMBOL_TRADE_TICK_VALUE);
      sig+=(i+19.0)*((double)(g_position.Ticket()%100003)*3.0+g_position.Volume()*23.0+
                     g_position.PriceCurrent()*29.0+(int)g_position.PositionType()*31.0+tick_value*41.0);
     }
//--- conversion rates of the last refresh (a rate move alone is caught by the
//--- change of equity it causes; this keeps rows priced at the newest rates)
   int rates=ArraySize(g_rate_val);
   for(int k=0;k<rates;k++)
      sig+=g_rate_val[k]*(43.0+k);
   return(sig+total*37.0);
  }

//+------------------------------------------------------------------+
//| Rebuild the rows from all open positions (magic filter applied)  |
//+------------------------------------------------------------------+
void CollectExposure()
  {
   ArrayResize(g_items,0);
   g_gross=0.0;
   g_positions=0;
   g_skipped=0;
   g_fallback=0;
   g_alloc_failed=false;
   g_equity=g_account.Equity();
   g_acc_ccy=g_account.Currency();
   ArrayResize(g_rate_ccy,0);
   ArrayResize(g_rate_val,0);
   int total=PositionsTotal();
   for(int i=0;i<total;i++)
     {
      if(!g_position.SelectByIndex(i))
         continue;
      if(InpMagic>=0 && g_position.Magic()!=InpMagic)
         continue;
      AddPosition();
     }
  }

//+------------------------------------------------------------------+
//| Account money for one unit of the profit (quote) currency of a   |
//| tradable forex symbol, 0 = not usable. For forex calculation     |
//| modes the terminal converts the tick value reliably; it follows  |
//| the profit side of the quote, so it differs by about the spread  |
//+------------------------------------------------------------------+
double QuoteUnitRate(const string name)
  {
   long mode=SymbolInfoInteger(name,SYMBOL_TRADE_CALC_MODE);
   if(mode!=SYMBOL_CALC_MODE_FOREX && mode!=SYMBOL_CALC_MODE_FOREX_NO_LEVERAGE)
      return(0.0);
   if(SymbolInfoInteger(name,SYMBOL_TRADE_MODE)==SYMBOL_TRADE_MODE_DISABLED)
      return(0.0);
   double size=SymbolInfoDouble(name,SYMBOL_TRADE_TICK_SIZE);
   double value=SymbolInfoDouble(name,SYMBOL_TRADE_TICK_VALUE);
   double contract=SymbolInfoDouble(name,SYMBOL_TRADE_CONTRACT_SIZE);
   return((size>0.0 && value>0.0 && contract>0.0) ? value/(size*contract) : 0.0);
  }

//+------------------------------------------------------------------+
//| Account money for one unit of a currency, 0 = not available.     |
//| First a forex pair in Market Watch quoted in that currency, then |
//| a pair where it is the base (EUR, for example, is the base of    |
//| almost every pair): one unit of base = bid units of the quote.   |
//| The result is exact within the spread; which pair is found first |
//| depends on the Market Watch order                                |
//+------------------------------------------------------------------+
double CurrencyRate(const string ccy)
  {
   if(ccy==g_acc_ccy)
      return(1.0);
   int total=SymbolsTotal(true);
   for(int pass=0;pass<2;pass++)
      for(int i=0;i<total;i++)
        {
         string name=SymbolName(i,true);
         ENUM_SYMBOL_INFO_STRING side=(pass==0) ? SYMBOL_CURRENCY_PROFIT : SYMBOL_CURRENCY_BASE;
         if(SymbolInfoString(name,side)!=ccy)
            continue;
         double rate=QuoteUnitRate(name);
         if(pass==1)
            rate*=SymbolInfoDouble(name,SYMBOL_BID);
         if(rate>0.0 && MathIsValidNumber(rate))
            return(rate);
        }
   return(0.0);
  }

//+------------------------------------------------------------------+
//| CurrencyRate() cached for the current refresh                    |
//+------------------------------------------------------------------+
double CachedRate(const string ccy)
  {
   int n=ArraySize(g_rate_ccy);
   for(int i=0;i<n;i++)
      if(g_rate_ccy[i]==ccy)
         return(g_rate_val[i]);
   double rate=CurrencyRate(ccy);
   if(n<CEM_MAX_RATES && ArrayResize(g_rate_ccy,n+1)==n+1 && ArrayResize(g_rate_val,n+1)==n+1)
     {
      g_rate_ccy[n]=ccy;
      g_rate_val[n]=rate;
     }
   return(rate);
  }

//+------------------------------------------------------------------+
//| Notional of the selected position in account money. Futures:     |
//| volume x price / tick size x tick value (the tick value is per   |
//| contract there). Forex, CFDs and shares: volume x contract size  |
//| x price x rate of the profit currency, because brokers report    |
//| the tick value of CFDs inconsistently (MetaQuotes-Demo gives     |
//| XAUUSD a tenth of the real value); the tick value is only the    |
//| fallback when no rate is found. Bonds (priced in % of face       |
//| value) and collateral are skipped                                |
//+------------------------------------------------------------------+
bool PositionNotional(const string symbol,double &notional)
  {
   long mode=SymbolInfoInteger(symbol,SYMBOL_TRADE_CALC_MODE);
   if(mode==SYMBOL_CALC_MODE_EXCH_BONDS || mode==SYMBOL_CALC_MODE_EXCH_BONDS_MOEX ||
      mode==SYMBOL_CALC_MODE_SERV_COLLATERAL)
      return(false);
   double price=g_position.PriceCurrent();
   double volume=g_position.Volume();
   bool futures=(mode==SYMBOL_CALC_MODE_FUTURES || mode==SYMBOL_CALC_MODE_EXCH_FUTURES ||
                 mode==SYMBOL_CALC_MODE_EXCH_FUTURES_FORTS);
   double rate=futures ? 0.0 : CachedRate(SymbolInfoString(symbol,SYMBOL_CURRENCY_PROFIT));
   if(rate>0.0)
      notional=volume*SymbolInfoDouble(symbol,SYMBOL_TRADE_CONTRACT_SIZE)*price*rate;
   else
     {
      double size=SymbolInfoDouble(symbol,SYMBOL_TRADE_TICK_SIZE);
      double value=SymbolInfoDouble(symbol,SYMBOL_TRADE_TICK_VALUE);
      notional=(size>0.0) ? volume*price/size*value : 0.0;
      if(!futures)
         g_fallback++;
     }
   return(notional>0.0 && MathIsValidNumber(notional));
  }

//+------------------------------------------------------------------+
//| Split the selected position into legs: bought currency +N, sold  |
//| currency -N; same base and profit currency means an asset row    |
//+------------------------------------------------------------------+
void AddPosition()
  {
   string symbol=g_position.Symbol();
   double notional=0.0;
   if(!PositionNotional(symbol,notional))
     {
      g_skipped++;
      return;
     }
   double sign=(g_position.PositionType()==POSITION_TYPE_BUY) ? 1.0 : -1.0;
   string desc=StringFormat("%s %s %s",symbol,sign>0.0 ? "buy" : "sell",
                            VolumeText(symbol,g_position.Volume()));
   string base=SymbolInfoString(symbol,SYMBOL_CURRENCY_BASE);
   string profit=SymbolInfoString(symbol,SYMBOL_CURRENCY_PROFIT);
   g_positions++;
   g_gross+=notional;
   if(base!="" && base!=profit)
     {
      AddLeg(base,sign*notional,false,desc);
      AddLeg(profit,-sign*notional,false,desc);
     }
   else
      AddLeg(symbol,sign*notional,true,desc);
  }

//+------------------------------------------------------------------+
//| Volume with as many decimals as the volume step needs            |
//+------------------------------------------------------------------+
string VolumeText(const string symbol,const double volume)
  {
   double step=SymbolInfoDouble(symbol,SYMBOL_VOLUME_STEP);
   int digits=2;
   while(step>0.0 && digits<8 && MathAbs(step*MathPow(10,digits)-MathRound(step*MathPow(10,digits)))>1e-6)
      digits++;
   return(DoubleToString(volume,digits));
  }

//+------------------------------------------------------------------+
//| Row of a currency or asset, -1 when not created yet              |
//+------------------------------------------------------------------+
int FindItem(const string name,const bool asset)
  {
   int n=ArraySize(g_items);
   for(int i=0;i<n;i++)
      if(g_items[i].name==name && g_items[i].asset==asset)
         return(i);
   return(-1);
  }

//+------------------------------------------------------------------+
//| Add one leg to its row and to the row tooltip                    |
//+------------------------------------------------------------------+
void AddLeg(const string name,const double amount,const bool asset,const string desc)
  {
   int idx=FindItem(name,asset);
   if(idx<0)
     {
      idx=ArraySize(g_items);
      if(ArrayResize(g_items,idx+1,8)!=idx+1)
        {
         g_alloc_failed=true;
         return;
        }
      g_items[idx].name=name;
      g_items[idx].net=0.0;
      g_items[idx].asset=asset;
      g_items[idx].account=(!asset && name==g_acc_ccy);
      g_items[idx].parts=0;
      g_items[idx].tip=name+":";
     }
   g_items[idx].net+=amount;
   g_items[idx].parts++;
   if(g_items[idx].parts<=CEM_MAX_PARTS)
      g_items[idx].tip+=StringFormat(" %s (%s);",desc,FormatSigned(amount));
   else
      if(g_items[idx].parts==CEM_MAX_PARTS+1)
         g_items[idx].tip+=" ...";
  }

//+------------------------------------------------------------------+
//| Insert a row index keeping the array sorted by |net|, largest    |
//| first (a handful of rows: insertion is enough)                   |
//+------------------------------------------------------------------+
bool InsertByAbs(int &arr[],const int idx)
  {
   int k=ArraySize(arr);
   if(ArrayResize(arr,k+1,8)!=k+1)
      return(false);
   double a=MathAbs(g_items[idx].net);
   while(k>0 && MathAbs(g_items[arr[k-1]].net)<a)
     {
      arr[k]=arr[k-1];
      k--;
     }
   arr[k]=idx;
   return(true);
  }

//+------------------------------------------------------------------+
//| Rows to show, largest absolute exposure first                    |
//+------------------------------------------------------------------+
void SortItems()
  {
   ArrayResize(g_order,0);
   int n=ArraySize(g_items);
   for(int i=0;i<n;i++)
     {
      if(g_items[i].account && !InpShowAccountCcy)
         continue;
      if(!InsertByAbs(g_order,i))
        {
         g_alloc_failed=true;
         return;
        }
     }
  }

//+------------------------------------------------------------------+
//| Money with thousands separators and no sign                      |
//+------------------------------------------------------------------+
string FormatAbs(const double value,const int digits)
  {
   string s=DoubleToString(MathAbs(value),digits);
   int dot=StringFind(s,".");
   string int_part=(dot<0) ? s : StringSubstr(s,0,dot);
   string frac=(dot<0) ? "" : StringSubstr(s,dot);
   string out="";
   int len=StringLen(int_part);
   for(int i=0;i<len;i++)
     {
      if(i>0 && (len-i)%3==0)
         out+=",";
      out+=StringSubstr(int_part,i,1);
     }
   return(out+frac);
  }

//+------------------------------------------------------------------+
//| Money with an explicit sign; a value that rounds to zero has none |
//+------------------------------------------------------------------+
string FormatSigned(const double value,const int digits=0)
  {
   string body=FormatAbs(value,digits);
   if(StringToDouble(DoubleToString(MathAbs(value),digits))==0.0)
      return(body);
   return((value>0.0 ? "+" : "-")+body);
  }

//+------------------------------------------------------------------+
//| Pad a string with spaces on the right / on the left              |
//+------------------------------------------------------------------+
string PadRight(const string text,const int len)
  {
   string out=StringSubstr(text,0,len);
   while(StringLen(out)<len)
      out+=" ";
   return(out);
  }

//+------------------------------------------------------------------+
//| Left padding for right-aligned numbers                           |
//+------------------------------------------------------------------+
string PadLeft(const string text,const int len)
  {
   string out=text;
   while(StringLen(out)<len)
      out=" "+out;
   return(out);
  }

//+------------------------------------------------------------------+
//| Effective leverage as "23.6 : 1", "n/a" when equity is not > 0   |
//+------------------------------------------------------------------+
string LeverageText(color &clr)
  {
   clr=InpTextColor;
   if(g_equity<=0.0)
      return("n/a (equity <= 0)");
   double lev=g_gross/g_equity;
   clr=(lev>=InpLevHigh) ? CEM_ALERT_COLOR : (lev>=InpLevWarn ? CEM_LEV_WARN_COLOR : CEM_LEV_OK_COLOR);
   string text=StringFormat(lev<1.0 ? "%.2f : 1" : "%.1f : 1",lev);
   long broker=g_account.Leverage();
   if(broker>0)
      text+="   (broker 1:"+IntegerToString(broker)+")";
   return(text);
  }

//+------------------------------------------------------------------+
//| Append one text row with its color                               |
//+------------------------------------------------------------------+
void AddText(string &rows[],color &colors[],const string text,const color clr)
  {
   int n=ArraySize(rows);
   if(n>=CEM_TEXT_ROWS || ArraySize(colors)!=n || ArrayResize(rows,n+1)!=n+1)
      return;
   if(ArrayResize(colors,n+1)!=n+1)
     {
      ArrayResize(rows,n);
      return;
     }
   rows[n]=text;
   colors[n]=clr;
  }

//+------------------------------------------------------------------+
//| Rows above the table: account, gross exposure, leverage          |
//+------------------------------------------------------------------+
void BuildHeader(string &rows[],color &colors[])
  {
   string title="Currency Exposure & Leverage";
   if(InpMagic>=0)
      title+=" (magic "+IntegerToString(InpMagic)+")";
   AddText(rows,colors,title,InpTextColor);
   AddText(rows,colors,StringFormat("Equity %s%s %s   Positions %d",g_equity<0.0 ? "-" : "",
                                    FormatAbs(g_equity,2),g_acc_ccy,g_positions),InpTextColor);
   if(g_positions==0 && g_skipped==0)
     {
      AddText(rows,colors,InpMagic>=0 ? "No open positions with this magic number" : "No open positions",InpTextColor);
      return;
     }
   AddText(rows,colors,"Gross exposure      "+FormatAbs(g_gross,0)+" "+g_acc_ccy,InpTextColor);
   color lev_clr=InpTextColor;
   string lev=LeverageText(lev_clr);
   AddText(rows,colors,"Effective leverage  "+lev,lev_clr);
   AddText(rows,colors,"Net exposure ("+g_acc_ccy+"), largest first:",InpTextColor);
  }

//+------------------------------------------------------------------+
//| The largest sensitivities: change of account money when a        |
//| currency or asset rises by InpShockPct against the account       |
//| currency (linear, other rates unchanged)                         |
//+------------------------------------------------------------------+
void BuildSensitivity(string &rows[],color &colors[])
  {
   int top[];
   int n=ArraySize(g_items);
   for(int i=0;i<n;i++)
     {
      if(g_items[i].account || MathAbs(g_items[i].net)<CEM_ZERO_MONEY)
         continue;
      if(!InsertByAbs(top,i))
        {
         g_alloc_failed=true;
         return;
        }
     }
   int shown=MathMin(ArraySize(top),CEM_SENS_ROWS);
   if(shown==0)
      return;
   AddText(rows,colors,StringFormat("If one rises %.1f%% against %s:",InpShockPct,g_acc_ccy),InpTextColor);
   for(int r=0;r<shown;r++)
     {
      double impact=g_items[top[r]].net*InpShockPct/100.0;
      string pct=(g_equity>0.0) ? StringFormat(" (%s%% of equity)",FormatSigned(impact/g_equity*100.0,1)) : "";
      AddText(rows,colors,"  "+PadRight(g_items[top[r]].name,CEM_NAME_CHARS)+" "+
              FormatSigned(impact,0)+" "+g_acc_ccy+pct,impact<0.0 ? InpShortColor : InpLongColor);
     }
  }

//+------------------------------------------------------------------+
//| Rows below the table: hidden rows, sensitivity, skipped          |
//+------------------------------------------------------------------+
void BuildFooter(string &rows[],color &colors[],const int shown)
  {
   int hidden=ArraySize(g_order)-shown;
   if(hidden>0)
      AddText(rows,colors,StringFormat("+%d more (smaller)",hidden),CEM_MUTED_COLOR);
   BuildSensitivity(rows,colors);
   if(g_skipped>0)
      AddText(rows,colors,StringFormat("Skipped: %d position(s) without usable prices",g_skipped),CEM_LEV_WARN_COLOR);
   if(g_fallback>0)
      AddText(rows,colors,StringFormat("%d position(s) valued from tick value (no forex rate)",g_fallback),CEM_MUTED_COLOR);
   if(g_alloc_failed)
      AddText(rows,colors,"Out of memory: some rows are missing",CEM_ALERT_COLOR);
  }

//+------------------------------------------------------------------+
//| Right part of a table row: amount, side and share of gross.      |
//| Returns the number of rows prepared (0 when out of memory)       |
//+------------------------------------------------------------------+
int BuildValues(string &values[],color &colors[],const int shown)
  {
   string money[];
   int width=0;
   if(ArrayResize(money,shown)!=shown || ArrayResize(values,shown)!=shown ||
      ArrayResize(colors,shown)!=shown)
     {
      g_alloc_failed=true;
      ArrayResize(values,0);
      ArrayResize(colors,0);
      return(0);
     }
   for(int r=0;r<shown;r++)
     {
      money[r]=FormatSigned(g_items[g_order[r]].net,0);
      width=MathMax(width,StringLen(money[r]));
     }
   for(int r=0;r<shown;r++)
     {
      CemItem item=g_items[g_order[r]];
      double share=(g_gross>0.0) ? MathAbs(item.net)/g_gross*100.0 : 0.0;
      string side=(item.net>=CEM_ZERO_MONEY) ? "LONG " : (item.net<=-CEM_ZERO_MONEY ? "SHORT" : "FLAT ");
      bool warn=!item.account && share>InpConcentrationPct;
      values[r]=PadLeft(money[r],width)+"  "+(item.account ? "(account)" :
                side+StringFormat(" %3.0f%%",share)+(warn ? " (!)" : ""));
      colors[r]=item.account ? CEM_MUTED_COLOR : (warn ? CEM_ALERT_COLOR : InpTextColor);
     }
   return(shown);
  }

//+------------------------------------------------------------------+
//| A 96-DPI pixel size scaled to the screen: label fonts are given  |
//| in points and grow with the DPI, object distances do not         |
//+------------------------------------------------------------------+
int Px(const double pixels_96dpi)
  {
   return((int)MathRound(pixels_96dpi*g_scale));
  }

//+------------------------------------------------------------------+
//| Text width in pixels: Consolas is monospaced, so the width is    |
//| the character count times the advance width at the screen DPI    |
//+------------------------------------------------------------------+
int TextPx(const string text)
  {
   return((int)MathCeil(StringLen(text)*g_char_px));
  }

//+------------------------------------------------------------------+
//| Widest string of an array, pixels                                |
//+------------------------------------------------------------------+
int MaxPx(const string &rows[])
  {
   int width=0;
   int n=ArraySize(rows);
   for(int i=0;i<n;i++)
      width=MathMax(width,TextPx(rows[i]));
   return(width);
  }

//+------------------------------------------------------------------+
//| Panel coordinates for the chosen corner (objects anchored at the |
//| upper-left point, so right/lower corners are mirrored)           |
//+------------------------------------------------------------------+
int CornerX(const int local_x)
  {
   bool right=(InpCorner==CORNER_RIGHT_UPPER || InpCorner==CORNER_RIGHT_LOWER);
   return(right ? Px(CEM_MARGIN_PX)+g_panel_w-local_x : Px(CEM_MARGIN_PX)+local_x);
  }

//+------------------------------------------------------------------+
//| Vertical counterpart of CornerX                                  |
//+------------------------------------------------------------------+
int CornerY(const int local_y)
  {
   bool lower=(InpCorner==CORNER_LEFT_LOWER || InpCorner==CORNER_RIGHT_LOWER);
   return(lower ? Px(CEM_MARGIN_PX)+g_panel_h-local_y : Px(CEM_MARGIN_PX)+local_y);
  }

//+------------------------------------------------------------------+
//| Create a label on first use                                      |
//+------------------------------------------------------------------+
bool EnsureLabel(CChartObjectLabel &obj,const string name)
  {
   if(obj.ChartId()==-1)
     {
      if(!obj.Create(0,name,0,0,0))
         return(false);
      obj.Font("Consolas");
      obj.Anchor(ANCHOR_LEFT_UPPER);
      obj.Selectable(false);
      obj.Z_Order(1);
      obj.SetInteger(OBJPROP_HIDDEN,true);
     }
   return(true);
  }

//+------------------------------------------------------------------+
//| Create a rectangle label on first use; the panel background      |
//| keeps the lowest z-order so row tooltips win                     |
//+------------------------------------------------------------------+
bool EnsureRect(CChartObjectRectLabel &obj,const string name,const long z_order)
  {
   if(obj.ChartId()==-1)
     {
      if(!obj.Create(0,name,0,0,0,1,1))
         return(false);
      obj.BorderType(BORDER_FLAT);
      obj.Selectable(false);
      obj.Z_Order(z_order);
      obj.SetInteger(OBJPROP_HIDDEN,true);
     }
   return(true);
  }

//+------------------------------------------------------------------+
//| Place a text label; an empty tooltip hides the default one       |
//+------------------------------------------------------------------+
void PutLabel(CChartObjectLabel &obj,const string name,const int lx,const int ly,
              const string text,const color clr,const string tip)
  {
   if(!EnsureLabel(obj,name))
      return;
   obj.Corner(InpCorner);
   obj.FontSize(InpFontSize);
   obj.X_Distance(CornerX(lx));
   obj.Y_Distance(CornerY(ly));
   obj.Color(clr);
   obj.Description(text);
   obj.SetString(OBJPROP_TOOLTIP,tip=="" ? "\n" : tip);
  }

//+------------------------------------------------------------------+
//| Place a filled rectangle (panel background, bar, zero axis)      |
//+------------------------------------------------------------------+
void PutRect(CChartObjectRectLabel &obj,const string name,const int lx,const int ly,
             const int w,const int h,const color fill,const color border,const string tip,
             const long z_order=1)
  {
   if(!EnsureRect(obj,name,z_order))
      return;
   obj.Corner(InpCorner);
   obj.X_Distance(CornerX(lx));
   obj.Y_Distance(CornerY(ly));
   obj.X_Size(w);
   obj.Y_Size(h);
   obj.BackColor(fill);
   obj.Color(border);
   obj.SetString(OBJPROP_TOOLTIP,tip=="" ? "\n" : tip);
  }

//+------------------------------------------------------------------+
//| Forget every object (they were just deleted from the chart)      |
//+------------------------------------------------------------------+
void DetachAll()
  {
   g_panel.Detach();
   g_axis.Detach();
   for(int i=0;i<CEM_TEXT_ROWS;i++)
      g_text[i].Detach();
   for(int i=0;i<CEM_MAX_TABLE;i++)
     {
      g_names[i].Detach();
      g_values[i].Detach();
      g_bars[i].Detach();
     }
  }

//+------------------------------------------------------------------+
//| Remove an object that is not needed now                          |
//+------------------------------------------------------------------+
void HideObject(CChartObject &obj)
  {
   if(obj.ChartId()!=-1)
      obj.Delete();
  }

//+------------------------------------------------------------------+
//| One table row: name, bar from the zero axis and the amount       |
//+------------------------------------------------------------------+
void DrawTableRow(const int r,const int y,const int x_bar,const int bar_w,const double max_abs,
                  const string value,const color value_clr)
  {
   CemItem item=g_items[g_order[r]];
   string id=IntegerToString(r);
   color name_clr=item.account ? CEM_MUTED_COLOR : InpTextColor;
   PutLabel(g_names[r],g_prefix+"name_"+id,Px(CEM_TEXT_X),y,PadRight(item.name,CEM_NAME_CHARS),name_clr,item.tip);
   int half=bar_w/2;
   int len=(max_abs>0.0) ? (int)MathRound(MathAbs(item.net)/max_abs*half) : 0;
   if(len<1 && MathAbs(item.net)>=CEM_ZERO_MONEY)
      len=1;
   int bar_h=MathMax(g_row_h-Px(CEM_BAR_INSET),Px(CEM_BAR_MIN_H));
   if(len>0)
     {
      color fill=item.account ? CEM_MUTED_COLOR : (item.net>0.0 ? InpLongColor : InpShortColor);
      int lx=(item.net>0.0) ? x_bar+half : x_bar+half-len;
      PutRect(g_bars[r],g_prefix+"bar_"+id,lx,y+(g_row_h-bar_h)/2,len,bar_h,fill,fill,item.tip);
     }
   else
      HideObject(g_bars[r]);
   PutLabel(g_values[r],g_prefix+"value_"+id,x_bar+bar_w+Px(CEM_GAP_PX),y,value,value_clr,item.tip);
  }

//+------------------------------------------------------------------+
//| Table of rows with bars around a zero axis; returns the next y   |
//+------------------------------------------------------------------+
int DrawTable(int y,const int shown,const string &values[],const color &colors[],
              const int name_w,const int bar_w)
  {
   double max_abs=0.0;
   for(int r=0;r<shown;r++)
      max_abs=MathMax(max_abs,MathAbs(g_items[g_order[r]].net));
   int x_bar=Px(CEM_TEXT_X)+name_w+Px(CEM_GAP_PX);
   int top=y;
   for(int r=0;r<CEM_MAX_TABLE;r++)
     {
      if(r>=shown)
        {
         HideObject(g_names[r]);
         HideObject(g_bars[r]);
         HideObject(g_values[r]);
         continue;
        }
      DrawTableRow(r,y,x_bar,bar_w,max_abs,values[r],colors[r]);
      y+=g_row_h;
     }
   if(shown>0)
      PutRect(g_axis,g_prefix+"axis",x_bar+bar_w/2,top,MathMax(Px(1),1),y-top,CEM_AXIS_COLOR,CEM_AXIS_COLOR,"");
   else
      HideObject(g_axis);
   return(y);
  }

//+------------------------------------------------------------------+
//| Text rows from index first on; returns the next free label index |
//+------------------------------------------------------------------+
int DrawTextRows(const int first,int &y,const string &rows[],const color &colors[])
  {
   int t=first;
   int n=MathMin(ArraySize(rows),ArraySize(colors));
   for(int i=0;i<n && t<CEM_TEXT_ROWS;i++,t++)
     {
      PutLabel(g_text[t],g_prefix+"text_"+IntegerToString(t),Px(CEM_TEXT_X),y,rows[i],colors[i],"");
      y+=g_row_h;
     }
   return(t);
  }

//+------------------------------------------------------------------+
//| Whole panel, sized to its content                                |
//+------------------------------------------------------------------+
void DrawPanel()
  {
   string head[],foot[],values[];
   color head_clr[],foot_clr[],value_clr[];
   BuildHeader(head,head_clr);
   bool table=(g_positions>0 || g_skipped>0);
   int shown=BuildValues(values,value_clr,table ? MathMin(ArraySize(g_order),InpMaxRows) : 0);
   if(table)
      BuildFooter(foot,foot_clr,shown);
   int name_w=TextPx(PadRight("W",CEM_NAME_CHARS));
   int bar_w=Px(InpFontSize*CEM_BAR_UNITS);
   int table_w=(shown>0) ? name_w+2*Px(CEM_GAP_PX)+bar_w+MaxPx(values) : 0;
   g_panel_w=MathMax(MathMax(MaxPx(head),MaxPx(foot)),table_w)+2*Px(CEM_TEXT_X);
   g_panel_h=(ArraySize(head)+shown+ArraySize(foot))*g_row_h+2*Px(CEM_TEXT_Y);
   PutRect(g_panel,g_prefix+"panel",0,0,g_panel_w,g_panel_h,InpPanelColor,CEM_BORDER_COLOR,"",0);
   int y=Px(CEM_TEXT_Y);
   int t=DrawTextRows(0,y,head,head_clr);
   y=DrawTable(y,shown,values,value_clr,name_w,bar_w);
   t=DrawTextRows(t,y,foot,foot_clr);
   for(;t<CEM_TEXT_ROWS;t++)
      HideObject(g_text[t]);
  }
//+------------------------------------------------------------------+
