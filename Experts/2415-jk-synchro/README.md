# JK Synchro

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-06-16T09:51Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/2415
- **Fichiers** : `JK_synchro.mq5`

> No indicators: Only Open and Close price analysis. Input parameters: Stop Loss, Take Profit, and Trailing.

## Description

**Idea by**: [Scriptor](/ru/users/scriptor "Scriptor (Scriptor)").

**MQL5 code by**: [Vladimir Karputov](/en/users/barabashkakvn "Vladimir Karputov (barabashkakvn)").

The EA analyzes the Open and Close between zero bar (the rightmost bar in the chart) to bar **Number of candles for analysis**. New positions may only be opened, if the following three requirements are met:

1. As of now, the EA has opened fewer positions than **Number of candles for analysis**;
2. The latest trading server time known is within the range from **Start hour** and **End hour**; and
3. Upon opening the last position more than **Pause between transactions** seconds have elapsed.

You can define (or even completely disable) parameters, such as Stop Loss, Take Profit, and Trailing.

### Inputs

* Stop Loss;
* Take Profit;
* Trailing Stop;
* Trailing Step;
* Lots;
* Risk;
* Maximum number of positions;
* Number of candles for analysis;
* Pause between transactions;
* Start hour;
* End hour.

For each symbol and timeframe, a separate optimization of input parameters is required.
