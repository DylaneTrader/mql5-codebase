#property copyright "gepabene"
#property description "Marks a user-defined session range (box and lines) and alerts when price breaks it."
#property version   "1.00"
#property indicator_chart_window
#property indicator_buffers 2
#property indicator_plots 2
#property indicator_type1 DRAW_NONE
#property indicator_type2 DRAW_NONE
#property indicator_label1 "Session high"
#property indicator_label2 "Session low"

enum ENUM_BREAK_MODE { BREAK_TOUCH = 0, BREAK_CLOSE = 1 };
input group "Session times"
input string InpSessionStart = "09:00";
input string InpSessionEnd = "10:00";
input string InpLineEnd = "17:00";
input int InpHistoryDays = 10;
input group "Display"
input bool InpShowRectangle = true;
input bool InpShowLines = true;
input color InpRectangleColor = clrLightSteelBlue;
input color InpHighColor = clrLimeGreen;
input color InpLowColor = clrTomato;
input ENUM_LINE_STYLE InpLineStyle = STYLE_SOLID;
input int InpLineWidth = 1;
input group "Buffers"
input bool InpEnableBuffers = true;
input group "Alerts"
input ENUM_BREAK_MODE InpBreakMode = BREAK_TOUCH;
input bool InpPopup = true;
input bool InpPush = false;
input bool InpEmail = false;
input string InpInstanceId = "1";

double HighBuffer[], LowBuffer[];
int startMinute, endMinute, lineMinute;
string prefix;
datetime activeSession = 0, lastBar = 0, lastDay = 0, lastMinute = 0, previousTickTime = 0;
datetime bufferWindowStart = 0;
long previousTickMsc = 0;
struct CachedRange { datetime start; double hi; double lo; };
CachedRange rangeCache[];
bool primed = false, highConsumed = false, lowConsumed = false;
bool m1HistoryNoticePrinted = false;

void DeleteOwnObjects();

void NoticeM1History()
{
   if(m1HistoryNoticePrinted) return;
   Print("M1 history is unavailable or too short; waiting for history and skipping unavailable sessions.");
   m1HistoryNoticePrinted = true;
}

bool ParseClock(const string value, int &minutes)
{
   if(StringLen(value) != 5 || StringGetCharacter(value, 2) != ':') return false;
   for(int i = 0; i < 5; ++i)
   {
      if(i == 2) continue;
      ushort c = StringGetCharacter(value, i);
      if(c < '0' || c > '9') return false;
   }
   int h = (int)StringToInteger(StringSubstr(value, 0, 2));
   int m = (int)StringToInteger(StringSubstr(value, 3, 2));
   if(h > 23 || m > 59) return false;
   minutes = h * 60 + m;
   return true;
}

datetime DayStart(const datetime value)
{
   MqlDateTime parts;
   if(!TimeToStruct(value, parts)) return 0;
   parts.hour = 0; parts.min = 0; parts.sec = 0;
   return StructToTime(parts);
}

void SessionTimes(const datetime day, datetime &start, datetime &end, datetime &lineEnd)
{
   start = day + startMinute * 60;
   end = day + endMinute * 60;
   if(end <= start) end += 86400;
   lineEnd = DayStart(end) + lineMinute * 60;
   if(lineEnd <= end) lineEnd += 86400;
}

bool HistoryReady(const ENUM_TIMEFRAMES period, const datetime from)
{
   datetime newestBar = iTime(_Symbol, period, 0); // Request series initialization before checking its state.
   long synchronized = 0, first = 0;
   bool ready = SeriesInfoInteger(_Symbol, period, SERIES_SYNCHRONIZED, synchronized) && synchronized != 0 &&
                SeriesInfoInteger(_Symbol, period, SERIES_FIRSTDATE, first) && first > 0 && (datetime)first <= from &&
                newestBar > 0;
   if(!ready && period == PERIOD_M1) NoticeM1History();
   return ready;
}

bool RangeFor(const datetime start, const datetime end, double &hi, double &lo)
{
   MqlRates rates[];
   if(!HistoryReady(PERIOD_M1, start)) return false;
   int copied = CopyRates(_Symbol, PERIOD_M1, start, end - 60, rates);
   if(copied <= 0) { NoticeM1History(); return false; }
   hi = rates[0].high; lo = rates[0].low;
   for(int i = 0; i < copied; ++i)
   {
      if(rates[i].high > hi) hi = rates[i].high;
      if(rates[i].low < lo) lo = rates[i].low;
   }
   return true;
}

bool SetInteger(const string name, const ENUM_OBJECT_PROPERTY_INTEGER property, const long value)
{
   if(ObjectSetInteger(0, name, property, value)) return true;
   PrintFormat("ObjectSetInteger failed for %s, error %d", name, GetLastError());
   return false;
}

