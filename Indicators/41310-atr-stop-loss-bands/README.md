# ATR Stop Loss bands

- **Catégorie** : Indicators
- **Auteur** : [Serhad Yildirim](https://www.mql5.com/en/users/mr_schmidt)
- **Publié** : 2022-11-07T00:48Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/41310
- **Fichiers** : `stoploss_factor.mq5`

> Money-managing stop loss baseline indicator for MT5.

## Description

This indicator is used for stop loss placements with ATR as reference and comes in two lines with equal distance from a moving average.

The indicator can also be used for safety measuring of trade entries by using it as a price breakout filter, meaning if price moves too far from your baseline then price would be too directly volatile for a safe trade.

The input settings are

* **ATR period:** ATR period, default at 14
* **ATR factor:** ATR factor, most used factor is 1.5
* **MA period:** Moving average period, 1 resembles price action
* **MA method:** Moving average method, choose from SMA, EMA, SMMA and LWMA

[![The ATR stoploss bands. ](https://c.mql5.com/18/195/atrfactor__3.png "The ATR stoploss bands. ")](https://c.mql5.com/18/195/atrfactor__2.png "https://c.mql5.com/18/105/atrfactor.PNG")
