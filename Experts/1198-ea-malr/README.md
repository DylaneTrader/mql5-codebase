# EA_MALR

- **Catégorie** : Experts
- **Auteur** : [Alexander Puzikov](https://www.mql5.com/en/users/im_hungry)
- **Publié** : 2012-12-12T13:13Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/1198
- **Fichiers** : `ea_malr_v_1-01.mq5`, `malr.mq5`

> <p>The Expert Advisor drawn on the basis of the MALR indicator. Trailing stop, lot increase, averaging and reversal functions are available.</p>

## Description

The EA\_MALR Expert Advisor is drawn on the basis of the MALR indicator (the author is unknown). A sell is opened after crossing top to bottom of the <MALRHH> line (the most upper line) by price, a buy is opened after crossing the <MALRLL> line (the lowest line) by price.

It includes the following functions:

* position averaging on a new signal,
* position reversal when the signal changes to the opposite one,
* trailing stop with additional settings,
* lot increase to the set equity drawdown.

**The testing result since 2000 at EURUSD. Initial lot 0.10, initial deposit 10000$, 1:500,** **MetaQuotes-Demo.**

Charts with and without lot increase are represented below.

Averaging and reversal are not used (only Stop Loss/Take Profit are used).

![](https://c.mql5.com/18/258/no_overturn_-_no_averaging_-_no_increase__1.jpg)

![](https://c.mql5.com/18/258/no_overturn_-_no_averaging_-_increase__1.png)

AVERAGING function is enabled (reversal function is disabled).

![](https://c.mql5.com/18/258/no_overturn_-_averaging_-_no_increase__1.png)

![](https://c.mql5.com/18/258/no_overturn_-_averaging_-_increase__1.png)

REVERSAL function is enabled  (averaging function  is disabled).

![](https://c.mql5.com/18/258/overturn_-_no_averaging_-_no_increase__1.png)

![](https://c.mql5.com/18/258/overturn_-_no_averaging_-_increase__1.png)

Both REVERSAL and AVERAGING functions are enabled.

![](https://c.mql5.com/18/258/overturn_-_averaging_-_no_increase__1.png)

![](https://c.mql5.com/18/258/overturn_-_averaging_-_increase__1.png)

The Expert Advisor is protected from data loss when there are bond cutting, errors in networks and restart of the Expert Advisor (terminal).

The main settings of the Expert Advisor (when zero these settings are not used):

* sl/tp - set after opening the position.

* N\_modify\_sltp - the number of times to install Stop Loss/Take Profit in an unsuccessful deal.

* use\_Averaging - enable averaging in the set loss (loss\_forAveraging) in points. Opening of an additional basic lot when a new single directed signal appears.

* loss\_forAveraging - the number of points in loss from the previous open price (last averaging).

* Position\_overturn - position reversal when the signal on the indicator changes to the opposite. Lot reversal multiplies by a reversal coefficient (koff\_multiplication).

* use\_increase - lot increase to the given drawdown (Max\_drawdown) when opening and averaging of the position.

* Trail\_StopLoss - enable trailing stop StopLoss in points (trail). When there are reversal and averaging, trailing stop is saved.

* Activate\_by\_profit - inclusion of trailing stop in set profit in points (profit) from open price. In case of averaging open price is equal to averaging price of all openings.
