
#property strict
#property version   "1.03"
#property description "RSI TOP AND BOTTOM SCALP"
#property indicator_separate_window
#property indicator_minimum 0.0
#property indicator_maximum 100.0
#property indicator_buffers 25
#property indicator_plots   23

// Fix plot-to-buffer mapping at compile time. The first two plots use
// two buffers each (DRAW_FILLING); all remaining plots use one buffer.
#property indicator_type1  DRAW_FILLING
#property indicator_type2  DRAW_FILLING
#property indicator_type3  DRAW_LINE
#property indicator_type4  DRAW_LINE
#property indicator_type5  DRAW_LINE
#property indicator_type6  DRAW_LINE
#property indicator_type7  DRAW_LINE
#property indicator_type8  DRAW_LINE
#property indicator_type9  DRAW_LINE
#property indicator_type10 DRAW_LINE
#property indicator_type11 DRAW_LINE
#property indicator_type12 DRAW_LINE
#property indicator_type13 DRAW_LINE
#property indicator_type14 DRAW_NONE
#property indicator_type15 DRAW_NONE
#property indicator_type16 DRAW_NONE
#property indicator_type17 DRAW_NONE
#property indicator_type18 DRAW_NONE
#property indicator_type19 DRAW_NONE
#property indicator_type20 DRAW_NONE
#property indicator_type21 DRAW_NONE
#property indicator_type22 DRAW_NONE
#property indicator_type23 DRAW_NONE

//--- input enums
enum ENUM_PRICE_SOURCE
  {
   SRC_CLOSE=0,          // Close
   SRC_OPEN,             // Open
   SRC_HIGH,             // High
   SRC_LOW,              // Low
   SRC_HL2,              // HL2
   SRC_HLC3,             // HLC3
   SRC_OHLC4,            // OHLC4
   SRC_HLCC4             // HLCC4
  };

enum ENUM_ENTRY_LINE_TYPE
  {
   LINE_EMA=0,             // EMA
   LINE_SMA,               // SMA
   LINE_WMA,               // WMA
   LINE_RMA_SMMA,          // RMA / SMMA
   LINE_VWMA,              // VWMA
   LINE_HMA,               // HMA
   LINE_DEMA,              // DEMA
   LINE_TEMA,              // TEMA
   LINE_ZLEMA,             // ZLEMA
   LINE_KAMA,              // KAMA
   LINE_KALMAN,            // Kalman
   LINE_ALMA,              // ALMA
   LINE_KIJUN              // Kijun
  };

enum ENUM_SIGNAL_DISPLAY
  {
   SIGNAL_NONE=0,          // None (Background Only)
   SIGNAL_FIRST,           // First Signal Only
   SIGNAL_SECOND,          // Second Signal Only
   SIGNAL_BOTH             // Both
  };

enum ENUM_ICON_SIZE_MODE
  {
   ICON_SMALL=0,           // Small
   ICON_NORMAL             // Normal
  };

enum ENUM_HIGHLIGHT_MODE
  {
   HIGHLIGHT_OFF=0,        // Off
   HIGHLIGHT_RSI,          // RSI Pane Only
   HIGHLIGHT_RSI_CHART     // RSI Pane + Chart
  };

//--- RSI SETTINGS
input group "RSI Settings"
input int             InpRSILength = 14;              // RSI Length
input ENUM_PRICE_SOURCE  InpRSISource = SRC_CLOSE;     // RSI Source

//--- EXTREME LEVELS
input group "Extreme Levels"
input double InpUpperExtreme = 70.0;                  // Upper Extreme
input double InpLowerExtreme = 30.0;                  // Lower Extreme

//--- COOLING LEVELS
input group "Cooling Levels"
input double InpUpperCoolLevel = 65.0;                // Upper Cooling Level
input double InpLowerCoolLevel = 35.0;                // Lower Cooling Level

//--- SECOND PEAK / BOTTOM SETTINGS
input group "Second Peak / Bottom"
input double InpUpperRetestMin   = 68.0;              // Second Peak Re-Entry Minimum
input double InpLowerRetestMax   = 32.0;              // Second Bottom Re-Entry Maximum
input double InpMinLowerHighGap  = 0.3;               // Min Lower High / Higher Low Gap
input int    InpPeakStrength     = 1;                 // Peak / Bottom Strength (1..3)

//--- SETUP INVALIDATION
input group "Setup Invalidation"
input bool   InpUseMidlineAbort  = false;             // Abort on Midline Cross
input double InpBearishAbortLevel= 50.0;              // Bearish Abort Level (RSI <=)
input double InpBullishAbortLevel= 50.0;              // Bullish Abort Level (RSI >=)
input int    InpMaxSearchBars    = 40;                // Max Search Bars (0 = off)

//--- SIGNAL CONFIRMATION
input group "Signal Confirmation"
input int  InpConfirmBars        = 1;                 // Reversal Confirmation Bars (1..5)
input bool InpRequireBarClose    = true;              // Confirm Signals on Bar Close

//--- ENTRY CONFIRMATION LINE
input group "Entry Confirmation"
input bool                 InpUseEntryConfirmation = true;       // Use Price Entry Confirmation
input double               InpFastBodyPercent      = 50.0;       // Body Beyond Line %
input ENUM_ENTRY_LINE_TYPE InpEntryLineType        = LINE_KIJUN; // Confirmation Line
input int                  InpEntryLineLength      = 34;         // Line Length
input ENUM_PRICE_SOURCE       InpEntryLineSource      = SRC_CLOSE;// Line Source
input double               InpALMAOffset           = 0.85;       // ALMA Offset
input double               InpALMASigma            = 6.0;        // ALMA Sigma
input double               InpKalmanProcessNoise   = 0.01;       // Kalman Process Noise
input double               InpKalmanMeasurementNoise=0.10;       // Kalman Measurement Noise
input int                  InpEntryWindowBars      = 40;         // Entry Search Window
input color                InpEntryBullColor       = C'45,210,125'; // Long Arrow Color
input color                InpEntryBearColor       = C'235,75,85';  // Short Arrow Color
input color                InpEntryLineColor       = C'105,145,255';// Line Color

//--- TRADE PARAMETERS
input group "Trade Parameters"
input bool InpShowTradeParameters = true;             // Show Trade Markup (SL / 1R / 2R)
input int  InpTradeProjectionBars = 18;               // Trade Level Length (1..20)

//--- DISPLAY SETTINGS
input group "Display"
input ENUM_SIGNAL_DISPLAY InpSignalDisplay          = SIGNAL_BOTH;       // Signal Display
input ENUM_ICON_SIZE_MODE InpIconSizeMode           = ICON_NORMAL;       // Icon Size
input bool                InpShowSecondSignalOnChart= true;              // Show Second Signal on Price Chart
input ENUM_HIGHLIGHT_MODE InpHighlightMode          = HIGHLIGHT_RSI;     // Highlight From First Extreme

//--- MT5 alerts (off by default)
input group "MT5 Alerts"
input bool InpEnablePopupAlerts = false;              // Enable MT5 popup alerts

//--- indicator colors
#define RSL_BLUE   C'105,145,255'
#define RSL_RED    C'242,54,69'
#define RSL_LIME   C'0,230,118'
#define RSL_GREEN  C'76,175,80'
#define RSL_ORANGE C'255,152,0'
#define RSL_TEAL   C'8,153,129'

const double PEAK_TOLERANCE = 0.3;
const double TIGHT_STOP_ATR  = 2.0;

//--- indicator buffers
// plot 0: sell fill
 double SellFillTop[];
 double SellFillBottom[];
// plot 1: buy fill
 double BuyFillTop[];
 double BuyFillBottom[];
// plot 2..12
 double RSIBuffer[];
 double UpperExtremeBuffer[];
 double LowerExtremeBuffer[];
 double UpperCoolBuffer[];
 double LowerCoolBuffer[];
 double UpperRetestBuffer[];
 double LowerRetestBuffer[];
 double BearAbortBuffer[];
 double BullAbortBuffer[];
 double MaxSecondPeakBuffer[];
 double MinSecondBottomBuffer[];
// plot 13..16 signal data (objects provide the signal glyphs)
 double FirstSellSignalBuffer[];
 double FirstBuySignalBuffer[];
 double SecondSellSignalBuffer[];
 double SecondBuySignalBuffer[];
// plot 17..22 data-window / EA-readable outputs
 double SellStateBuffer[];
 double BuyStateBuffer[];
 double FirstSellPeakBuffer[];
 double FirstBuyBottomBuffer[];
 double ConfirmedShortBuffer[];
 double ConfirmedLongBuffer[];

//--- cached chronological data for redraw-on-scroll
 datetime gTime[];
 double   gHigh[];
 double   gLow[];
 double   gATR[];
 double   gEntryLine[];
 double   gRSI[];
 bool     gSellActive[];
 bool     gBuyActive[];
 bool     gFirstSellSignal[];
 bool     gFirstBuySignal[];
 bool     gSecondSellSignal[];
 bool     gSecondBuySignal[];
 bool     gConfirmedShort[];
 bool     gConfirmedLong[];
 double   gConfirmedShortPrice[];
 double   gConfirmedLongPrice[];
 int      gConfirmedShortStopBar[];
 int      gConfirmedLongStopBar[];
 double   gConfirmedShortStop[];
 double   gConfirmedLongStop[];
 int      gBars=0;
int      gLastFirstVisible=-1;
int      gLastVisibleBars=-1;
datetime gLastOverlayBarTime=0;
bool     gLastOverlaySellActive=false;
bool     gLastOverlayBuyActive=false;

string gShortName="RSL TOP AND BOTTOM SCALP";
string gPrefix="RSLTopBottomScalp_";
datetime gLastRetestSellAlert=0;
datetime gLastRetestBuyAlert=0;
datetime gLastEntrySellAlert=0;
datetime gLastEntryBuyAlert=0;

//+------------------------------------------------------------------+
//| Helpers                                                          |
//+------------------------------------------------------------------+
bool IsNA(const double v)
  {
   return(v==EMPTY_VALUE || !MathIsValidNumber(v));
  }

double MinTickSize()
  {
   double tick=SymbolInfoDouble(_Symbol,SYMBOL_TRADE_TICK_SIZE);
   return (tick>0.0 ? tick : _Point);
  }

int ClampInt(int v,int lo,int hi)
  {
   if(v<lo) return lo;
   if(v>hi) return hi;
   return v;
  }

