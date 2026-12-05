# T3MA(MTC)

- **Catégorie** : Experts
- **Auteur** : [Dmitry Fedoseev](https://www.mql5.com/en/users/integer)
- **Publié** : 2012-12-10T09:35Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/1150
- **Fichiers** : `t3ma-alarm.mq5`, `t3madmtcb.mq5`

> The Expert Advisor on the T3MA-ALARM indicator

## Description

The Expert Advisor is rewritten from MQL4, the author is [SAW](https://www.mql5.com/en/users/saw1 "https://www.mql5.com/en/users/saw1"), link to the source [https://www.mql5.com/en/code/7904](https://www.mql5.com/en/code/7904 "https://www.mql5.com/en/code/7904").

**How it works**

The Expert Advisor operates on signals of the T3MA-ALARM indicator.

The image shows the performance of the Expert Advisor in the strategy tester's visual mode.

![](https://c.mql5.com/18/186/11__3.png)

**Parameters**

* Lots - Lot.
* StopLoss - Stop Loss in points, 0 - without Stop Loss.
* TakeProfit - Take Profit in points, 0 - without Take Profit.
* Shift - The bar on which the indicators are checked: 0 - forming bar, 1 - first formed bar.
* RevClose - Close a position by the opposite signal.
* MAPeriod - The period of MA.
* MAShift - Shift of MA.
* MAMethod - The method of MA.
* MAPrice - The price of MA.
