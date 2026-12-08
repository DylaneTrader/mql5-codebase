# Session Range Breakout with Daily Realized Loss Cap

- **Catégorie** : Experts
- **Auteur** : [Kenichiro Sakamoto](https://www.mql5.com/en/users/app.develop.sk)
- **Publié** : 2026-12-08T07:55Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/80729
- **Fichiers** : `DailyLossCapTest.mq5`

> A test Expert Advisor that trades a breakout of the session range and has an optional daily realized-loss cap. It shows whether stopping for the day after losses changes the result of a strategy, or only the number of trades.

## Description

A daily loss limit is common advice: when the closed losses of the day reach a set amount, stop trading until tomorrow. This Expert Advisor lets you measure what such a cap really does. It trades a simple session-range breakout and can switch the cap on and off, so the same strategy can be tested with and without it.

### How it works

During the range hours (server time) the EA tracks the high and the low of the bid. The range is skipped if its height is smaller or larger than set multiples of the daily ATR(14). Between the end of the range and LastEntryHour, a break of the range opens a market position. The stop loss is the opposite side of the range and the take profit is a multiple of the range height.

After each exit a new entry in the same direction needs a fresh break, so the price must first return inside the range. All positions are closed at CloseHour. The lot is calculated from the stop distance and the risk percent of the balance; if even the minimum lot would risk more, the trade is skipped. A hard limit of entries per day is also available.

The daily cap reads the realized profit, swap and commission of this EA (symbol and magic number) from the deal history since the start of the server day. When that sum falls to the cap percent of the balance at the start of the day, no new entries are opened until the next day. The chart below shows the mean result of trades grouped by the number of losses already taken that day.

![](https://c.mql5.com/18/564/dc_fig1.png)

A cap almost always lowers the drawdown, simply because fewer trades are taken. To know whether the cap carries information, compare it with a blind limit on the number of trades per day. In our tests on gold, USDJPY and EURUSD the cap was matched by simply taking one trade per day:

![](https://c.mql5.com/18/564/dc_fig2.png)

### Inputs

* **Range start / Range end** - Server hours of the range. The range end is also the first entry hour.
* **No new entries from this hour** - Last hour in which a new position can be opened.
* **Close everything at this hour** - All positions of the EA are closed from this server hour.
* **Take profit in range heights** - Target distance as a multiple of the range height.
* **Skip the day if range < / > x \* D1 ATR(14)** - Minimum and maximum range height relative to the daily ATR.
* **Hard limit of entries per day** - Maximum number of positions per day. Set 1 or 2 to build the blind control.
* **Risk per trade** - Percent of the balance that is lost at the stop loss.
* **Daily realized-loss cap** - Cap in percent of the day-start balance. 0 switches the cap off.
* **Magic number** - Identifies the positions and deals of this EA.

### Notes

The rules do not depend on the chart timeframe; M15 was used in our tests. Before every order the EA checks the stops level, the freeze level and the free margin. To evaluate a cap on your own strategy, run once without the cap, group the trades by the number of earlier losses on the same day, and compare the capped run with a run that only limits the number of trades.
