# Multicurrency Expert

- **Catégorie** : Experts
- **Auteur** : [Sergey Pavlov](https://www.mql5.com/en/users/dc2008)
- **Publié** : 2016-04-13T15:59Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/14940
- **Fichiers** : `exp_multic.mq5`

> A multi-currency (10 currency pairs) Expert Advisor that does not use indicators.

## Description

The trading strategy implemented in this Expert Advisor was tested during the [Championship](https://championship.mql5.com/2012/en/users/DC2008 "https://championship.mql5.com/2012/en/users/DC2008") in 2012.

![Fig. 1. Trade results of the Expert Advisor analog during the MQL5 Automated Trading Championship in 2012.](https://c.mql5.com/18/192/PointChart_compress__1.png "Fig. 1. Trade results of the Expert Advisor analog during the MQL5 Automated Trading Championship in 2012.")

Fig. 1. The multi-currency EA at the ATC 2012.

Upon launch, the Expert Advisor opens positions of all the specified currency pairs with the minimum volume. Once a position becomes losing, it is reversed. If a position is profitable, its volume is increased. Upon reaching the total profit or loss value specified in the parameters, all positions are closed.

The following figure shows the Expert Advisor testing results.

![Fig. 1. Test results for February, 2016](https://c.mql5.com/18/192/TesterGraphReport2016_03_02__1.png "Fig. 2. Test results for February, 2016")

Fig. 2. Test results for February, 2016

**Recommendations:**

* You can use as many currency pairs as you wish. You will only need to edit the EA code and add or delete pairs.
* Trade results will be more stable if you add a filter.
* Consider this EA as a basic template, to which you can add the functionality you need.
