# Viral (1M+ views) 4 Hour Range Strategy coded and tested

- **Catégorie** : Experts
- **Auteur** : [Peter Mueller](https://www.mql5.com/en/users/mullerp04)
- **Publié** : 2026-01-10T16:02Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/68082
- **Fichiers** : `DataTraderH4Breakout.mq5`

> This EA is intended to test a popular trading strategy. My own backtest shows that this strategy does not work as it was intended

## Description

Provided for educational purposes; not trading advice. Backtests on EURUSD under my conditions were unprofitable.

The strategy follows the following logic:

1. First the strategy marks the high and the low of the first 4H candle, using the New york time zone.
2. After the first 4H candle is formed the strategy waits for a 5 Minute candle to close outside the Range.
3. If a 5 Minute candle closes above the High and then a 5 Minute candle closes back in the Range, there is a sell signal.
4. If a 5 Minute candle closes below the Low and then a 5 Minute candle closes back in the Range, there is a buy signal.

There was one vague rule the strategy did not follow regarding the orderblock. To avoid trades after the price has overextended beyound the range, a time filter was introduced and if the price stayed above the high or below the low for more than 75 Minutes the trade is marked as invalid.

It is of utmost importance to specify your own broker's GMT offset times and the dates when the switching from Summer time to Winter time (and vica versa). Since this strategy is based on the New York local time, a single error in this can offset the whole strategy.

Here are the input parameters for the strategy:

1. **ServerGMTOffsetWinter**: The GMT offset of the broker's server in winter time.
2. **ServerGMTOffsetSummer**: The GMT offset of the broker's server in summer time. (Can be the same as Winter offset for brokers with fixed GMT offset)
3. **ServerSwitchToSummerMonth**: The month when the broker switches to summer time zone.
4. **ServerSwitchToSummerDay**: The day of month when the broker switches to summer time zone.
5. **ServerSwitchToWinterMonth**: The month when the broker switches to winter time zone.
6. **ServerSwitchToWinterDay**: The day of month when the broker switches to winter time zone.
7. **Lots**: Lotsize

Here are the backtest results of the backtest for EURUSD:

![Equity curve](https://c.mql5.com/18/174/DataTrader4H_backtest.png "Equity curve")

![Backtest report](https://c.mql5.com/18/174/DataTrader_4H_report__1.png "Backtest report")
