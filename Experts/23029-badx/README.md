# BADX

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-11-20T12:48Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23029
- **Fichiers** : `BADX.mq5`

> The Expert Advisor applies iADX (Average Directional Movement Index, ADX) and iBands (Bollinger Bands, BB) indicators

## Description

**The author of the idea** - [Andrey Kornishkin](/en/users/am2 "Andrey Kornishkin (AM2)")

**mq5 code author** - [barabashkakvn](/en/users/barabashkakvn)

The EA opens only one position at a time, therefore it is able to work both on hedging and netting accounts. The EA only operates when a new bar appears. The robot focuses on iADX (Average Directional Movement Index, ADX) and iBands (Bollinger Bands, BB) indicators. In case of slippage, it tries to resend a trading order on the same bar.

![](https://c.mql5.com/18/290/2018-11-01_15h10_29__1.png)

Test without optimization, standard parameters on EURUSD M30:

![](https://c.mql5.com/18/290/2018-11-01_15h15_03__1.png)
