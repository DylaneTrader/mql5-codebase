# SAR trading v2.0

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-01-22T10:04Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/19608
- **Fichiers** : `SAR_trading_v2_0.mq5`

> Trading signals are generated based on a comparison of two trend indicators: iMA (Moving Average, MA) and iSAR (Parabolic SAR). The EA works on the zero bar, only one position can be open. Trailing stop is used.

## Description

**Author of the idea**: [Sergey Kazachenko](/en/users/cronex "Sergey Kazachenko (Cronex)"), **mq5 code author**: [barabashkakvn](/en/users/barabashkakvn).

Trading signals are generated based on a comparison of two trend indicators: iMA (Moving Average, MA) and iSAR (Parabolic SAR). The EA works on the zero bar, only one position can be open. Position trailing.

Input parameters are divided into two groups. The main group contains trading settings:

* **Lots** - position volume;
* **Stop Loss (in pips)** - stop loss value (Attention! The 0 value disables the function, and a position may never be closed);
* **Take Profit (in pips)** - take profit value (Attention! The 0 value disables the function, and a position may never be closed);
* **Trailing Stop (in pips)** - trailing value;
* **Trailing Step (in pips)** - trailing step value.

Indicator parameters are set in the second group. A different timeframe can be specified in indicator settings.

Results of testing in the "Every tick" mode on EURUSD, H1:

![SAR trading v2.0](https://c.mql5.com/18/282/SAR_trading_v2_0__1.png "SAR trading v2.0")
