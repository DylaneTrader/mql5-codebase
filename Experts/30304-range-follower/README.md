# Range Follower

- **Catégorie** : Experts
- **Auteur** : [Boris](https://www.mql5.com/en/users/mokara)
- **Publié** : 2020-07-24T17:12Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/30304
- **Fichiers** : `RangeFollower.mq5`

> this expert opens trade in the direction of the trend when specific rate of average daily range has been passed.

## Description

* This expert opens trade in the direction of the trend (buy for uptrend, sell for downtrend) if a specific rate of average daily range has been exceeded.
* Average daily range is calculated by ATR indicator with period of 20 bars.
* Default rate is 80 percent. if 80% of average daily range is exceeded it opens trade.
* Default stop-loss is daily high for sell order, daily low for buy order.
* Default take-profit is remaining part of the average range in pips.
* This expert is only for intraday trading, so opened positions will be automatically closed at midnight.
* Expert is successful on long body candles, unsuccessful on long tail candles.

[![Example](https://c.mql5.com/18/293/audjpy-h4-metaquotes-software-corpx1b__1.png "Example")](https://c.mql5.com/18/293/audjpy-h4-metaquotes-software-corpq1s__1.png "https://c.mql5.com/18/92/audjpy-h4-metaquotes-software-corpq1s.png")

* Comments are self-explanatory.
* **Trend:** intraday trend.
* **Average:** Daily ATR for 20 bars.
* **Trigger:** level of which trade will open if it is reached.
* **Rest:** remaining part of average range after trigger range is subtracted. also take-profit in pips.
* **Daily:** range between daily high and low.
* **To High:** distance to daily high in pips.
* **To Low:** distance to daily low in pips.
* **Trade Opened:** true if trade is opened.
* **Range Reached:** true if trigger level has been passed.
* **Seconds Left:** seconds left until midnight. 24:00. after reached opened order is closed automatically if sl or tp is not reached.
* **End Time:** time when the opened position will get closed and start new setup at.
