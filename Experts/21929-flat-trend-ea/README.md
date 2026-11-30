# Flat Trend EA

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-10-25T16:09Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/21929
- **Fichiers** : `Flat_Trend_EA.mq5`, `FlatTrend.mq5`

> EA based on FlatTrend indicator. You can also include working time.

## Description

**The author of the idea**: [Scriptor](/en/users/scriptor "Scriptor (Scriptor)")

**MQL5 code author**: [barabashkakvn](/en/users/barabashkakvn)

The EA uses the [FlatTrend](/en/code/21926 "FlatTrend") indicator:

The indicator defines the market state: flat or trend.

Interpretation of the histogram color buffers when setting "**signal timeframe**" PERIOD\_CURRENT:

![FlatTrend](https://c.mql5.com/18/194/FlatTrend_v_2__3.png "FlatTrend")

If Use hour flag is enabled - from **Start Hour** to **End Hour** on the bar #**Current bar**, the **FlatTrend** is surveyed. If a signal is present, open **Buy** or **Sell**. Set a stop loss (only if **Stop Loss** is not "0.0") and a take profit (only if **Take Profit** is not "0.0").

Trailing is activated if **Trailing Stop** is not "0.0".

Test on EURUSD, M15 **with these parameters:**

![Flat Trend EA Optimization](https://c.mql5.com/18/194/Flat_Trend_EA_Optimization__1.png "Flat Trend EA Optimization")

![Flat Trend EA](https://c.mql5.com/18/194/Flat_Trend_EA__1.png "Flat Trend EA")
