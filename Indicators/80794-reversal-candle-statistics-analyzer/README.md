# Reversal Candle Statistics Analyzer

- **Catégorie** : Indicators
- **Auteur** : [Luke John Smith](https://www.mql5.com/en/users/market-)
- **Publié** : 2026-12-09T16:15Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/80794
- **Fichiers** : `MQLXpert_Reversal_Candle_Statistics_Analyzer_v1_01.mq5`

> Analyses historical Engulfing, Pin Bar and Outside Bar patterns by target-hit rate, MFE/MAE, session, hour and weekday.

## Description

### Reversal Candle Statistics Analyzer

Reversal Candle Statistics Analyzer is a MetaTrader 5 indicator designed to statistically analyse historical reversal candle patterns on the current symbol and selected timeframe.

Instead of simply marking candle patterns on the chart, the indicator measures what happened **after each historical signal**.

It can analyse thousands of historical occurrences and display target-hit rates, Maximum Favourable Excursion, Maximum Adverse Excursion, forward price movement, session performance and a complete hourly/weekday heatmap.

![](https://c.mql5.com/18/564/01_Reversal_Candle_Statistics_Engulfing.png)

## Supported Patterns

The indicator supports:

* Bullish and Bearish Engulfing candles
* Rejection / Pin Bar candles
* Outside Bars

Each pattern can be analysed using:

* Bullish + Bearish
* Bullish only
* Bearish only

![](https://c.mql5.com/18/564/02_Reversal_Candle_Statistics_Pin_Bar.png)

### Engulfing Detection

Engulfing patterns compare the current candle body with the previous candle body:

```
bool bullish = previousBearish
            && currentBullish
            && current.open <= previous.close
            && current.close >= previous.open;

bool bearish = previousBullish
            && currentBearish
            && current.open >= previous.close
            && current.close <= previous.open;
```

### Rejection / Pin Bar Detection

Rejection candles use configurable wick-to-body ratios and close-location requirements:

```
double body = MathAbs(bar.close-bar.open);
double range = bar.high-bar.low;

double upperWick = bar.high-MathMax(bar.open,bar.close);
double lowerWick = MathMin(bar.open,bar.close)-bar.low;

double closeLocation = (bar.close-bar.low) / range * 100.0;

bool bullish = lowerWick/body >= MinimumWickBodyRatio
            && lowerWick > upperWick
            && closeLocation >= MinimumCloseLocationPercent;

bool bearish = upperWick/body >= MinimumWickBodyRatio
            && upperWick > lowerWick
            && closeLocation <= (100.0-MinimumCloseLocationPercent);
```

### Outside Bar Detection

Outside Bars require the current candle to exceed both sides of the previous candle's range:

```
bool outside = current.high > previous.high
            && current.low < previous.low;

if(outside)
{
   if(current.close > current.open)
      return(1);

   if(current.close < current.open)
      return(-1);
}
```

## Target Before Stop Analysis

For every detected pattern, the indicator checks whether a configurable price target or stop distance was reached first.

For example:

**Target: 500 points**  
**Stop: 500 points**  
**Lookahead: 10 candles**

The dashboard then calculates the historical percentage of resolved patterns where the target was reached before the stop.

Three same-candle handling methods are available:

* Stop First
* Target First
* Exclude

This is important because historical OHLC data cannot determine which price level was touched first when both levels occur inside the same candle.

The analyser handles this explicitly:

```
if(targetHit && stopHit)
{
   if(SameBarRule == SAME_BAR_EXCLUDE)
   {
      resolved = false;
      targetWin = false;
      return;
   }

   resolved = true;
   targetWin = (SameBarRule == SAME_BAR_TARGET_FIRST);
   return;
}

if(targetHit)
{
   resolved = true;
   targetWin = true;
   return;
}

if(stopHit)
{
   resolved = true;
   targetWin = false;
   return;
}
```

## 

## Maximum Favourable and Adverse Excursion

The analyser measures:

**Maximum Favourable Excursion (MFE)**  
The maximum favourable movement after the pattern.

**Maximum Adverse Excursion (MAE)**  
The maximum adverse movement after the pattern.

The calculation adapts automatically to bullish and bearish signals:

```
if(direction > 0)
{
   favourable = (rates[j].high-entry)/_Point;
   adverse    = (entry-rates[j].low)/_Point;
}
else
{
   favourable = (entry-rates[j].low)/_Point;
   adverse    = (rates[j].high-entry)/_Point;
}

if(favourable > mfe)
   mfe = favourable;

if(adverse > mae)
   mae = adverse;
```

These statistics can help determine whether particular reversal patterns historically produced meaningful follow-through or excessive adverse movement.

## Forward Follow-Through

The dashboard also measures directional movement after:

* 1 candle
* 3 candles
* 5 candles
* 10 candles

Directional follow-through is calculated relative to the detected reversal direction:

```
if(direction > 0)
   return((rates[future].close-rates[i].close)/_Point);

return((rates[i].close-rates[future].close)/_Point);
```

Positive values indicate movement in the expected reversal direction.

## Hour and Weekday Heatmap

The 7 × 24 heatmap displays the historical **target-before-stop win rate** for each weekday and broker-hour combination.

Green cells indicate higher historical target-hit rates.

Red cells indicate lower historical target-hit rates.

Grey cells indicate that no resolved samples were available.

The analyser also identifies:

* Best historical hour
* Worst historical hour
* Best historical weekday
* Worst historical weekday

## Session Statistics

Signals are grouped into configurable trading sessions:

* Asia
* London
* New York
* Other

For each session the indicator displays:

* Number of signals
* Target-before-stop win rate
* Average MFE
* Average MAE

Session assignment supports sessions that cross midnight:

```
if(start < end)
   return(hour >= start && hour < end);

return(hour >= start || hour < end);
```

Session hours are based on broker server time and can be adjusted through the inputs.

## Configurable Inputs

The indicator includes controls for:

* Analysis timeframe
* Pattern type
* Bullish / Bearish direction
* Maximum historical bars
* Minimum candle body size
* Minimum wick-to-body ratio
* Minimum close-location percentage
* MFE / MAE forward bars
* Target distance
* Stop distance
* Target/stop lookahead
* Same-bar handling
* Session hours
* Minimum samples for ranking
* Dashboard position and sizing

## CSV Export

Pressing **EXPORT CSV** creates a detailed report inside the MetaTrader 5 MQL5\Files directory.

The export contains every detected historical pattern with:

* Date and time
* Direction
* Hour
* Weekday
* Session
* Entry price
* Target/stop result
* MFE
* MAE
* 1-candle follow-through
* 3-candle follow-through
* 5-candle follow-through
* 10-candle follow-through

A statistical summary is also included.

![](https://c.mql5.com/18/564/04_Reversal_Candle_Statistics_CSV_Export.png)

## Important

The indicator performs historical statistical analysis only.

It does not place, modify or manage trades.

Historical statistics do not predict future market behaviour and should be used as research data rather than as a guarantee of future results.

Times shown by the indicator are based on broker history timestamps.

**Developed by MQLXpert**

**Code for Traders. By Traders.**
