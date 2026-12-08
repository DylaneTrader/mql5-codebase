# EMA Cross Break-Even Trigger Study with Trade Journal

- **Catégorie** : Experts
- **Auteur** : [Kenichiro Sakamoto](https://www.mql5.com/en/users/app.develop.sk)
- **Publié** : 2026-12-08T07:55Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/80731
- **Fichiers** : `BreakEvenTest.mq5`

> A test Expert Advisor for the break-even rule. A simple EMA cross entry with an optional break-even stop and a CSV journal that records, for 8 trigger levels, whether each level was reached and whether price came back to the entry.

## Description

Moving the stop loss to the entry price once a trade is in profit is one of the most used trade-management rules. This Expert Advisor tests whether the rule changes the expectancy of a strategy, or only how its results look. The entry is deliberately plain, so the effect of the break-even setting is easy to isolate.

### How it works

On a new bar of the signal timeframe the EA checks the last closed bar. When the fast EMA crosses the slow EMA, it opens one market position in the direction of the cross. The stop loss is SL\_ATR times ATR(14), which defines 1R, and the take profit is TP\_R times R. Only one position is open at a time and signals during a trade are ignored.

If the break-even trigger is above zero, the stop is moved once the open profit reaches that many R. The new stop is the entry price plus the lock in R. The modification is sent only when the new stop is valid for the stops level and the freeze level of the symbol, so the rule does not fill the log with rejected requests.

With a log tag set, every closed trade is written to a CSV file in the common Files folder. Each line holds the result in R, the exit reason, the maximum favourable excursion and, for the levels 0.25R to 2R, whether the level was reached and whether price came back to the entry afterwards. One run with break-even off can therefore predict the result of every break-even setting.

![](https://c.mql5.com/18/564/be_fig1.png)

In our tests on gold, USDJPY and EURUSD, trades came back to the entry about as often as a driftless random walk predicts, so the saved losers and the cut winners cancelled out. The chart below shows the change in mean R for each trigger level.

![](https://c.mql5.com/18/564/be_fig2.png)

### Inputs

* **Signal timeframe** - Timeframe of the EMAs, the ATR and the new-bar check.
* **Fast EMA / Slow EMA** - Periods of the two EMAs. The fast period must be smaller.
* **Stop distance in ATR(14)** - Stop loss distance; this distance is 1R.
* **Take profit in R** - Target distance as a multiple of R.
* **Break-even trigger in R** - Profit in R that moves the stop. 0 switches break-even off.
* **Break-even lock in R** - New stop = entry + this many R (0 = exact entry). Must be smaller than the trigger.
* **Risk per trade** - Percent of the balance that is lost at the stop loss.
* **CSV name suffix** - The journal is written to bev\_<suffix>.csv in the common Files folder. Empty = no journal.
* **Magic number** - Identifies the positions of this EA.

### Notes

Before every order the EA checks the stops level, the freeze level and the free margin, and the lot is calculated from the stop distance and the risk percent. To test a break-even input on another strategy, record the same two flags per trade, compute the share of trades that came back to the entry and then went on to the stop, and compare it with the share at which break-even neither helps nor hurts.
