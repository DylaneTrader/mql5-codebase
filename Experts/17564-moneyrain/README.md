# MoneyRain

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2017-03-22T15:57Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/17564
- **Fichiers** : `MoneyRain.mq5`

> The Expert Advisor increases the lot size after each of profitable deal, if it was preceded by losing trades. Martingale.

## Description

**Author of the idea** — [Yury Reshetov](/en/users/reshetov "Yury Reshetov (Reshetov)"), **author of the mq5 code** — [barabashkakvn](/en/users/barabashkakvn). 

This is another kind of Martingale, because the Expert Advisor tries to fight back, expecting that the losing series will be replaced by a winning series.

Expert Advisor Input Parameters:

* ma\_period\_DeMarker — DeMarker oscillator period. Optimized with the values from 3 to 100 with step of 1.
* TakeProfit — take profit in pips. Optimized with the values from 10 to 100 with step of 1.
* StopLoss — stop loss in pips. Optimized with the values from 10 to 100 with step of 1.
* lots — lot size of the first order and all orders opened after a losing trade. The parameter is not optimized.
* losseslimit — limit the number of losing trades in a row. The parameter is not optimized. In case the number of losses reaches a limit, the EA stops opening new trades and sends a message e-mail.
* fastoptimize — fast optimization. The parameter is not optimized. If this parameter is true, then the built-in trading system will be optimized fast without using money management. During fast optimization, optimization and testing results will be different.

The EA works only at newly formed bars and open prices. There is no need to optimize it using Every tick mode.

Testing in the "Every tick based on real ticks" mode

![MoneyRain tester](https://c.mql5.com/18/280/MoneyRain_tester__1.png "MoneyRain tester")
