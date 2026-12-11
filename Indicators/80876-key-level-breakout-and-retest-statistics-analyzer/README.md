# Key Level Breakout And Retest Statistics Analyzer

- **Catégorie** : Indicators
- **Auteur** : [Luke John Smith](https://www.mql5.com/en/users/market-)
- **Publié** : 2026-12-11T03:10Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/80876
- **Fichiers** : `MQLXpert_Key_Level_Breakout_Retest_Statistics_Analyzer_v1_10.mq5`

> Analyses PDH/PDL, PWH/PWL and session highs/lows for breakouts, sweeps and retests with target/stop, MFE/MAE, heatmap and CSV statistics.

## Description

### Key Level Breakout & Retest Statistics Analyzer

Key Level Breakout & Retest Statistics Analyzer is a MetaTrader 5 research indicator designed to statistically analyse how price historically interacts with important market levels.

Rather than simply drawing previous highs and lows, the indicator detects thousands of historical interactions and measures what happened after each event.

It provides target-before-stop statistics, MFE/MAE, directional follow-through, session statistics, hourly and weekday performance, interaction breakdowns, level breakdowns and a complete 7×24 heatmap.

![](https://c.mql5.com/18/564/01_Key_Level_Analyzer_All_Levels_Overview.png)

## Supported Key Levels

The analyser supports:

* Previous Day High / Low
* Previous Week High / Low
* Asia Session High / Low
* London Session High / Low
* New York Session High / Low
* All Levels combined

Session hours are configurable and use broker history timestamps.

## Interaction Types

Four different price interactions are analysed:

### Breakout

A breakout occurs when price closes beyond a key level by at least the configured minimum breakout distance.

For a high:

```
double confirmPrice = level + MinimumBreakoutPoints * _Point;

bool breakout = previous.close <= level
             && current.close >= confirmPrice;
```

For a low, the logic is reversed.

### Sweep / Rejection

A sweep occurs when price trades beyond the level by the configured minimum sweep distance but closes back on the original side.

```
double sweepPrice = level + MinimumSweepPoints * _Point;

bool sweep = previous.close <= level
          && current.high >= sweepPrice
          && current.close <= level;
```

This allows liquidity-style level sweeps and failed breakouts to be analysed separately from confirmed closes beyond the level.

### Retest Success

After a confirmed breakout, the analyser searches forward for a return to the broken level.

A configurable tolerance defines the retest zone.

```
bool touched = rates[j].low <= level + zone
            && rates[j].high >= level - zone;

if(touched)
{
   if(breakoutDirection > 0)
      success = rates[j].close >= level;
   else
      success = rates[j].close <= level;
}
```

A successful retest means price returns to the level and closes on the breakout side.

### Retest Failure

If the retest closes back through the broken level, it is classified separately as a failed retest and analysed in the opposite direction.

The indicator can analyse any individual interaction type or all four together.

![](https://c.mql5.com/18/564/02_Key_Level_Analyzer_Retest_Success.png)

## Direction Filtering

Analysis can be restricted to:

* Bullish + Bearish
* Bullish only
* Bearish only

The filtering is applied before the event is added to the statistical dataset:

```
if(DirectionFilter == DIRECTION_BULLISH_ONLY && direction < 0)
   return;

if(DirectionFilter == DIRECTION_BEARISH_ONLY && direction > 0)
   return;
```

## Target Before Stop Analysis

For every detected event, the analyser checks whether a configurable target or stop distance was reached first.

Example:

**Target: 500 points**  
**Stop: 500 points**  
**Lookahead: 10 bars**

For bullish events:

```
target = entry + TargetPoints * _Point;
stop   = entry - StopPoints * _Point;

targetHit = rates[j].high >= target;
stopHit   = rates[j].low <= stop;
```

The logic is reversed for bearish events.

## Same-Bar Handling

Historical OHLC data cannot reveal the exact sequence when both the target and stop occur inside the same candle.

The indicator therefore provides three selectable rules:

* Stop First
* Target First
* Exclude

The handling is explicit:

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
```

The default **Stop First** setting provides the conservative interpretation.

## Maximum Favourable and Adverse Excursion

For each event the indicator measures:

**MFE - Maximum Favourable Excursion**

The maximum movement in the expected direction during the forward analysis window.

**MAE - Maximum Adverse Excursion**

The maximum movement against the expected direction.

These statistics can help evaluate whether particular key levels or interaction types historically produced strong continuation, excessive adverse movement or poor follow-through.

## Forward Follow-Through

Directional movement is measured after:

* 1 bar
* 3 bars
* 5 bars
* 10 bars

Positive values indicate movement in the direction of the detected event.

Negative values indicate price finished against that direction.

## Interaction Performance

The dashboard separately displays historical statistics for:

* Breakout
* Sweep / Rejection
* Retest Success
* Retest Failure

Each section includes signal count, target-before-stop win rate, average MFE and average MAE.

## Level Performance

Results are also separated by level source:

* Previous Day
* Previous Week
* Asia H/L
* London H/L
* New York H/L

This makes it possible to compare how different market levels historically behaved using the same statistical framework.

![](https://c.mql5.com/18/564/03_Key_Level_Analyzer_London_HL.png)

## Signal Session Performance

Every detected event is classified according to the broker-time session in which it occurred:

* Asia
* London
* New York
* Other

The dashboard reports signal count, target-before-stop rate, MFE and MAE for each session.

## 7 × 24 Heatmap

The heatmap displays the historical target-before-stop rate for every weekday and broker-hour combination.

Green cells indicate higher historical target-hit rates.

Red cells indicate lower historical target-hit rates.

Grey cells indicate that no resolved samples were available.

The dashboard also identifies the historically best and worst hours and weekdays, subject to the configured minimum sample requirement.

## Configurable Inputs

The indicator includes settings for:

* Analysis timeframe
* Level source
* Interaction type
* Direction filter
* Maximum bars to scan
* Minimum breakout distance
* Minimum sweep distance
* Retest tolerance
* Retest lookahead
* MFE / MAE forward window
* Target distance
* Stop distance
* Target/stop lookahead
* Same-bar rule
* Asia session hours
* London session hours
* New York session hours
* Minimum samples for rankings
* Dashboard position and sizing
* CSV filename

## CSV Export

Pressing **EXPORT CSV** creates a detailed historical report inside the terminal's MQL5\Files directory.

The export contains the detected events together with their level source, interaction type, direction and forward-performance statistics, plus summary data for further research in spreadsheet or statistical software.

![](https://c.mql5.com/18/564/04_Key_Level_Analyzer_CSV_Export.png)

## Important

This indicator is a historical research and statistical analysis tool.

It does not open, modify or manage trades.

Historical statistics do not guarantee future market behaviour and should be used as research data rather than as a prediction of future results.

**Developed by MQLXpert**

**Code for Traders. By Traders.**