int MaxInt(const int a,const int b) { return (a>b ? a : b); }
int MinInt(const int a,const int b) { return (a<b ? a : b); }

// Market/Strategy Tester optimization:
// Chart objects are purely visual. They are unnecessary in non-visual tester runs
// and can make MQL5 Market validation time out when thousands are created.
bool AllowVisualObjects()
  {
   if((bool)MQLInfoInteger(MQL_TESTER) && !(bool)MQLInfoInteger(MQL_VISUAL_MODE))
      return false;
   return true;
  }

color BlendColor(const color background,const color foreground,const double opacity)
  {
   double a=MathMax(0.0,MathMin(1.0,opacity));
   uint bg=(uint)background;
   uint fg=(uint)foreground;
   int br=(int)(bg & 0xFF);
   int bgc=(int)((bg>>8)&0xFF);
   int bb=(int)((bg>>16)&0xFF);
   int fr=(int)(fg & 0xFF);
   int fgc=(int)((fg>>8)&0xFF);
   int fb=(int)((fg>>16)&0xFF);
   int r=(int)MathRound(br*(1.0-a)+fr*a);
   int g=(int)MathRound(bgc*(1.0-a)+fgc*a);
   int b=(int)MathRound(bb*(1.0-a)+fb*a);
   return (color)(r | (g<<8) | (b<<16));
  }

void SetBufferSeries(double &buffer[])
  {
   ArraySetAsSeries(buffer,true);
  }

void ClearBuffer(double &buffer[])
  {
   ArrayInitialize(buffer,EMPTY_VALUE);
  }

void ClearRecentBuffer(double &buffer[],const int count,const double value)
  {
   int limit=MinInt(ArraySize(buffer),count);
   for(int i=0;i<limit;i++)
      buffer[i]=value;
  }

double SourceValue(const ENUM_PRICE_SOURCE source,const double o,const double h,const double l,const double c)
  {
   switch(source)
     {
      case SRC_OPEN:  return o;
      case SRC_HIGH:  return h;
      case SRC_LOW:   return l;
      case SRC_HL2:   return (h+l)/2.0;
      case SRC_HLC3:  return (h+l+c)/3.0;
      case SRC_OHLC4: return (o+h+l+c)/4.0;
      case SRC_HLCC4: return (h+l+2.0*c)/4.0;
      case SRC_CLOSE:
      default:          return c;
     }
  }

void CalcSMA(const double &src[],const int n,const int len,double &out[])
  {
   ArrayResize(out,n);
   ArrayInitialize(out,EMPTY_VALUE);
   if(len<=0) return;
   double sum=0.0;
   int valid=0;
   for(int i=0;i<n;i++)
     {
      if(!IsNA(src[i])) { sum+=src[i]; valid++; }
      if(i>=len && !IsNA(src[i-len])) { sum-=src[i-len]; valid--; }
      if(i>=len-1 && valid==len) out[i]=sum/len;
     }
  }

void CalcEMA(const double &src[],const int n,const int len,double &out[])
  {
   ArrayResize(out,n);
   ArrayInitialize(out,EMPTY_VALUE);
   if(len<=0) return;
   double alpha=2.0/(len+1.0);
   double prev=EMPTY_VALUE;
   for(int i=0;i<n;i++)
     {
      if(IsNA(src[i]))
        {
         out[i]=IsNA(prev)?EMPTY_VALUE:prev;
         continue;
        }
      if(IsNA(prev)) prev=src[i];
      else prev=alpha*src[i]+(1.0-alpha)*prev;
      out[i]=prev;
     }
  }

void CalcRMA(const double &src[],const int n,const int len,double &out[])
  {
   ArrayResize(out,n);
   ArrayInitialize(out,EMPTY_VALUE);
   if(len<=0) return;
   double seedSum=0.0;
   int seedCount=0;
   double prev=EMPTY_VALUE;
   double alpha=1.0/len;
   for(int i=0;i<n;i++)
     {
      if(IsNA(prev))
        {
         if(!IsNA(src[i]))
           {
            seedSum+=src[i];
            seedCount++;
           }
         if(seedCount==len)
           {
            prev=seedSum/len;
            out[i]=prev;
           }
        }
      else
        {
         if(IsNA(src[i])) out[i]=prev;
         else
           {
            prev=alpha*src[i]+(1.0-alpha)*prev;
            out[i]=prev;
           }
        }
     }
  }

void CalcWMA(const double &src[],const int n,const int len,double &out[])
  {
   ArrayResize(out,n);
   ArrayInitialize(out,EMPTY_VALUE);
   if(len<=0) return;
   double denom=len*(len+1.0)/2.0;
   for(int i=len-1;i<n;i++)
     {
      double sum=0.0;
      bool ok=true;
      for(int k=0;k<len;k++)
        {
         double v=src[i-k];
         if(IsNA(v)) { ok=false; break; }
         int weight=len-k;
         sum+=v*weight;
        }
      if(ok) out[i]=sum/denom;
     }
  }

void CalcVWMA(const double &src[],const double &vol[],const int n,const int len,double &out[])
  {
   ArrayResize(out,n);
   ArrayInitialize(out,EMPTY_VALUE);
   if(len<=0) return;
   for(int i=len-1;i<n;i++)
     {
      double sv=0.0, vv=0.0;
      bool ok=true;
      for(int k=0;k<len;k++)
        {
         if(IsNA(src[i-k])) { ok=false; break; }
         sv+=src[i-k]*vol[i-k];
         vv+=vol[i-k];
        }
      if(ok && vv!=0.0) out[i]=sv/vv;
     }
  }

void CalcHMA(const double &src[],const int n,const int len,double &out[])
  {
   int half=MaxInt(1,len/2);
   int root=MaxInt(1,(int)MathRound(MathSqrt((double)len)));
   double w1[],w2[],raw[];
   CalcWMA(src,n,half,w1);
   CalcWMA(src,n,len,w2);
   ArrayResize(raw,n);
   ArrayInitialize(raw,EMPTY_VALUE);
   for(int i=0;i<n;i++)
      if(!IsNA(w1[i]) && !IsNA(w2[i])) raw[i]=2.0*w1[i]-w2[i];
   CalcWMA(raw,n,root,out);
  }

void CalcDEMA(const double &src[],const int n,const int len,double &out[])
  {
   double e1[],e2[];
   CalcEMA(src,n,len,e1);
   CalcEMA(e1,n,len,e2);
   ArrayResize(out,n);
   for(int i=0;i<n;i++)
      out[i]=(!IsNA(e1[i]) && !IsNA(e2[i])) ? 2.0*e1[i]-e2[i] : EMPTY_VALUE;
  }

void CalcTEMA(const double &src[],const int n,const int len,double &out[])
  {
   double e1[],e2[],e3[];
   CalcEMA(src,n,len,e1);
   CalcEMA(e1,n,len,e2);
   CalcEMA(e2,n,len,e3);
   ArrayResize(out,n);
   for(int i=0;i<n;i++)
      out[i]=(!IsNA(e1[i]) && !IsNA(e2[i]) && !IsNA(e3[i])) ? 3.0*e1[i]-3.0*e2[i]+e3[i] : EMPTY_VALUE;
  }

void CalcZLEMA(const double &src[],const int n,const int len,double &out[])
  {
   int lag=MaxInt(1,(int)MathFloor((len-1)/2.0));
   double adjusted[];
   ArrayResize(adjusted,n);
   ArrayInitialize(adjusted,EMPTY_VALUE);
   for(int i=lag;i<n;i++)
      if(!IsNA(src[i]) && !IsNA(src[i-lag])) adjusted[i]=src[i]+(src[i]-src[i-lag]);
   CalcEMA(adjusted,n,len,out);
  }

void CalcKAMA_Custom(const double &src[],const int n,const int len,double &out[])
  {
   // Custom KAMA calculation preserving the original initialization behavior.
   ArrayResize(out,n);
   ArrayInitialize(out,EMPTY_VALUE);
   double absChange[];
   ArrayResize(absChange,n);
   ArrayInitialize(absChange,EMPTY_VALUE);
   for(int i=1;i<n;i++)
      if(!IsNA(src[i]) && !IsNA(src[i-1])) absChange[i]=MathAbs(src[i]-src[i-1]);
   double smaAbs[];
   CalcSMA(absChange,n,len,smaAbs);
   double fastSC=2.0/3.0;
   double slowSC=2.0/31.0;
   for(int i=0;i<n;i++)
     {
      double prev=(i>0 ? out[i-1] : EMPTY_VALUE);
      if(IsNA(prev))
        {
         out[i]=src[i];
         continue;
        }
      if(i<len || IsNA(smaAbs[i]))
        {
         out[i]=EMPTY_VALUE;
         continue;
        }
      double change=MathAbs(src[i]-src[i-len]);
      double volatility=smaAbs[i]*len;
      double er=(volatility!=0.0 ? change/volatility : 0.0);
      double sc=MathPow(er*(fastSC-slowSC)+slowSC,2.0);
      out[i]=prev+sc*(src[i]-prev);
     }
  }

void CalcKalman(const double &src[],const int n,const double processNoise,const double measurementNoise,double &out[])
  {
   ArrayResize(out,n);
   ArrayInitialize(out,EMPTY_VALUE);
   double estimate=EMPTY_VALUE;
   double errorEstimate=1.0;
   for(int i=0;i<n;i++)
     {
      if(IsNA(src[i])) continue;
      if(IsNA(estimate)) estimate=src[i];
      double prediction=estimate;
      double predictionError=errorEstimate+processNoise;
      double gain=predictionError/(predictionError+measurementNoise);
      estimate=prediction+gain*(src[i]-prediction);
      errorEstimate=(1.0-gain)*predictionError;
      out[i]=estimate;
     }
  }

void CalcALMA(const double &src[],const int n,const int len,const double offset,const double sigma,double &out[])
  {
   ArrayResize(out,n);
   ArrayInitialize(out,EMPTY_VALUE);
   if(len<=0 || sigma<=0.0) return;
   double m=offset*(len-1.0);
   double s=len/sigma;
   for(int i=len-1;i<n;i++)
     {
      double sum=0.0,norm=0.0;
      bool ok=true;
      for(int k=0;k<len;k++)
        {
         // k=0 is the oldest bar in the ALMA window.
         double v=src[i-(len-1-k)];
         if(IsNA(v)) { ok=false; break; }
         double w=MathExp(-((k-m)*(k-m))/(2.0*s*s));
         sum+=v*w;
         norm+=w;
        }
      if(ok && norm!=0.0) out[i]=sum/norm;
     }
  }

