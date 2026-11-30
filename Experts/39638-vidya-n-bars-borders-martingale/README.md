# VIDYA N Bars Borders Martingale

- **Catégorie** : Experts
- **Auteur** : [Vladimir Karputov](https://www.mql5.com/en/users/barabashkakvn)
- **Publié** : 2022-06-08T15:15Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/39638
- **Fichiers** : `VIDYA_N_Bars_Borders.mq5`, `VIDYA_N_Bars_Borders_Martingale.mq5`

> Martingale based on custom indicator 'VIDYA N Bars Borders'

## Description

**Advisor**

The EA receives signals from the custom indicator '[VIDYA N Bars Borders](/en/code/39574)'. Before executing a trading signal, the EA checks the current profit - if the profit is negative, then the signal is executed with an increased lot (the 'Position Increase Ratio' setting works).

![VIDYA N Bars Borders Martingale](https://c.mql5.com/18/296/2022-06-08_15h31_06__1.png "VIDYA N Bars Borders Martingale")

Pic. 1. VIDYA N Bars Borders Martingale

The EA can hold both 'BUY' and 'SELL' positions at the same time:

![VIDYA N Bars Borders Martingale](https://c.mql5.com/18/296/2022-06-08_15h23_47__1.png "VIDYA N Bars Borders Martingale")

Pic. 2. VIDYA N Bars Borders Martingale

All positions will be closed if the EA reaches profit (in money) '**Profit target**'.