void DrawRange(const datetime start, const datetime end, const datetime lineEnd, const double hi, const double lo)
{
   string id = prefix + IntegerToString((long)start);
   if(InpShowRectangle)
   {
      string name = id + "_box";
      if(ObjectFind(0, name) < 0 && !ObjectCreate(0, name, OBJ_RECTANGLE, 0, start, hi, end, lo))
         PrintFormat("ObjectCreate failed for %s, error %d", name, GetLastError());
      else
      {
         if(!ObjectMove(0, name, 0, start, hi) || !ObjectMove(0, name, 1, end, lo)) PrintFormat("ObjectMove failed for %s, error %d", name, GetLastError());
         if(!SetInteger(name, OBJPROP_COLOR, InpRectangleColor) || !SetInteger(name, OBJPROP_FILL, true) || !SetInteger(name, OBJPROP_BACK, true) || !SetInteger(name, OBJPROP_SELECTABLE, false)) return;
      }
   }
   if(InpShowLines)
   {
      for(int n = 0; n < 2; ++n)
      {
         string name = id + (n == 0 ? "_high" : "_low");
         double price = (n == 0 ? hi : lo);
         if(ObjectFind(0, name) < 0 && !ObjectCreate(0, name, OBJ_TREND, 0, end, price, lineEnd, price))
         { PrintFormat("ObjectCreate failed for %s, error %d", name, GetLastError()); continue; }
         if(!ObjectMove(0, name, 0, end, price) || !ObjectMove(0, name, 1, lineEnd, price)) PrintFormat("ObjectMove failed for %s, error %d", name, GetLastError());
         if(!SetInteger(name, OBJPROP_COLOR, n == 0 ? InpHighColor : InpLowColor) || !SetInteger(name, OBJPROP_STYLE, InpLineStyle) || !SetInteger(name, OBJPROP_WIDTH, InpLineWidth) || !SetInteger(name, OBJPROP_RAY_RIGHT, false) || !SetInteger(name, OBJPROP_SELECTABLE, false)) return;
      }
   }
}

void NotifyBreak(const string direction, const double price)
{
   string message = StringFormat("%s %s session %s break at %s", _Symbol, EnumToString(_Period), direction, DoubleToString(price, _Digits));
   if(InpPopup) Alert(message);
   if(InpPush && !SendNotification(message)) PrintFormat("Push notification failed: %d", GetLastError());
   if(InpEmail && !SendMail("Session range breakout", message)) PrintFormat("Email failed: %d", GetLastError());
}

bool CurrentPrice(double &price)
{
   MqlTick tick;
   if(!SymbolInfoTick(_Symbol, tick)) return false;
   long mode = 0;
   if(!SymbolInfoInteger(_Symbol, SYMBOL_CHART_MODE, mode)) return false;
   price = (mode == SYMBOL_CHART_MODE_LAST ? tick.last : tick.bid);
   return price > 0;
}

bool PrimeBreaks(const datetime end, const datetime now, const double hi, const double lo)
{
   ENUM_TIMEFRAMES period = InpBreakMode == BREAK_TOUCH ? PERIOD_M1 : _Period;
   datetime currentBar = iTime(_Symbol, _Period, 0);
   if(currentBar <= 0) return false;
   MqlRates rates[];
   if(!HistoryReady(period, end)) return false;
   ResetLastError();
   int count = CopyRates(_Symbol, period, end, now, rates);
   if(count < 0) { if(period == PERIOD_M1) NoticeM1History(); return false; }
   for(int i = 0; i < count; ++i)
   {
      if(rates[i].time < end) continue;
      if(InpBreakMode == BREAK_TOUCH)
      {
         if(rates[i].high > hi) highConsumed = true;
         if(rates[i].low < lo) lowConsumed = true;
      }
      else if(rates[i].time < currentBar)
      {
         if(rates[i].close > hi) highConsumed = true;
         if(rates[i].close < lo) lowConsumed = true;
      }
   }
   if(InpBreakMode == BREAK_TOUCH)
   {
      double price;
      if(!CurrentPrice(price)) return false;
      if(price > hi) highConsumed = true;
      if(price < lo) lowConsumed = true;
   }
   return true;
}

