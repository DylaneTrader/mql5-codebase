# Get_Rich_or_Die_Trying_GBP

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2017-08-10T12:56Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/18710
- **Fichiers** : `Get_Rich_or_Die_Trying_GBP.mq5`

> Trades on PERIOD_M1 (M1). Calculates bullish and bearish candlesticks.

## Description

**Author of the idea** — [John Smith](/en/users/scriptor "Scriptor"), **author of the MQL5 code** — [barabashkakvn](/en/users/barabashkakvn).

Positions are only opened at the specified time (+ shift set in "***Additional hour"***). Bullish and bearish bars are counted on PERIOD\_M1 (M1). The money management classes CMoneyFixedMargin and CMoneyFixedRisk are used.

**Inputs:**

* Stop Loss
* Take Profit
* Take Profit 2 — used for a program-based closing
* Trailing Stop
* Trailing Step
* Money Management — risk calculation type (percent of free margin or fixed risk value)
* Risk for a deal (in percent) — allowable risk percent value
* Count bars — the number of bars among which bullish and bearish bars will be counted
* Additional hour — shift
* Max positions  — the maximum number of positions

Comparison of lot calculation based on the free margin on GBPUSD,M1:

![Get_Rich_or_Die_Trying_GBP fixed_margin](https://c.mql5.com/18/281/Get_Rich_or_Die_Trying_GBP_fixed_margin__1.png "Get_Rich_or_Die_Trying_GBP fixed_margin")

and the fixed risk value:

![Get_Rich_or_Die_Trying_GBP fixed risk](https://c.mql5.com/18/281/Get_Rich_or_Die_Trying_GBP_fixed_risk__1.png "Get_Rich_or_Die_Trying_GBP fixed risk")

The difference here is only the position load.
