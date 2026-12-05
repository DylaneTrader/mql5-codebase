# SHE_kanskigor

- **Catégorie** : Experts
- **Auteur** : [Dmitry Fedoseev](https://www.mql5.com/en/users/integer)
- **Publié** : 2012-11-21T10:19Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/1086
- **Fichiers** : `she_kanskigor.mq5`

> The Expert Advisor opens a position at the specified time in the direction opposite to that of yesterday's daily bar.

## Description

This Expert Advisor is rewritten from MQL4 and was originally published here [https://www.mql5.com/en/code/8213](https://www.mql5.com/en/code/8213 "https://www.mql5.com/en/code/8213") by its author [kanskigor.](https://www.mql5.com/ru/users/kanskigor "https://www.mql5.com/ru/users/kanskigor")

### How It Works

The Expert Advisor determines the direction of the last daily bar at a set time and opens a position in the opposite direction (provided that there is no open position).

The image below shows the performance of the Expert Advisor in the strategy tester's visual mode.

![](https://c.mql5.com/18/186/1__13.png)

### Parameters

* Lots - Position volume.
* Profit - Take Profit in points. 0 - no Take Profit.
* Stop - Stop Loss in points. 0 - no Stop Loss.
* Slippage - Permissible slippage in points.
* Symb - trade symbol. If the value is \*, then the chart symbol is used.
* StartTimeHour - The hour when the position opens.
* StartTimeMinute - The minute when the position opens.