int OnInit()
{
   prefix = "";
   m1HistoryNoticePrinted = false;
   int instanceIdLength = StringLen(InpInstanceId);
   if(instanceIdLength < 1 || instanceIdLength > 8)
   {
      Print("Invalid InpInstanceId: use 1 to 8 ASCII letters or digits.");
      return INIT_PARAMETERS_INCORRECT;
   }
   for(int i = 0; i < instanceIdLength; ++i)
   {
      ushort c = StringGetCharacter(InpInstanceId, i);
      if(!((c >= 'A' && c <= 'Z') || (c >= 'a' && c <= 'z') || (c >= '0' && c <= '9')))
      {
         Print("Invalid InpInstanceId: use 1 to 8 ASCII letters or digits.");
         return INIT_PARAMETERS_INCORRECT;
      }
   }
   if(!ParseClock(InpSessionStart, startMinute) || !ParseClock(InpSessionEnd, endMinute) || !ParseClock(InpLineEnd, lineMinute) || startMinute == endMinute || InpHistoryDays < 1 || InpHistoryDays > 365 || InpLineWidth < 1 || InpLineWidth > 5 || (int)InpLineStyle < (int)STYLE_SOLID || (int)InpLineStyle > (int)STYLE_DASHDOTDOT || (InpBreakMode != BREAK_TOUCH && InpBreakMode != BREAK_CLOSE) || InpRectangleColor == clrNONE || InpHighColor == clrNONE || InpLowColor == clrNONE)
      return INIT_PARAMETERS_INCORRECT;
   if((long)InpRectangleColor < 0 || (long)InpRectangleColor > 0xFFFFFF || (long)InpHighColor < 0 || (long)InpHighColor > 0xFFFFFF || (long)InpLowColor < 0 || (long)InpLowColor > 0xFFFFFF) return INIT_PARAMETERS_INCORRECT;
   if(!SetIndexBuffer(0, HighBuffer, INDICATOR_DATA) || !SetIndexBuffer(1, LowBuffer, INDICATOR_DATA)) return INIT_FAILED;
   if(!ArraySetAsSeries(HighBuffer, true) || !ArraySetAsSeries(LowBuffer, true)) return INIT_FAILED;
   if(!PlotIndexSetDouble(0, PLOT_EMPTY_VALUE, EMPTY_VALUE) || !PlotIndexSetDouble(1, PLOT_EMPTY_VALUE, EMPTY_VALUE)) return INIT_FAILED;
   int subwin = 0; // This indicator is declared in the chart window.
   prefix = "SRB_" + IntegerToString(ChartID()) + "_" + IntegerToString((long)subwin) + "_" + InpInstanceId + "_";
   DeleteOwnObjects();
   if(!IndicatorSetString(INDICATOR_SHORTNAME, "Session Range Breakout") || !IndicatorSetInteger(INDICATOR_DIGITS, _Digits)) return INIT_FAILED;
   return INIT_SUCCEEDED;
}

void DeleteOwnObjects()
{
   if(StringLen(prefix) == 0) return;
   ResetLastError();
   int removed = ObjectsDeleteAll(0, prefix);
   int error = GetLastError();
   if(removed < 0 || error != 0) PrintFormat("Failed to delete indicator objects: %d", error);
}

void OnDeinit(const int reason)
{
   DeleteOwnObjects();
}