void CalcKijun(const double &high[],const double &low[],const int n,const int len,double &out[])
  {
   ArrayResize(out,n);
   ArrayInitialize(out,EMPTY_VALUE);
   if(len<=0) return;
   for(int i=len-1;i<n;i++)
     {
      double hh=high[i],ll=low[i];
      for(int k=1;k<len;k++)
        {
         hh=MathMax(hh,high[i-k]);
         ll=MathMin(ll,low[i-k]);
        }
      out[i]=(hh+ll)/2.0;
     }
  }

void CalcRSI(const double &src[],const int n,const int len,double &out[])
  {
   ArrayResize(out,n);
   ArrayInitialize(out,EMPTY_VALUE);
   if(len<=0 || n<=len) return;
   double gainSum=0.0,lossSum=0.0;
   for(int i=1;i<=len;i++)
     {
      double ch=src[i]-src[i-1];
      if(ch>0.0) gainSum+=ch;
      else lossSum-=ch;
     }
   double avgGain=gainSum/len;
   double avgLoss=lossSum/len;
   if(avgLoss==0.0) out[len]=100.0;
   else if(avgGain==0.0) out[len]=0.0;
   else out[len]=100.0-(100.0/(1.0+avgGain/avgLoss));
   for(int i=len+1;i<n;i++)
     {
      double ch=src[i]-src[i-1];
      double gain=(ch>0.0 ? ch : 0.0);
      double loss=(ch<0.0 ? -ch : 0.0);
      avgGain=(avgGain*(len-1)+gain)/len;
      avgLoss=(avgLoss*(len-1)+loss)/len;
      if(avgLoss==0.0) out[i]=100.0;
      else if(avgGain==0.0) out[i]=0.0;
      else out[i]=100.0-(100.0/(1.0+avgGain/avgLoss));
     }
  }

void CalcATR(const double &high[],const double &low[],const double &close[],const int n,const int len,double &out[])
  {
   double tr[];
   ArrayResize(tr,n);
   ArrayInitialize(tr,EMPTY_VALUE);
   for(int i=0;i<n;i++)
     {
      if(i==0) tr[i]=high[i]-low[i];
      else
        {
         double a=high[i]-low[i];
         double b=MathAbs(high[i]-close[i-1]);
         double c=MathAbs(low[i]-close[i-1]);
         tr[i]=MathMax(a,MathMax(b,c));
        }
     }
   CalcRMA(tr,n,len,out);
  }

void CalcEntryLine(const double &src[],const double &high[],const double &low[],const double &vol[],const int n,double &out[])
  {
   switch(InpEntryLineType)
     {
      case LINE_SMA:      CalcSMA(src,n,InpEntryLineLength,out); break;
      case LINE_WMA:      CalcWMA(src,n,InpEntryLineLength,out); break;
      case LINE_RMA_SMMA: CalcRMA(src,n,InpEntryLineLength,out); break;
      case LINE_VWMA:     CalcVWMA(src,vol,n,InpEntryLineLength,out); break;
      case LINE_HMA:      CalcHMA(src,n,InpEntryLineLength,out); break;
      case LINE_DEMA:     CalcDEMA(src,n,InpEntryLineLength,out); break;
      case LINE_TEMA:     CalcTEMA(src,n,InpEntryLineLength,out); break;
      case LINE_ZLEMA:    CalcZLEMA(src,n,InpEntryLineLength,out); break;
      case LINE_KAMA:     CalcKAMA_Custom(src,n,InpEntryLineLength,out); break;
      case LINE_KALMAN:   CalcKalman(src,n,InpKalmanProcessNoise,InpKalmanMeasurementNoise,out); break;
      case LINE_ALMA:     CalcALMA(src,n,InpEntryLineLength,InpALMAOffset,InpALMASigma,out); break;
      case LINE_KIJUN:    CalcKijun(high,low,n,InpEntryLineLength,out); break;
      case LINE_EMA:
      default:            CalcEMA(src,n,InpEntryLineLength,out); break;
     }
  }

bool IsFallingForBars(const double &rsi[],const int i,const int bars)
  {
   if(i-bars<0) return false;
   for(int k=0;k<bars;k++)
      if(IsNA(rsi[i-k]) || IsNA(rsi[i-k-1]) || !(rsi[i-k] < rsi[i-k-1])) return false;
   return true;
  }

bool IsRisingForBars(const double &rsi[],const int i,const int bars)
  {
   if(i-bars<0) return false;
   for(int k=0;k<bars;k++)
      if(IsNA(rsi[i-k]) || IsNA(rsi[i-k-1]) || !(rsi[i-k] > rsi[i-k-1])) return false;
   return true;
  }

bool IsLocalPeak(const double &rsi[],const int i,const int strength)
  {
   int p=i-strength;
   if(p<0 || i<2*strength) return false;
   double v=rsi[p];
   if(IsNA(v)) return false;
   for(int k=0;k<strength;k++)
      if(IsNA(rsi[i-k]) || !(v>rsi[i-k])) return false;
   for(int idx=strength+1;idx<=strength+strength;idx++)
     {
      int q=i-idx;
      if(q<0 || IsNA(rsi[q]) || !(v>=rsi[q])) return false;
     }
   return true;
  }

bool IsLocalBottom(const double &rsi[],const int i,const int strength)
  {
   int p=i-strength;
   if(p<0 || i<2*strength) return false;
   double v=rsi[p];
   if(IsNA(v)) return false;
   for(int k=0;k<strength;k++)
      if(IsNA(rsi[i-k]) || !(v<rsi[i-k])) return false;
   for(int idx=strength+1;idx<=strength+strength;idx++)
     {
      int q=i-idx;
      if(q<0 || IsNA(rsi[q]) || !(v<=rsi[q])) return false;
     }
   return true;
  }

double BodyBelowLinePercent(const double o,const double c,const double line)
  {
   if(IsNA(line)) return 0.0;
   double bodyHigh=MathMax(o,c);
   double bodyLow=MathMin(o,c);
   double bodySize=bodyHigh-bodyLow;
   if(bodySize<=0.0) return 0.0;
   double belowPart=MathMax(0.0,MathMin(bodyHigh,line)-bodyLow);
   return belowPart/bodySize*100.0;
  }

double BodyAboveLinePercent(const double o,const double c,const double line)
  {
   if(IsNA(line)) return 0.0;
   double bodyHigh=MathMax(o,c);
   double bodyLow=MathMin(o,c);
   double bodySize=bodyHigh-bodyLow;
   if(bodySize<=0.0) return 0.0;
   double abovePart=MathMax(0.0,bodyHigh-MathMax(bodyLow,line));
   return abovePart/bodySize*100.0;
  }

