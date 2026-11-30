# Advisor Based on RSI and Martingale

- **Catégorie** : Experts
- **Auteur** : [Yury Smagin](https://www.mql5.com/en/users/daodzin)
- **Publié** : 2023-09-12T13:46Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/46339
- **Fichiers** : `RSI4Martingale1_5.mq5`

> "This advisor uses the RSI indicator to determine optimal entry and exit points in the market. A unique feature of the advisor is its martingale strategy, which allows for position reversal with an increased lot size during market reversals. The advisor offers flexible trading time settings: you can set a working time range and disable trading during specific hours to filter out news events."

## Description

[![](https://c.mql5.com/18/298/RSI__3.png)](https://c.mql5.com/18/298/RSI__2.png "https://c.mql5.com/18/151/RSI.png")

This advisor utilizes the RSI indicator and performs adaptive search for minimums and maximums to determine optimal entry and exit points in the market. The advisor analyzes the last `BarsForCondition` candles to gauge the current market condition.

### Entry and Exit Strategy

Entry: The advisor opens a position based on signals from the RSI indicator.

* - Buy: if RSI reaches a minimum over the specified `BarsForCondition` bars.
* - Sell: if RSI reaches a maximum over the specified `BarsForCondition` bars.

Exit: Positions are closed upon reaching TakeProfit or StopLoss levels, which are set in points via the `TakeProfit` and `StopLoss` parameters.

### Signal Filtering

* Time: The advisor trades only within the time interval specified between `StartTime` and `EndTime`.
* News Avoidance: The advisor avoids trading during time periods specified in the `NewsTimeToAvoid` parameter.
* Spread: Maximum allowable spread values are set through the `MaxSpread` parameter.

### Additional Settings

Martingale: The advisor can employ a martingale strategy to increase the lot size during market reversals. This feature is activated by the `Upheaval` parameter and the `MartingaleMultiplier`.