int OnCalculate(const int rates_total, const int prev_calculated, const datetime &time[], const double &open[], const double &high[], const double &low[], const double &close[], const long &tick_volume[], const long &volume[], const int &spread[])
{
   if(rates_total <= 0) return prev_calculated;
   if(!ArraySetAsSeries(time, true) || !ArraySetAsSeries(close, true)) return prev_calculated;
   if(prev_calculated == 0)
   {
      bufferWindowStart = 0;
      if(ArrayInitialize(HighBuffer, EMPTY_VALUE) != ArraySize(HighBuffer) || ArrayInitialize(LowBuffer, EMPTY_VALUE) != ArraySize(LowBuffer)) return prev_calculated;
   }
   MqlTick tick;
   if(!SymbolInfoTick(_Symbol, tick) || tick.time <= 0 || tick.time_msc <= 0) return prev_calculated;
   datetime now = tick.time;
   bool liveTick = previousTickMsc > 0 && tick.time_msc > previousTickMsc;
   datetime today = DayStart(now);
   if(today == 0) return prev_calculated;
   datetime currentBar = time[0];
   if(lastBar == 0) lastBar = currentBar;
   bool newBar = currentBar > lastBar;
   datetime minute = (datetime)((long)now / 60 * 60);
   datetime latestDay = today;
   if(today + startMinute * 60 > now) latestDay -= 86400;
   datetime candidateStart, candidateEnd, candidateLineEnd;
   SessionTimes(latestDay, candidateStart, candidateEnd, candidateLineEnd);
   if(now < candidateEnd) latestDay -= 86400;
   bool rebuild = prev_calculated == 0 || newBar || minute != lastMinute || latestDay != lastDay;
   if(latestDay != lastDay || prev_calculated == 0)
   {
      DeleteOwnObjects();
      if(ArrayResize(rangeCache, 0) != 0) Print("Failed to clear range cache");
   }
   // Reuse completed ranges; refresh plots on bar or minute changes.
   if(rebuild)
   {
      datetime oldestStart, oldestEnd, oldestLineEnd;
      SessionTimes(latestDay - (InpHistoryDays - 1) * 86400, oldestStart, oldestEnd, oldestLineEnd);
      datetime clearFrom = oldestEnd;
      if(bufferWindowStart > 0 && bufferWindowStart < clearFrom) clearFrom = bufferWindowStart;
      for(int i = 0; i < rates_total && time[i] >= clearFrom; ++i)
      {
         HighBuffer[i] = EMPTY_VALUE;
         LowBuffer[i] = EMPTY_VALUE;
      }
      bufferWindowStart = oldestEnd;
      // Process the newest session first, so it wins if buffer windows overlap.
      for(int d = 0; d < InpHistoryDays; ++d)
      {
         datetime start, end, lineEnd;
         SessionTimes(latestDay - d * 86400, start, end, lineEnd);
         if(now < end) continue;
         int found = -1;
         for(int j = 0; j < ArraySize(rangeCache); ++j)
            if(rangeCache[j].start == start) { found = j; break; }
         if(found < 0)
         {
            double hi, lo;
            if(!RangeFor(start, end, hi, lo)) continue;
            int size = ArraySize(rangeCache);
            if(ArrayResize(rangeCache, size + 1) != size + 1) continue;
            rangeCache[size].start = start; rangeCache[size].hi = hi; rangeCache[size].lo = lo;
            found = size;
            DrawRange(start, end, lineEnd, hi, lo);
         }
         if(InpEnableBuffers)
         {
            int from = iBarShift(_Symbol, _Period, end, false);
            int to = iBarShift(_Symbol, _Period, lineEnd, false);
            if(from >= 0 && to >= 0)
            {
               if(from >= rates_total) from = rates_total - 1;
               for(int i = from; i >= to && i >= 0; --i)
                  if(time[i] >= end && time[i] <= lineEnd && HighBuffer[i] == EMPTY_VALUE)
                  { HighBuffer[i] = rangeCache[found].hi; LowBuffer[i] = rangeCache[found].lo; }
            }
         }
      }
      lastMinute = minute;
      lastDay = latestDay;
   }
   for(int d = 0; d < InpHistoryDays; ++d)
   {
      datetime start, end, lineEnd;
      SessionTimes(latestDay - d * 86400, start, end, lineEnd);
      // A tick may arrive after the closing boundary of the last eligible bar.
      bool closeAtEnd = InpBreakMode == BREAK_CLOSE && newBar && currentBar <= lineEnd;
      if(now < end || (now > lineEnd && !closeAtEnd)) continue;
      int found = -1;
      for(int j = 0; j < ArraySize(rangeCache); ++j)
         if(rangeCache[j].start == start) { found = j; break; }
      if(found < 0) break;
      double hi = rangeCache[found].hi, lo = rangeCache[found].lo;
      if(activeSession != start)
      {
         activeSession = start; primed = false; highConsumed = false; lowConsumed = false;
      }
      // Recalculation primes historical breaks without resetting consumed flags.
      if(prev_calculated == 0)
      {
         primed = PrimeBreaks(end, now, hi, lo);
         break;
      }
      if(!primed)
      {
         bool observedEnding = liveTick && previousTickTime >= start && previousTickTime < end && minute == end;
         if(observedEnding) primed = true;
         else { primed = PrimeBreaks(end, now, hi, lo); break; }
      }
      if(InpBreakMode == BREAK_TOUCH && liveTick)
      {
         double price;
         if(CurrentPrice(price))
         {
            if(!highConsumed && price > hi) { highConsumed = true; NotifyBreak("high", price); }
            if(!lowConsumed && price < lo) { lowConsumed = true; NotifyBreak("low", price); }
         }
      }
      else if(InpBreakMode == BREAK_CLOSE && liveTick && newBar && rates_total > 1 && time[1] >= end && time[1] == lastBar && currentBar <= lineEnd)
      {
         if(!highConsumed && close[1] > hi) { highConsumed = true; NotifyBreak("high", close[1]); }
         if(!lowConsumed && close[1] < lo) { lowConsumed = true; NotifyBreak("low", close[1]); }
      }
      break;
   }
   if(newBar) lastBar = currentBar;
   if(tick.time_msc > previousTickMsc) { previousTickTime = now; previousTickMsc = tick.time_msc; }
   return rates_total;
}