//+------------------------------------------------------------------+
//| Object helpers                                                   |
//+------------------------------------------------------------------+
void StyleObjectCommon(const string name,const bool back=false)
  {
   ObjectSetInteger(0,name,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(0,name,OBJPROP_SELECTED,false);
   ObjectSetInteger(0,name,OBJPROP_HIDDEN,true);
   ObjectSetInteger(0,name,OBJPROP_BACK,back);
  }

void PutText(const string name,const int subwindow,const datetime t,const double price,
             const string text,const color col,const int size,const ENUM_ANCHOR_POINT anchor=ANCHOR_CENTER)
  {
   if(ObjectFind(0,name)<0)
      ObjectCreate(0,name,OBJ_TEXT,subwindow,t,price);
   else
      ObjectMove(0,name,0,t,price);
   ObjectSetString(0,name,OBJPROP_TEXT,text);
   ObjectSetString(0,name,OBJPROP_FONT,"Segoe UI Symbol");
   ObjectSetInteger(0,name,OBJPROP_FONTSIZE,size);
   ObjectSetInteger(0,name,OBJPROP_COLOR,col);
   ObjectSetInteger(0,name,OBJPROP_ANCHOR,anchor);
   StyleObjectCommon(name,false);
  }

void PutLine(const string name,const datetime t1,const double p1,const datetime t2,const double p2,
             const color col,const ENUM_LINE_STYLE style=STYLE_SOLID,const int width=1,const bool back=false)
  {
   if(ObjectFind(0,name)<0)
      ObjectCreate(0,name,OBJ_TREND,0,t1,p1,t2,p2);
   else
     {
      ObjectMove(0,name,0,t1,p1);
      ObjectMove(0,name,1,t2,p2);
     }
   ObjectSetInteger(0,name,OBJPROP_COLOR,col);
   ObjectSetInteger(0,name,OBJPROP_STYLE,style);
   ObjectSetInteger(0,name,OBJPROP_WIDTH,width);
   ObjectSetInteger(0,name,OBJPROP_RAY_LEFT,false);
   ObjectSetInteger(0,name,OBJPROP_RAY_RIGHT,false);
   StyleObjectCommon(name,back);
  }

void PutRectangle(const string name,const datetime t1,const double p1,const datetime t2,const double p2,
                  const color col)
  {
   if(ObjectFind(0,name)<0)
      ObjectCreate(0,name,OBJ_RECTANGLE,0,t1,p1,t2,p2);
   else
     {
      ObjectMove(0,name,0,t1,p1);
      ObjectMove(0,name,1,t2,p2);
     }
   ObjectSetInteger(0,name,OBJPROP_COLOR,col);
   ObjectSetInteger(0,name,OBJPROP_FILL,true);
   ObjectSetInteger(0,name,OBJPROP_STYLE,STYLE_SOLID);
   ObjectSetInteger(0,name,OBJPROP_WIDTH,1);
   StyleObjectCommon(name,true);
  }

void PutLineFresh(const string name,const datetime t1,const double p1,const datetime t2,const double p2,
                  const color col,const ENUM_LINE_STYLE style=STYLE_SOLID,const int width=1,const bool back=false)
  {
   ObjectCreate(0,name,OBJ_TREND,0,t1,p1,t2,p2);
   ObjectSetInteger(0,name,OBJPROP_COLOR,col);
   ObjectSetInteger(0,name,OBJPROP_STYLE,style);
   ObjectSetInteger(0,name,OBJPROP_WIDTH,width);
   ObjectSetInteger(0,name,OBJPROP_RAY_LEFT,false);
   ObjectSetInteger(0,name,OBJPROP_RAY_RIGHT,false);
   StyleObjectCommon(name,back);
  }

void PutRectangleFresh(const string name,const datetime t1,const double p1,const datetime t2,const double p2,
                       const color col)
  {
   ObjectCreate(0,name,OBJ_RECTANGLE,0,t1,p1,t2,p2);
   ObjectSetInteger(0,name,OBJPROP_COLOR,col);
   ObjectSetInteger(0,name,OBJPROP_FILL,true);
   ObjectSetInteger(0,name,OBJPROP_STYLE,STYLE_SOLID);
   ObjectSetInteger(0,name,OBJPROP_WIDTH,1);
   StyleObjectCommon(name,true);
  }

datetime TimeAtBarOffset(const int baseIndex,const int offset)
  {
   int target=baseIndex+offset;
   if(target>=0 && target<gBars) return gTime[target];
   int sec=PeriodSeconds(_Period);
   if(sec<=0) sec=60;
   if(target>=gBars)
      return gTime[gBars-1]+(datetime)((target-(gBars-1))*sec);
   return gTime[0]-(datetime)((-target)*sec);
  }

void DrawTinyProfitCorner(const string base,const int barIndex,const double target,const color col,
                          const ENUM_LINE_STYLE style,const bool isLong,const double atrReference)
  {
   if(barIndex<0) return;
   // Use ATR from the current entry candle even when x = entryBar + 1.
   double tick=MinTickSize();
   double atr=(!IsNA(atrReference) ? atrReference : tick);
   double h=MathMax(tick*8.0,atr*0.10);
   double yStem=(isLong ? target-h : target+h);
   datetime t0=TimeAtBarOffset(barIndex,0);
   datetime t1=TimeAtBarOffset(barIndex,1);
   PutLine(base+"_stem",t0,yStem,t0,target,col,style,2,false);
   PutLine(base+"_cap",t0,target,t1,target,col,style,2,false);
  }

void DrawTradeMarkup(const bool isLong,const int entryBar,const double entryPrice,const int stopBar,const double stopPrice,
                     const string groupPrefix="TR_")
  {
   if(!InpUseEntryConfirmation || !InpShowTradeParameters) return;
   if(entryBar<0 || entryBar>=gBars || stopBar<0 || stopBar>=gBars) return;
   double risk=(isLong ? entryPrice-stopPrice : stopPrice-entryPrice);
   if(risk<=MinTickSize()) return;

   double tp1=(isLong ? entryPrice+risk : entryPrice-risk);
   double tp2=(isLong ? entryPrice+2.0*risk : entryPrice-2.0*risk);
   color col=(isLong ? InpEntryBullColor : InpEntryBearColor);
   string side=(isLong ? "L" : "S");
   string base=gPrefix+groupPrefix+side+"_"+(string)(long)gTime[entryBar];
   datetime tEntry=TimeAtBarOffset(entryBar,0);
   datetime tEnd=TimeAtBarOffset(entryBar,InpTradeProjectionBars);
   datetime tPlus1=TimeAtBarOffset(entryBar,1);
   datetime tLabel1=TimeAtBarOffset(entryBar,2);
   datetime tLabel2=TimeAtBarOffset(entryBar,3);
   datetime tStopStart=TimeAtBarOffset(stopBar,0);

   PutLine(base+"_SL",tStopStart,stopPrice,tEnd,stopPrice,col,STYLE_SOLID,1,false);
   PutText(base+"_SLTXT",0,tEnd,stopPrice,"Stop Loss",col,9,ANCHOR_LEFT);

   PutLine(base+"_TP1",tEntry,tp1,tEnd,tp1,col,STYLE_SOLID,1,false);
   PutLine(base+"_V1",tEntry,entryPrice,tEntry,tp1,col,STYLE_SOLID,1,false);
   DrawTinyProfitCorner(base+"_C1",entryBar,tp1,col,STYLE_SOLID,isLong,gATR[entryBar]);
   PutText(base+"_1R",0,tLabel1,tp1,"1R",col,9,ANCHOR_CENTER);

   PutLine(base+"_TP2",tEntry,tp2,tEnd,tp2,col,STYLE_DASH,1,false);
   PutLine(base+"_V2",tPlus1,entryPrice,tPlus1,tp2,col,STYLE_DASH,1,false);
   DrawTinyProfitCorner(base+"_C2",entryBar+1,tp2,col,STYLE_DASH,isLong,gATR[entryBar]);
   PutText(base+"_2R",0,tLabel2,tp2,"2R",col,9,ANCHOR_CENTER);
  }

void DrawVisiblePriceLayers(const bool forceFull=false)
  {
   if(gBars<=1) return;

   int firstVisible=(int)ChartGetInteger(0,CHART_FIRST_VISIBLE_BAR,0);
   int visibleBars=(int)ChartGetInteger(0,CHART_VISIBLE_BARS,0);
   if(firstVisible<0 || visibleBars<=0)
     {
      firstVisible=MinInt(gBars-1,300);
      visibleBars=MinInt(gBars,300);
     }

   bool currentSell=(gBars>0 ? gSellActive[gBars-1] : false);
   bool currentBuy =(gBars>0 ? gBuyActive[gBars-1] : false);
   bool full=(forceFull || firstVisible!=gLastFirstVisible || visibleBars!=gLastVisibleBars ||
              gLastOverlayBarTime!=gTime[gBars-1] || !InpRequireBarClose ||
              (InpHighlightMode==HIGHLIGHT_RSI_CHART &&
               (currentSell!=gLastOverlaySellActive || currentBuy!=gLastOverlayBuyActive)));

   int rightSeries=MaxInt(0,firstVisible-visibleBars+1);
   int jLeft=ClampInt(gBars-1-firstVisible,0,gBars-1);
   int jRight=ClampInt(gBars-1-rightSeries,0,gBars-1);
   jLeft=MaxInt(0,jLeft-2);
   jRight=MinInt(gBars-1,jRight+2);
   if(jRight<jLeft) return;

   int rsiWindow=ChartWindowFind();
   int iconFont=(InpIconSizeMode==ICON_NORMAL ? 13 : 10);
   int entryFont=(InpIconSizeMode==ICON_NORMAL ? 19 : 15);
   bool showFirst=(InpSignalDisplay==SIGNAL_FIRST || InpSignalDisplay==SIGNAL_BOTH);
   bool showSecond=(InpSignalDisplay==SIGNAL_SECOND || InpSignalDisplay==SIGNAL_BOTH);

   if(full)
     {
      // Dynamic visible-only objects: avoids thousands of permanent line objects.
      ObjectsDeleteAll(0,gPrefix+"VIS_LINE_");
      ObjectsDeleteAll(0,gPrefix+"VIS_HL_");
      ObjectsDeleteAll(0,gPrefix+"VIS_PANE_");
      ObjectsDeleteAll(0,gPrefix+"VIS_CHARTSIG_");
      ObjectsDeleteAll(0,gPrefix+"VIS_ENTRY_");
      ObjectsDeleteAll(0,gPrefix+"VIS_TR_");
     }

   if(InpUseEntryConfirmation)
     {
      int from=(full ? jLeft+1 : MaxInt(jLeft+1,jRight));
      for(int j=from;j<=jRight;j++)
        {
         if(IsNA(gEntryLine[j-1]) || IsNA(gEntryLine[j])) continue;
         string nm=gPrefix+"VIS_LINE_"+(string)j;
         if(full) PutLineFresh(nm,gTime[j-1],gEntryLine[j-1],gTime[j],gEntryLine[j],InpEntryLineColor,STYLE_SOLID,2,false);
         else     PutLine(nm,gTime[j-1],gEntryLine[j-1],gTime[j],gEntryLine[j],InpEntryLineColor,STYLE_SOLID,2,false);
        }
     }

   if(full && InpHighlightMode==HIGHLIGHT_RSI_CHART)
     {
      double pMin=ChartGetDouble(0,CHART_PRICE_MIN,0);
      double pMax=ChartGetDouble(0,CHART_PRICE_MAX,0);
      color bg=(color)ChartGetInteger(0,CHART_COLOR_BACKGROUND,0);
      color sellCol=BlendColor(bg,RSL_RED,0.08);
      color buyCol =BlendColor(bg,RSL_GREEN,0.08);
      int run=0;
      for(int side=0;side<2;side++)
        {
         int start=-1;
         for(int j=jLeft;j<=jRight+1;j++)
           {
            bool active=false;
            if(j<=jRight) active=(side==0 ? gSellActive[j] : gBuyActive[j]);
            if(active && start<0) start=j;
            if((!active || j>jRight) && start>=0)
              {
               int finish=j-1;
               datetime t1=gTime[start];
               datetime t2=TimeAtBarOffset(finish,1);
               string nm=gPrefix+"VIS_HL_"+(side==0?"S_":"B_")+(string)(run++);
               PutRectangleFresh(nm,t1,pMin,t2,pMax,(side==0?sellCol:buyCol));
               start=-1;
              }
           }
        }
     }

   // Visible-only signal and trade objects. This preserves the same display while
   // avoiding thousands of historical chart objects during startup and validation.
   if(full)
     {
      for(int j=jLeft;j<=jRight;j++)
        {
         string ts=(string)(long)gTime[j];

         if(rsiWindow>=0 && !IsNA(gRSI[j]))
           {
            if(showFirst && gFirstSellSignal[j])
               PutText(gPrefix+"VIS_PANE_FS_"+ts,rsiWindow,gTime[j],gRSI[j],"●",RSL_RED,iconFont,ANCHOR_CENTER);
            if(showFirst && gFirstBuySignal[j])
               PutText(gPrefix+"VIS_PANE_FB_"+ts,rsiWindow,gTime[j],gRSI[j],"●",RSL_LIME,iconFont,ANCHOR_CENTER);
            if(showSecond && gSecondSellSignal[j])
               PutText(gPrefix+"VIS_PANE_SS_"+ts,rsiWindow,gTime[j],gRSI[j],"▼",RSL_RED,iconFont,ANCHOR_CENTER);
            if(showSecond && gSecondBuySignal[j])
               PutText(gPrefix+"VIS_PANE_SB_"+ts,rsiWindow,gTime[j],gRSI[j],"▲",RSL_LIME,iconFont,ANCHOR_CENTER);
           }

         if(showSecond && InpShowSecondSignalOnChart)
           {
            if(gSecondSellSignal[j])
               PutText(gPrefix+"VIS_CHARTSIG_SS_"+ts,0,gTime[j],gHigh[j],"▼",RSL_RED,iconFont,ANCHOR_LOWER);
            if(gSecondBuySignal[j])
               PutText(gPrefix+"VIS_CHARTSIG_SB_"+ts,0,gTime[j],gLow[j],"▲",RSL_LIME,iconFont,ANCHOR_UPPER);
           }

         if(InpUseEntryConfirmation && gConfirmedShort[j])
           {
            double atr=(!IsNA(gATR[j]) ? gATR[j] : 0.0);
            double y=gHigh[j]+atr*0.45;
            PutText(gPrefix+"VIS_ENTRY_S_"+ts,0,gTime[j],y,"⇩",InpEntryBearColor,entryFont,ANCHOR_CENTER);
            if(InpShowTradeParameters)
               DrawTradeMarkup(false,j,gConfirmedShortPrice[j],gConfirmedShortStopBar[j],gConfirmedShortStop[j],"VIS_TR_");
           }
         if(InpUseEntryConfirmation && gConfirmedLong[j])
           {
            PutText(gPrefix+"VIS_ENTRY_L_"+ts,0,gTime[j],gLow[j],"⇧",InpEntryBullColor,entryFont,ANCHOR_UPPER);
            if(InpShowTradeParameters)
               DrawTradeMarkup(true,j,gConfirmedLongPrice[j],gConfirmedLongStopBar[j],gConfirmedLongStop[j],"VIS_TR_");
           }
        }
     }

   gLastFirstVisible=firstVisible;
   gLastVisibleBars=visibleBars;
   gLastOverlayBarTime=gTime[gBars-1];
   gLastOverlaySellActive=currentSell;
   gLastOverlayBuyActive=currentBuy;
  }

//+------------------------------------------------------------------+
//| Dynamic plot colors                                              |
//+------------------------------------------------------------------+
void ApplyPlotColors()
  {
   color bg=(color)ChartGetInteger(0,CHART_COLOR_BACKGROUND,0);
   color red10=BlendColor(bg,RSL_RED,0.10);
   color green10=BlendColor(bg,RSL_GREEN,0.10);
   color red45=BlendColor(bg,RSL_RED,0.45);
   color lime45=BlendColor(bg,RSL_LIME,0.45);
   color red30=BlendColor(bg,RSL_RED,0.30);
   color lime30=BlendColor(bg,RSL_LIME,0.30);
   color orange45=BlendColor(bg,RSL_ORANGE,0.45);
   color teal45=BlendColor(bg,RSL_TEAL,0.45);
   color red60=BlendColor(bg,RSL_RED,0.60);
   color lime60=BlendColor(bg,RSL_LIME,0.60);

   PlotIndexSetInteger(0,PLOT_COLOR_INDEXES,2);
   PlotIndexSetInteger(1,PLOT_COLOR_INDEXES,2);
   PlotIndexSetInteger(0,PLOT_LINE_COLOR,0,red10);
   PlotIndexSetInteger(0,PLOT_LINE_COLOR,1,red10);
   PlotIndexSetInteger(1,PLOT_LINE_COLOR,0,green10);
   PlotIndexSetInteger(1,PLOT_LINE_COLOR,1,green10);
   PlotIndexSetInteger(2,PLOT_LINE_COLOR,0,RSL_BLUE);
   PlotIndexSetInteger(3,PLOT_LINE_COLOR,0,RSL_RED);
   PlotIndexSetInteger(4,PLOT_LINE_COLOR,0,RSL_LIME);
   PlotIndexSetInteger(5,PLOT_LINE_COLOR,0,red45);
   PlotIndexSetInteger(6,PLOT_LINE_COLOR,0,lime45);
   PlotIndexSetInteger(7,PLOT_LINE_COLOR,0,red30);
   PlotIndexSetInteger(8,PLOT_LINE_COLOR,0,lime30);
   PlotIndexSetInteger(9,PLOT_LINE_COLOR,0,orange45);
   PlotIndexSetInteger(10,PLOT_LINE_COLOR,0,teal45);
   PlotIndexSetInteger(11,PLOT_LINE_COLOR,0,red60);
   PlotIndexSetInteger(12,PLOT_LINE_COLOR,0,lime60);
  }

//+------------------------------------------------------------------+
//| OnInit                                                           |
//+------------------------------------------------------------------+
int OnInit()
  {
   // Validate input ranges.
   if(InpRSILength<1 ||
      InpUpperExtreme<0.0 || InpUpperExtreme>100.0 ||
      InpLowerExtreme<0.0 || InpLowerExtreme>100.0 ||
      InpUpperCoolLevel<0.0 || InpUpperCoolLevel>100.0 ||
      InpLowerCoolLevel<0.0 || InpLowerCoolLevel>100.0 ||
      InpUpperRetestMin<0.0 || InpUpperRetestMin>100.0 ||
      InpLowerRetestMax<0.0 || InpLowerRetestMax>100.0 ||
      InpMinLowerHighGap<0.0 || InpMinLowerHighGap>20.0 ||
      InpPeakStrength<1 || InpPeakStrength>3 ||
      InpBearishAbortLevel<0.0 || InpBearishAbortLevel>100.0 ||
      InpBullishAbortLevel<0.0 || InpBullishAbortLevel>100.0 ||
      InpMaxSearchBars<0 || InpMaxSearchBars>500 ||
      InpConfirmBars<1 || InpConfirmBars>5 ||
      InpFastBodyPercent<1.0 || InpFastBodyPercent>100.0 ||
      InpEntryLineLength<1 || InpEntryLineLength>1000 ||
      InpALMAOffset<0.0 || InpALMAOffset>1.0 ||
      InpALMASigma<0.5 || InpALMASigma>20.0 ||
      InpKalmanProcessNoise<0.000001 || InpKalmanMeasurementNoise<0.000001 ||
      InpEntryWindowBars<3 || InpEntryWindowBars>200 ||
      InpTradeProjectionBars<1 || InpTradeProjectionBars>20)
      return INIT_PARAMETERS_INCORRECT;

   IndicatorSetString(INDICATOR_SHORTNAME,gShortName);
   IndicatorSetInteger(INDICATOR_DIGITS,2);

   //--- map buffers
   SetIndexBuffer(0,SellFillTop,INDICATOR_DATA);
   SetIndexBuffer(1,SellFillBottom,INDICATOR_DATA);
   SetIndexBuffer(2,BuyFillTop,INDICATOR_DATA);
   SetIndexBuffer(3,BuyFillBottom,INDICATOR_DATA);
   SetIndexBuffer(4,RSIBuffer,INDICATOR_DATA);
   SetIndexBuffer(5,UpperExtremeBuffer,INDICATOR_DATA);
   SetIndexBuffer(6,LowerExtremeBuffer,INDICATOR_DATA);
   SetIndexBuffer(7,UpperCoolBuffer,INDICATOR_DATA);
   SetIndexBuffer(8,LowerCoolBuffer,INDICATOR_DATA);
   SetIndexBuffer(9,UpperRetestBuffer,INDICATOR_DATA);
   SetIndexBuffer(10,LowerRetestBuffer,INDICATOR_DATA);
   SetIndexBuffer(11,BearAbortBuffer,INDICATOR_DATA);
   SetIndexBuffer(12,BullAbortBuffer,INDICATOR_DATA);
   SetIndexBuffer(13,MaxSecondPeakBuffer,INDICATOR_DATA);
   SetIndexBuffer(14,MinSecondBottomBuffer,INDICATOR_DATA);
   SetIndexBuffer(15,FirstSellSignalBuffer,INDICATOR_DATA);
   SetIndexBuffer(16,FirstBuySignalBuffer,INDICATOR_DATA);
   SetIndexBuffer(17,SecondSellSignalBuffer,INDICATOR_DATA);
   SetIndexBuffer(18,SecondBuySignalBuffer,INDICATOR_DATA);
   SetIndexBuffer(19,SellStateBuffer,INDICATOR_DATA);
   SetIndexBuffer(20,BuyStateBuffer,INDICATOR_DATA);
   SetIndexBuffer(21,FirstSellPeakBuffer,INDICATOR_DATA);
   SetIndexBuffer(22,FirstBuyBottomBuffer,INDICATOR_DATA);
   SetIndexBuffer(23,ConfirmedShortBuffer,INDICATOR_DATA);
   SetIndexBuffer(24,ConfirmedLongBuffer,INDICATOR_DATA);

   SetBufferSeries(SellFillTop); SetBufferSeries(SellFillBottom);
   SetBufferSeries(BuyFillTop); SetBufferSeries(BuyFillBottom);
   SetBufferSeries(RSIBuffer);
   SetBufferSeries(UpperExtremeBuffer); SetBufferSeries(LowerExtremeBuffer);
   SetBufferSeries(UpperCoolBuffer); SetBufferSeries(LowerCoolBuffer);
   SetBufferSeries(UpperRetestBuffer); SetBufferSeries(LowerRetestBuffer);
   SetBufferSeries(BearAbortBuffer); SetBufferSeries(BullAbortBuffer);
   SetBufferSeries(MaxSecondPeakBuffer); SetBufferSeries(MinSecondBottomBuffer);
   SetBufferSeries(FirstSellSignalBuffer); SetBufferSeries(FirstBuySignalBuffer);
   SetBufferSeries(SecondSellSignalBuffer); SetBufferSeries(SecondBuySignalBuffer);
   SetBufferSeries(SellStateBuffer); SetBufferSeries(BuyStateBuffer);
   SetBufferSeries(FirstSellPeakBuffer); SetBufferSeries(FirstBuyBottomBuffer);
   SetBufferSeries(ConfirmedShortBuffer); SetBufferSeries(ConfirmedLongBuffer);

   //--- plot definitions
   for(int p=2;p<=22;p++)
      PlotIndexSetDouble(p,PLOT_EMPTY_VALUE,EMPTY_VALUE);

   PlotIndexSetInteger(0,PLOT_DRAW_TYPE,DRAW_FILLING);
   PlotIndexSetString(0,PLOT_LABEL,"Bearish Setup (RSI)");
   PlotIndexSetInteger(1,PLOT_DRAW_TYPE,DRAW_FILLING);
   PlotIndexSetString(1,PLOT_LABEL,"Bullish Setup (RSI)");

   PlotIndexSetInteger(2,PLOT_DRAW_TYPE,DRAW_LINE);
   PlotIndexSetInteger(2,PLOT_LINE_WIDTH,2);
   PlotIndexSetString(2,PLOT_LABEL,"RSI");

   for(int p=3;p<=8;p++)
     {
      PlotIndexSetInteger(p,PLOT_DRAW_TYPE,DRAW_LINE);
      PlotIndexSetInteger(p,PLOT_LINE_WIDTH,1);
     }
   PlotIndexSetInteger(3,PLOT_LINE_STYLE,STYLE_DASH);
   PlotIndexSetInteger(4,PLOT_LINE_STYLE,STYLE_DASH);
   for(int p=5;p<=8;p++) PlotIndexSetInteger(p,PLOT_LINE_STYLE,STYLE_DOT);
   PlotIndexSetString(3,PLOT_LABEL,"Upper Extreme");
   PlotIndexSetString(4,PLOT_LABEL,"Lower Extreme");
   PlotIndexSetString(5,PLOT_LABEL,"Upper Cooling Level");
   PlotIndexSetString(6,PLOT_LABEL,"Lower Cooling Level");
   PlotIndexSetString(7,PLOT_LABEL,"Second Peak Re-Entry Min");
   PlotIndexSetString(8,PLOT_LABEL,"Second Bottom Re-Entry Max");

   for(int p=9;p<=12;p++)
     {
      PlotIndexSetInteger(p,PLOT_DRAW_TYPE,DRAW_LINE);
      PlotIndexSetInteger(p,PLOT_LINE_WIDTH,1);
     }
   PlotIndexSetString(9,PLOT_LABEL,"Bearish Abort");
   PlotIndexSetString(10,PLOT_LABEL,"Bullish Abort");
   PlotIndexSetString(11,PLOT_LABEL,"Max Allowed Second Peak");
   PlotIndexSetString(12,PLOT_LABEL,"Min Allowed Second Bottom");

   // signals are kept as readable buffers; Unicode chart/subwindow objects draw the glyphs
   for(int p=13;p<=16;p++) PlotIndexSetInteger(p,PLOT_DRAW_TYPE,DRAW_NONE);
   PlotIndexSetString(13,PLOT_LABEL,"First Bearish Signal");
   PlotIndexSetString(14,PLOT_LABEL,"First Bullish Signal");
   PlotIndexSetString(15,PLOT_LABEL,"Second Bearish Signal");
   PlotIndexSetString(16,PLOT_LABEL,"Second Bullish Signal");

   for(int p=17;p<=22;p++) PlotIndexSetInteger(p,PLOT_DRAW_TYPE,DRAW_NONE);
   PlotIndexSetString(17,PLOT_LABEL,"Sell State");
   PlotIndexSetString(18,PLOT_LABEL,"Buy State");
   PlotIndexSetString(19,PLOT_LABEL,"First Sell Peak");
   PlotIndexSetString(20,PLOT_LABEL,"First Buy Bottom");
   PlotIndexSetString(21,PLOT_LABEL,"Confirmed Short Entry");
   PlotIndexSetString(22,PLOT_LABEL,"Confirmed Long Entry");

   ApplyPlotColors();
   if(AllowVisualObjects())
      ObjectsDeleteAll(0,gPrefix);
   return INIT_SUCCEEDED;
  }

void OnDeinit(const int reason)
  {
   if(AllowVisualObjects())
     {
      ObjectsDeleteAll(0,gPrefix);
      ChartRedraw(0);
     }
  }

//+------------------------------------------------------------------+
//| OnCalculate                                                      |
//+------------------------------------------------------------------+
int OnCalculate(const int rates_total,
                const int prev_calculated,
                const datetime &time[],
                const double &open[],
                const double &high[],
                const double &low[],
                const double &close[],
                const long &tick_volume[],
                const long &volume[],
                const int &spread[])
  {
   int minBars=MaxInt(InpRSILength+2*InpPeakStrength+2,MaxInt(InpEntryLineLength+5,20));
   if(rates_total<minBars) return 0;

   const bool allowVisualObjects=AllowVisualObjects();
   const bool nonVisualTester=((bool)MQLInfoInteger(MQL_TESTER) && !(bool)MQLInfoInteger(MQL_VISUAL_MODE));

   // In a non-visual tester there is nothing new to process while the same candle is forming
   // when signals are confirmed on bar close. Returning here removes the largest validation cost:
   // repeated full-history recalculation on every generated tick.
   if(nonVisualTester && InpRequireBarClose && prev_calculated>0 && rates_total==prev_calculated)
      return rates_total;

   ArraySetAsSeries(time,true);
   ArraySetAsSeries(open,true);
   ArraySetAsSeries(high,true);
   ArraySetAsSeries(low,true);
   ArraySetAsSeries(close,true);
   ArraySetAsSeries(tick_volume,true);
   ArraySetAsSeries(volume,true);

   // On input/reload, clear old static objects once. Dynamic objects are managed separately.
   if(prev_calculated==0 && allowVisualObjects)
      ObjectsDeleteAll(0,gPrefix);

   // Normal charts calculate the complete available history exactly as before.
   // Non-visual tester runs only need a bounded reconstruction window. With the default
   // setup timeout and entry timeout, old setup state cannot survive indefinitely, so a
   // generous warm-up window is enough to reproduce the current state while keeping
   // automated Market testing fast.
   int testerWarmup=MaxInt(256,MaxInt(InpRSILength*12,InpEntryLineLength*4));
   testerWarmup=MaxInt(testerWarmup,InpEntryWindowBars+InpMaxSearchBars+128);
   if(InpMaxSearchBars==0) testerWarmup=MaxInt(testerWarmup,1024);
   const int n=(nonVisualTester ? MinInt(rates_total,testerWarmup) : rates_total);

   //--- clear output buffers. On a normal chart preserve the original full-history behavior.
   // In non-visual testing, only the bounded recent range is recalculated, so touching the
   // complete indicator history on every new bar would waste most of the tester time.
   if(nonVisualTester)
     {
      ClearRecentBuffer(SellFillTop,n,0.0); ClearRecentBuffer(SellFillBottom,n,0.0);
      ClearRecentBuffer(BuyFillTop,n,0.0); ClearRecentBuffer(BuyFillBottom,n,0.0);
      ClearRecentBuffer(RSIBuffer,n,EMPTY_VALUE);
      ClearRecentBuffer(UpperExtremeBuffer,n,EMPTY_VALUE); ClearRecentBuffer(LowerExtremeBuffer,n,EMPTY_VALUE);
      ClearRecentBuffer(UpperCoolBuffer,n,EMPTY_VALUE); ClearRecentBuffer(LowerCoolBuffer,n,EMPTY_VALUE);
      ClearRecentBuffer(UpperRetestBuffer,n,EMPTY_VALUE); ClearRecentBuffer(LowerRetestBuffer,n,EMPTY_VALUE);
      ClearRecentBuffer(BearAbortBuffer,n,EMPTY_VALUE); ClearRecentBuffer(BullAbortBuffer,n,EMPTY_VALUE);
      ClearRecentBuffer(MaxSecondPeakBuffer,n,EMPTY_VALUE); ClearRecentBuffer(MinSecondBottomBuffer,n,EMPTY_VALUE);
      ClearRecentBuffer(FirstSellSignalBuffer,n,EMPTY_VALUE); ClearRecentBuffer(FirstBuySignalBuffer,n,EMPTY_VALUE);
      ClearRecentBuffer(SecondSellSignalBuffer,n,EMPTY_VALUE); ClearRecentBuffer(SecondBuySignalBuffer,n,EMPTY_VALUE);
      ClearRecentBuffer(SellStateBuffer,n,EMPTY_VALUE); ClearRecentBuffer(BuyStateBuffer,n,EMPTY_VALUE);
      ClearRecentBuffer(FirstSellPeakBuffer,n,EMPTY_VALUE); ClearRecentBuffer(FirstBuyBottomBuffer,n,EMPTY_VALUE);
      ClearRecentBuffer(ConfirmedShortBuffer,n,EMPTY_VALUE); ClearRecentBuffer(ConfirmedLongBuffer,n,EMPTY_VALUE);
     }
   else
     {
      ArrayInitialize(SellFillTop,0.0); ArrayInitialize(SellFillBottom,0.0);
      ArrayInitialize(BuyFillTop,0.0); ArrayInitialize(BuyFillBottom,0.0);
      ClearBuffer(RSIBuffer);
      ClearBuffer(UpperExtremeBuffer); ClearBuffer(LowerExtremeBuffer);
      ClearBuffer(UpperCoolBuffer); ClearBuffer(LowerCoolBuffer);
      ClearBuffer(UpperRetestBuffer); ClearBuffer(LowerRetestBuffer);
      ClearBuffer(BearAbortBuffer); ClearBuffer(BullAbortBuffer);
      ClearBuffer(MaxSecondPeakBuffer); ClearBuffer(MinSecondBottomBuffer);
      ClearBuffer(FirstSellSignalBuffer); ClearBuffer(FirstBuySignalBuffer);
      ClearBuffer(SecondSellSignalBuffer); ClearBuffer(SecondBuySignalBuffer);
      ClearBuffer(SellStateBuffer); ClearBuffer(BuyStateBuffer);
      ClearBuffer(FirstSellPeakBuffer); ClearBuffer(FirstBuyBottomBuffer);
      ClearBuffer(ConfirmedShortBuffer); ClearBuffer(ConfirmedLongBuffer);
     }
   datetime t[];
   double o[],h[],l[],c[],v[],rsiSrc[],lineSrc[],rsi[],atr[],entryLine[];
   ArrayResize(t,n); ArrayResize(o,n); ArrayResize(h,n); ArrayResize(l,n); ArrayResize(c,n);
   ArrayResize(v,n); ArrayResize(rsiSrc,n); ArrayResize(lineSrc,n);

   // Convert the selected MT5 series range into chronological order: 0 oldest -> n-1 newest.
   for(int j=0;j<n;j++)
     {
      int si=n-1-j;
      t[j]=time[si];
      o[j]=open[si]; h[j]=high[si]; l[j]=low[si]; c[j]=close[si];
      v[j]=(tick_volume[si]>0 ? (double)tick_volume[si] : (double)volume[si]);
      rsiSrc[j]=SourceValue(InpRSISource,o[j],h[j],l[j],c[j]);
      lineSrc[j]=SourceValue(InpEntryLineSource,o[j],h[j],l[j],c[j]);
     }

   CalcRSI(rsiSrc,n,InpRSILength,rsi);
   CalcATR(h,l,c,n,14,atr);
   CalcEntryLine(lineSrc,h,l,v,n,entryLine);

   // Cache arrays for scroll/zoom redraws.
   gBars=n;
   ArrayResize(gTime,n); ArrayResize(gHigh,n); ArrayResize(gLow,n); ArrayResize(gATR,n);
   ArrayResize(gEntryLine,n); ArrayResize(gRSI,n); ArrayResize(gSellActive,n); ArrayResize(gBuyActive,n);
   ArrayResize(gFirstSellSignal,n); ArrayResize(gFirstBuySignal,n);
   ArrayResize(gSecondSellSignal,n); ArrayResize(gSecondBuySignal,n);
   ArrayResize(gConfirmedShort,n); ArrayResize(gConfirmedLong,n);
   ArrayResize(gConfirmedShortPrice,n); ArrayResize(gConfirmedLongPrice,n);
   ArrayResize(gConfirmedShortStopBar,n); ArrayResize(gConfirmedLongStopBar,n);
   ArrayResize(gConfirmedShortStop,n); ArrayResize(gConfirmedLongStop,n);
   for(int j=0;j<n;j++)
     {
      gTime[j]=t[j]; gHigh[j]=h[j]; gLow[j]=l[j]; gATR[j]=atr[j]; gEntryLine[j]=entryLine[j]; gRSI[j]=rsi[j];
      gSellActive[j]=false; gBuyActive[j]=false;
      gFirstSellSignal[j]=false; gFirstBuySignal[j]=false;
      gSecondSellSignal[j]=false; gSecondBuySignal[j]=false;
      gConfirmedShort[j]=false; gConfirmedLong[j]=false;
      gConfirmedShortPrice[j]=EMPTY_VALUE; gConfirmedLongPrice[j]=EMPTY_VALUE;
      gConfirmedShortStopBar[j]=-1; gConfirmedLongStopBar[j]=-1;
      gConfirmedShortStop[j]=EMPTY_VALUE; gConfirmedLongStop[j]=EMPTY_VALUE;
     }

   //--- setup state
   int sellState=0,buyState=0;
   double firstSellPeak=EMPTY_VALUE,firstBuyBottom=EMPTY_VALUE;
   double secondSellPeak=EMPTY_VALUE,secondBuyBottom=EMPTY_VALUE;
   int secondSellPeakBar=-1,secondBuyBottomBar=-1;
   int sellSetupStartBar=-1,buySetupStartBar=-1;

   //--- price-entry state
   int shortEntryState=0,longEntryState=0;
   int shortEntryStartBar=-1,longEntryStartBar=-1;
   bool shortRangeActive=false,longRangeActive=false;
   int shortSignalBar=-1,longSignalBar=-1;
   double shortRangeHigh=EMPTY_VALUE,longRangeLow=EMPTY_VALUE;
   int shortRangeHighBar=-1,longRangeLowBar=-1;
   bool shortMarkupWaitOpen=false,longMarkupWaitOpen=false;
   int shortWaitOpenFromBar=-1,longWaitOpenFromBar=-1;
   double tradeShortStop=EMPTY_VALUE,tradeLongStop=EMPTY_VALUE;
   int tradeShortStopBar=-1,tradeLongStopBar=-1;

   bool highlightPane=(InpHighlightMode==HIGHLIGHT_RSI || InpHighlightMode==HIGHLIGHT_RSI_CHART);

   int latestProcessed=(InpRequireBarClose ? n-2 : n-1);

   for(int j=0;j<n;j++)
     {
      int si=n-1-j;
      // Plots independent of processBar continue to update on the live bar.
      if(!IsNA(rsi[j])) RSIBuffer[si]=rsi[j];
      UpperExtremeBuffer[si]=InpUpperExtreme;
      LowerExtremeBuffer[si]=InpLowerExtreme;
      UpperCoolBuffer[si]=InpUpperCoolLevel;
      LowerCoolBuffer[si]=InpLowerCoolLevel;
      UpperRetestBuffer[si]=InpUpperRetestMin;
      LowerRetestBuffer[si]=InpLowerRetestMax;
      if(InpUseMidlineAbort)
        {
         BearAbortBuffer[si]=InpBearishAbortLevel;
         BullAbortBuffer[si]=InpBullishAbortLevel;
        }

      bool processBar=(j<=latestProcessed);
      bool firstSellSignal=false,firstBuySignal=false,secondSellSignal=false,secondBuySignal=false;
      bool confirmedShortEntry=false,confirmedLongEntry=false;
      double confirmedShortPrice=EMPTY_VALUE,confirmedLongPrice=EMPTY_VALUE;

      if(processBar && !IsNA(rsi[j]))
        {
         //----- setup invalidation
         if(rsi[j]<=InpLowerExtreme && sellState>0)
           {
            sellState=0; firstSellPeak=EMPTY_VALUE; secondSellPeak=EMPTY_VALUE;
            secondSellPeakBar=-1; sellSetupStartBar=-1;
           }
         if(rsi[j]>=InpUpperExtreme && buyState>0)
           {
            buyState=0; firstBuyBottom=EMPTY_VALUE; secondBuyBottom=EMPTY_VALUE;
            secondBuyBottomBar=-1; buySetupStartBar=-1;
           }

         if(sellState>0)
           {
            bool sellMidAbort=InpUseMidlineAbort && rsi[j]<=InpBearishAbortLevel;
            bool sellTimeAbort=InpMaxSearchBars>0 && sellSetupStartBar>=0 && (j-sellSetupStartBar)>=InpMaxSearchBars;
            if(sellMidAbort || sellTimeAbort)
              {
               sellState=0; firstSellPeak=EMPTY_VALUE; secondSellPeak=EMPTY_VALUE;
               secondSellPeakBar=-1; sellSetupStartBar=-1;
              }
           }
         if(buyState>0)
           {
            bool buyMidAbort=InpUseMidlineAbort && rsi[j]>=InpBullishAbortLevel;
            bool buyTimeAbort=InpMaxSearchBars>0 && buySetupStartBar>=0 && (j-buySetupStartBar)>=InpMaxSearchBars;
            if(buyMidAbort || buyTimeAbort)
              {
               buyState=0; firstBuyBottom=EMPTY_VALUE; secondBuyBottom=EMPTY_VALUE;
               secondBuyBottomBar=-1; buySetupStartBar=-1;
              }
           }

         //----- precomputed conditions for this bar
         bool sellCooled=(rsi[j]<=InpUpperCoolLevel && rsi[j]<InpUpperRetestMin);
         bool buyCooled =(rsi[j]>=InpLowerCoolLevel && rsi[j]>InpLowerRetestMax);
         double secondPeakValue=(j-InpPeakStrength>=0 ? rsi[j-InpPeakStrength] : EMPTY_VALUE);
         double secondBottomValue=secondPeakValue;
         bool secondPeakReEntered=(!IsNA(secondPeakValue) && secondPeakValue>=InpUpperRetestMin);
         bool secondBottomReEntered=(!IsNA(secondBottomValue) && secondBottomValue<=InpLowerRetestMax);
         bool validLowerHigh=(!IsNA(firstSellPeak) && !IsNA(secondPeakValue) && secondPeakValue<=firstSellPeak-InpMinLowerHighGap);
         bool validHigherLow=(!IsNA(firstBuyBottom) && !IsNA(secondBottomValue) && secondBottomValue>=firstBuyBottom+InpMinLowerHighGap);
         bool bearishLocalPeak=IsLocalPeak(rsi,j,InpPeakStrength);
         bool bullishLocalBottom=IsLocalBottom(rsi,j,InpPeakStrength);

         //----- SELL state machine
         if(sellState==0)
           {
            if(rsi[j]>=InpUpperExtreme)
              {
               sellState=1; firstSellPeak=rsi[j]; secondSellPeak=EMPTY_VALUE;
               secondSellPeakBar=-1; sellSetupStartBar=j; firstSellSignal=true;
              }
           }
         else if(sellState==1)
           {
            if(rsi[j]>firstSellPeak) firstSellPeak=rsi[j];
            if(sellCooled)
              {
               sellState=2; secondSellPeak=EMPTY_VALUE; secondSellPeakBar=-1;
              }
           }
         else if(sellState==2)
           {
            if(rsi[j]>firstSellPeak+PEAK_TOLERANCE)
              {
               firstSellPeak=rsi[j]; sellState=1; secondSellPeak=EMPTY_VALUE;
               secondSellPeakBar=-1; sellSetupStartBar=j; firstSellSignal=true;
              }
            else if(bearishLocalPeak && secondPeakReEntered && validLowerHigh)
              {
               secondSellPeak=secondPeakValue; secondSellPeakBar=j-InpPeakStrength; sellState=3;
              }
           }
         else if(sellState==3)
           {
            if(bearishLocalPeak && secondPeakReEntered && validLowerHigh &&
               (IsNA(secondSellPeak) || secondPeakValue>secondSellPeak))
              {
               secondSellPeak=secondPeakValue; secondSellPeakBar=j-InpPeakStrength;
              }
            if(rsi[j]>firstSellPeak+PEAK_TOLERANCE)
              {
               firstSellPeak=rsi[j]; secondSellPeak=EMPTY_VALUE; secondSellPeakBar=-1;
               sellState=1; sellSetupStartBar=j; firstSellSignal=true;
              }
            else
              {
               bool confirmSell=IsFallingForBars(rsi,j,InpConfirmBars);
               if(confirmSell && secondSellPeakBar>=0 && j>secondSellPeakBar)
                 {
                  secondSellSignal=true;
                  if(rsi[j]>=InpUpperExtreme)
                    {
                     sellState=1; firstSellPeak=rsi[j]; sellSetupStartBar=j;
                    }
                  else
                    {
                     sellState=0; firstSellPeak=EMPTY_VALUE; sellSetupStartBar=-1;
                    }
                  secondSellPeak=EMPTY_VALUE; secondSellPeakBar=-1;
                 }
              }
           }

         //----- BUY state machine
         if(buyState==0)
           {
            if(rsi[j]<=InpLowerExtreme)
              {
               buyState=1; firstBuyBottom=rsi[j]; secondBuyBottom=EMPTY_VALUE;
               secondBuyBottomBar=-1; buySetupStartBar=j; firstBuySignal=true;
              }
           }
         else if(buyState==1)
           {
            if(rsi[j]<firstBuyBottom) firstBuyBottom=rsi[j];
            if(buyCooled)
              {
               buyState=2; secondBuyBottom=EMPTY_VALUE; secondBuyBottomBar=-1;
              }
           }
         else if(buyState==2)
           {
            if(rsi[j]<firstBuyBottom-PEAK_TOLERANCE)
              {
               firstBuyBottom=rsi[j]; buyState=1; secondBuyBottom=EMPTY_VALUE;
               secondBuyBottomBar=-1; buySetupStartBar=j; firstBuySignal=true;
              }
            else if(bullishLocalBottom && secondBottomReEntered && validHigherLow)
              {
               secondBuyBottom=secondBottomValue; secondBuyBottomBar=j-InpPeakStrength; buyState=3;
              }
           }
         else if(buyState==3)
           {
            if(bullishLocalBottom && secondBottomReEntered && validHigherLow &&
               (IsNA(secondBuyBottom) || secondBottomValue<secondBuyBottom))
              {
               secondBuyBottom=secondBottomValue; secondBuyBottomBar=j-InpPeakStrength;
              }
            if(rsi[j]<firstBuyBottom-PEAK_TOLERANCE)
              {
               firstBuyBottom=rsi[j]; secondBuyBottom=EMPTY_VALUE; secondBuyBottomBar=-1;
               buyState=1; buySetupStartBar=j; firstBuySignal=true;
              }
            else
              {
               bool confirmBuy=IsRisingForBars(rsi,j,InpConfirmBars);
               if(confirmBuy && secondBuyBottomBar>=0 && j>secondBuyBottomBar)
                 {
                  secondBuySignal=true;
                  if(rsi[j]<=InpLowerExtreme)
                    {
                     buyState=1; firstBuyBottom=rsi[j]; buySetupStartBar=j;
                    }
                  else
                    {
                     buyState=0; firstBuyBottom=EMPTY_VALUE; buySetupStartBar=-1;
                    }
                  secondBuyBottom=EMPTY_VALUE; secondBuyBottomBar=-1;
                 }
              }
           }

         //----- PRICE ENTRY logic. IMPORTANT: pending next-open entry is processed first.
         if(shortMarkupWaitOpen && shortWaitOpenFromBar>=0 && j>shortWaitOpenFromBar)
           {
            double minStopRisk=MathMax((!IsNA(atr[j])?atr[j]:0.0)*0.50,MinTickSize()*3.0);
            double entry=o[j];
            if(IsNA(tradeShortStop) || !(tradeShortStop>entry+minStopRisk))
              {
               tradeShortStop=entry+(!IsNA(atr[j])?atr[j]:0.0)*TIGHT_STOP_ATR;
               tradeShortStopBar=j;
              }
            confirmedShortEntry=true; confirmedShortPrice=entry;
            shortMarkupWaitOpen=false; shortWaitOpenFromBar=-1;
           }

         if(longMarkupWaitOpen && longWaitOpenFromBar>=0 && j>longWaitOpenFromBar)
           {
            double minStopRisk=MathMax((!IsNA(atr[j])?atr[j]:0.0)*0.50,MinTickSize()*3.0);
            double entry=o[j];
            if(IsNA(tradeLongStop) || !(tradeLongStop<entry-minStopRisk))
              {
               tradeLongStop=entry-(!IsNA(atr[j])?atr[j]:0.0)*TIGHT_STOP_ATR;
               tradeLongStopBar=j;
              }
            confirmedLongEntry=true; confirmedLongPrice=entry;
            longMarkupWaitOpen=false; longWaitOpenFromBar=-1;
           }

         // A new RSI second signal starts/restarts the corresponding entry search.
         if(secondSellSignal)
           {
            shortEntryStartBar=(InpUseEntryConfirmation ? j : -1);
            shortEntryState=(InpUseEntryConfirmation ? 1 : 0);
            shortRangeActive=InpUseEntryConfirmation;
            shortSignalBar=(InpUseEntryConfirmation ? j : -1);
            shortRangeHigh=(InpUseEntryConfirmation ? h[j] : EMPTY_VALUE);
            shortRangeHighBar=(InpUseEntryConfirmation ? j : -1);
            shortMarkupWaitOpen=false; shortWaitOpenFromBar=-1;
           }
         if(secondBuySignal)
           {
            longEntryStartBar=(InpUseEntryConfirmation ? j : -1);
            longEntryState=(InpUseEntryConfirmation ? 1 : 0);
            longRangeActive=InpUseEntryConfirmation;
            longSignalBar=(InpUseEntryConfirmation ? j : -1);
            longRangeLow=(InpUseEntryConfirmation ? l[j] : EMPTY_VALUE);
            longRangeLowBar=(InpUseEntryConfirmation ? j : -1);
            longMarkupWaitOpen=false; longWaitOpenFromBar=-1;
           }

         if(shortRangeActive)
           {
            if(IsNA(shortRangeHigh) || h[j]>=shortRangeHigh)
              {
               shortRangeHigh=h[j]; shortRangeHighBar=j;
              }
           }
         if(longRangeActive)
           {
            if(IsNA(longRangeLow) || l[j]<=longRangeLow)
              {
               longRangeLow=l[j]; longRangeLowBar=j;
              }
           }

         if(shortEntryState>0 && shortEntryStartBar>=0 && j-shortEntryStartBar>InpEntryWindowBars)
           {
            shortEntryState=0; shortEntryStartBar=-1;
           }
         if(longEntryState>0 && longEntryStartBar>=0 && j-longEntryStartBar>InpEntryWindowBars)
           {
            longEntryState=0; longEntryStartBar=-1;
           }

         // First body-qualified candle only arms. Entry happens on the following processed candle.
         if(shortEntryState>0 && BodyBelowLinePercent(o[j],c[j],entryLine[j])>=InpFastBodyPercent)
           {
            tradeShortStop=shortRangeHigh; tradeShortStopBar=shortRangeHighBar;
            shortMarkupWaitOpen=true; shortWaitOpenFromBar=j;
            shortRangeActive=false; shortSignalBar=-1; shortRangeHigh=EMPTY_VALUE;
            shortRangeHighBar=-1; shortEntryState=0; shortEntryStartBar=-1;
           }
         if(longEntryState>0 && BodyAboveLinePercent(o[j],c[j],entryLine[j])>=InpFastBodyPercent)
           {
            tradeLongStop=longRangeLow; tradeLongStopBar=longRangeLowBar;
            longMarkupWaitOpen=true; longWaitOpenFromBar=j;
            longRangeActive=false; longSignalBar=-1; longRangeLow=EMPTY_VALUE;
            longRangeLowBar=-1; longEntryState=0; longEntryStartBar=-1;
           }
        }

      //--- post-state display values
      bool sellActive=(sellState>0);
      bool buyActive=(buyState>0);
      gSellActive[j]=sellActive;
      gBuyActive[j]=buyActive;

      if(highlightPane && sellActive)
        {
         SellFillTop[si]=100.0; SellFillBottom[si]=0.0;
        }
      if(highlightPane && buyActive)
        {
         BuyFillTop[si]=100.0; BuyFillBottom[si]=0.0;
        }

      if(sellActive && !IsNA(firstSellPeak)) MaxSecondPeakBuffer[si]=firstSellPeak-InpMinLowerHighGap;
      if(buyActive && !IsNA(firstBuyBottom)) MinSecondBottomBuffer[si]=firstBuyBottom+InpMinLowerHighGap;

      SellStateBuffer[si]=(double)sellState;
      BuyStateBuffer[si]=(double)buyState;
      if(!IsNA(firstSellPeak)) FirstSellPeakBuffer[si]=firstSellPeak;
      if(!IsNA(firstBuyBottom)) FirstBuyBottomBuffer[si]=firstBuyBottom;

      if(firstSellSignal) FirstSellSignalBuffer[si]=rsi[j];
      if(firstBuySignal) FirstBuySignalBuffer[si]=rsi[j];
      if(secondSellSignal) SecondSellSignalBuffer[si]=rsi[j];
      if(secondBuySignal) SecondBuySignalBuffer[si]=rsi[j];

      gFirstSellSignal[j]=firstSellSignal;
      gFirstBuySignal[j]=firstBuySignal;
      gSecondSellSignal[j]=secondSellSignal;
      gSecondBuySignal[j]=secondBuySignal;

      if(confirmedShortEntry)
        {
         ConfirmedShortBuffer[si]=confirmedShortPrice;
         gConfirmedShort[j]=true;
         gConfirmedShortPrice[j]=confirmedShortPrice;
         gConfirmedShortStopBar[j]=tradeShortStopBar;
         gConfirmedShortStop[j]=tradeShortStop;
        }
      if(confirmedLongEntry)
        {
         ConfirmedLongBuffer[si]=confirmedLongPrice;
         gConfirmedLong[j]=true;
         gConfirmedLongPrice[j]=confirmedLongPrice;
         gConfirmedLongStopBar[j]=tradeLongStopBar;
         gConfirmedLongStop[j]=tradeLongStop;
        }

      // MT5 popup alerts for retest and confirmed-entry conditions.
      if(InpEnablePopupAlerts && j==latestProcessed)
        {
         if(secondSellSignal && t[j]!=gLastRetestSellAlert)
           {
            Alert(_Symbol," ",EnumToString(_Period),": RSL Top and Bottom Scalp: bearish retest signal.");
            gLastRetestSellAlert=t[j];
           }
         if(secondBuySignal && t[j]!=gLastRetestBuyAlert)
           {
            Alert(_Symbol," ",EnumToString(_Period),": RSL Top and Bottom Scalp: bullish retest signal.");
            gLastRetestBuyAlert=t[j];
           }
         if(confirmedShortEntry && t[j]!=gLastEntrySellAlert)
           {
            Alert(_Symbol," ",EnumToString(_Period),": RSL Top and Bottom Scalp: confirmed SHORT entry.");
            gLastEntrySellAlert=t[j];
           }
         if(confirmedLongEntry && t[j]!=gLastEntryBuyAlert)
           {
            Alert(_Symbol," ",EnumToString(_Period),": RSL Top and Bottom Scalp: confirmed LONG entry.");
            gLastEntryBuyAlert=t[j];
           }
        }
     }

   if(allowVisualObjects)
      DrawVisiblePriceLayers();
   return rates_total;
  }

// Redraw overlay line/highlight after zooming, resizing, or horizontal scrolling.
void OnChartEvent(const int id,const long &lparam,const double &dparam,const string &sparam)
  {
   if(id==CHARTEVENT_CHART_CHANGE && AllowVisualObjects())
     {
      ApplyPlotColors();
      DrawVisiblePriceLayers(true);
     }
  }
//+------------------------------------------------------------------+
