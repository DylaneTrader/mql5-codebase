# Backbone

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2017-03-02T12:13Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/17490
- **Fichiers** : `Backbone.mq5`

> The Expert Advisor idea is based on the constant change of trade direction depending on the TakeProfit, StopLoss and TrailingStop levels.

## Description

**Author of the idea** — [Vladimir](/en/users/gpwr "Vladimir (gpwr)"), **author of the MQL5 code** — [barabashkakvn](/en/users/barabashkakvn).  

The Expert Advisor idea is based on the constant change of trade direction depending on the TakeProfit, StopLoss and TrailingStop levels.

Positions are opened in stages, in the direction opposite to the previously opened positions. The EA does not use any indicators, mathematical models or other complexities. Its profitability is based on the fact that the duration of profitable positions is longer than the duration of losing positions.

Testing results on EURUSD, H1:

![Backbone tester](https://c.mql5.com/18/280/Backbone_tester__1.png "Backbone tester")
