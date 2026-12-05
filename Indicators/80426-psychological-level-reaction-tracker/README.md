# Psychological Level Reaction Tracker

- **Catégorie** : Indicators
- **Auteur** : [Luke John Smith](https://www.mql5.com/en/users/market-)
- **Publié** : 2026-12-03T06:02Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/80426
- **Fichiers** : `PsychologicalLevelReactionTracker.mq5`

> Free MQL5 indicator that plots 00, 25, 50 and 75 psychological price levels and tracks historical touches, rejections, breakouts and sweeps with dashboard statistics and alerts.

## Description

Psychological Level Reaction Tracker is a free MetaTrader 5 indicator designed to monitor how price interacts with key psychological price levels.

The indicator automatically plots major and quarter psychological levels and analyses historical price behaviour around them.

It does not open trades and does not provide guaranteed trading signals.

## Main Features

* Automatic 00, 25, 50 and 75 psychological price levels.
* Automatic level spacing for different market types.
* Optional manual major-level spacing.
* Historical touch counting.
* Rejection classification.
* Breakout classification.
* Sweep-and-return classification.
* Average historical reaction distance.
* Real-time dashboard.
* Optional broker-time session filter.
* Popup alerts.
* Optional push notifications.
* Configurable colours and line styles.
* Designed to work across different symbols and timeframes.

## Psychological Levels

The indicator divides each major psychological price interval into four sections:

* 00 - Major psychological level.
* 25 - First quarter level.
* 50 - Midpoint psychological level.
* 75 - Third quarter level.

Major levels are highlighted separately from the intermediate quarter levels.

The spacing can be calculated automatically according to the instrument price scale or manually configured by the user.

![](https://c.mql5.com/18/563/01_Psychological_Level_Reaction_Tracker_XAUUSD.png)

![](https://c.mql5.com/18/563/02_Psychological_Level_Reaction_Tracker_EURUSD.png)

![](https://c.mql5.com/18/563/03_Psychological_Level_Reaction_Tracker_US30.png)

## Historical Reaction Statistics

The indicator analyses historical candles around each psychological level and records how price reacted after reaching the level.

The dashboard displays:

* Total historical touches.
* Rejections.
* Breakouts.
* Sweeps.
* Percentage distribution of each reaction type.
* Average reaction distance.
* Current nearest psychological level.
* Distance from current price to that level.

These statistics describe historical price behaviour only.

They should not be interpreted as guaranteed trading signals or predictions of future price movement.

## Alerts

The indicator can generate an alert when current price approaches a psychological level.

Available alert options include:

* Terminal popup alerts.
* MetaQuotes push notifications.
* Configurable alert distance.

The alert message displays the symbol, timeframe, psychological level type and price.

Example:

XAUUSD H1 reached psychological level 50 at 3650.00

## Input Parameters

### Level Settings

* **AutoMajorStep:** Automatically determines the major psychological level spacing.
* **ManualMajorStep:** Manually defines the major level spacing when automatic mode is disabled.
* **LevelsAboveBelow:** Number of quarter levels displayed above and below current price.
* **ShowLevelLabels:** Displays the 00, 25, 50 and 75 labels.

### Historical Statistics

* **HistoryBars:** Number of historical bars analysed.
* **ConfirmationBars:** Number of bars used to classify the price reaction.
* **TouchTolerancePoints:** Distance from a level counted as a touch.
* **SweepPenetrationPoints:** Minimum penetration used when identifying a sweep.
* **UseSessionFilter:** Enables or disables session-based historical filtering.
* **SessionStartHour:** Broker-server session start hour.
* **SessionEndHour:** Broker-server session end hour.

### Alerts

* **EnableAlerts:** Enables psychological level alerts.
* **AlertDistancePoints:** Distance from the nearest level required to trigger an alert.
* **PopupAlert:** Enables terminal popup alerts.
* **PushNotification:** Enables MetaQuotes push notifications.

### Display

* Configurable major, midpoint and quarter-level colours.
* Configurable line styles and widths.
* Optional dashboard.
* Adjustable dashboard position.

## Usage

1. Copy PsychologicalLevelReactionTracker.mq5 into the MQL5\Indicators folder.
2. Compile the indicator in MetaEditor.
3. Attach it to any MetaTrader 5 chart.
4. Configure the psychological level spacing if required.
5. Adjust historical analysis and alert settings according to your preference.

The automatic spacing provides a practical default across common Forex, metals, indices and cryptocurrency markets.

Manual spacing can be used where a specific instrument requires a different psychological price scale.

## Important Information

The indicator analyses historical and current price behaviour only.

It does not execute trades automatically.

The displayed statistics are historical observations and do not guarantee that price will react in the same way in the future.

Trading financial markets carries a high level of risk. Profits are not guaranteed and financial losses can occur.

Users should perform their own analysis and testing before making trading decisions.

Developed by MQLXpert

Code for Traders. By Traders.
