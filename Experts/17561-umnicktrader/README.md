# UmnickTrader

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-04-18T15:40Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/17561
- **Fichiers** : `UmnickTrader.mq5`

> An MQL5 implementation of the adaptive UmnickTrade Expert Advisor.

## Description

**The author of the idea**: [Victor](/en/users/victorart "Victor (VictorArt)"), **the mq5 code author**: [barabashkakvn](/en/users/barabashkakvn).

An MQL5 implementation of the adaptive [UmnickTrade](/en/code/9176 "Adaptive EA UmnickTrader - Expert Advisor for MetaTrader 4") Expert Advisor.

Explanation from the author of the idea:

General Theory of Trading (GTT): In order to make profit, trade your own function synchronized with the market.

The attached Expert Advisor features the simplest principles of GTT and of adjustment to the market. The Digital Brain (DB) technology was used in the creation of adaptive algorithms. The components of the DB technology are protected with two patents issued in the Russian Federation: No 2257611 and No 2295763.

![](https://c.mql5.com/18/280/Patent1_s__1.jpg)

The EA has one optimizable parameter: StopBase.

All positions are opened by market. Positions are only closed by limit and stop orders.

Testing results on EURUSD, M30, from 2017.06.09 to 2018.02.10:

![UmnickTrader](https://c.mql5.com/18/280/UmnickTrader__1.png "UmnickTrader")
