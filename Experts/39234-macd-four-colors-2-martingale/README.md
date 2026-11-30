# MACD Four Colors 2 Martingale

- **Catégorie** : Experts
- **Auteur** : [Vladimir Karputov](https://www.mql5.com/en/users/barabashkakvn)
- **Publié** : 2022-05-03T19:02Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/39234
- **Fichiers** : `MACD_Four_Colors_2_Martingale.mq5`, `MACD_Four_Colors_2.mq5`

> Martingale strategy based on custom indicator 'MACD Four Colors 2'

## Description

**EA**

The EA works with a series of positions in one direction: either BUY or SELL (the direction depends on the first deal in the series).

Each subsequent position is opened at the best price and with increased volume.

**Example of a series of SELL positions**

![MACD Four Colors 2 Martingale](https://c.mql5.com/18/295/2022-05-03_19h50_59__1.png "MACD Four Colors 2 Martingale")

Pic. 1. MACD Four Colors 2 Martingale

The series can be closed if: 'Maximum drawdown (in money)' loss is reached or if 'Target profit (in money)' profit is reached
