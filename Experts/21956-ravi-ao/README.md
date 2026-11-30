# Ravi AO

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-10-25T16:00Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/21956
- **Fichiers** : `Ravi_AO.mq5`, `RAVI.mq5`

> The EA is based on iAO (Awesome Oscillator, AO) and RAVI (Range Action Verification Index) indicators.

## Description

**The author of the idea**: [shevss](/en/users/shevss "shevss (shevss)")

**MQL5 code author**: [barabashkakvn](/en/users/barabashkakvn)

The EA uses iAO (Awesome Oscillator, AO) and [RAVI (Range Action Verification Index)](/en/code/16067) indicators. The robot works only when a new bar appears. It handles a single position, therefore it may work both with hedging and netting accounts.

Position open signals:

* Buy: **AO** на баре #2 < 0.0 AND **RAVI** on bar #2 < 0.0 AND **AO** on bar #1 > 0.0 AND **RAVI** on bar #1 > 0.0
* Sell: **AO** on bar #2 > 0.0 AND **RAVI** on bar #2 > 0.0 AND **AO** on bar #1 < 0.0 AND **RAVI** on bar #1 < 0.0

Positions are opened with the volume equal to **Lots**. To disable any of the parameters: stop loss (**Stop Loss**), take profit (**Take Profit**) or trailing (**Trailing Stop**), assign the value of "0.0" to the parameter.

The remaining parameters are **RAVI** ones.

EURUSD, M30:

![Ravi AO](https://c.mql5.com/18/194/Ravi_AO__1.png "Ravi AO")
