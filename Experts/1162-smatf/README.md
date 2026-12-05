# Smatf

- **Catégorie** : Experts
- **Auteur** : [Dmitry Fedoseev](https://www.mql5.com/en/users/integer)
- **Publié** : 2012-12-11T15:08Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/1162
- **Fichiers** : `smatf.mq5`

> The Expert Advisor analyses many Moving Averages from three timeframes

## Description

The Expert Advisor is rewritten from MQL4, the author is [zotkindm](https://www.mql5.com/en/users/zotkindm1 "https://www.mql5.com/en/users/zotkindm1"), link to the source [https://www.mql5.com/en/code/8004](https://www.mql5.com/en/code/8004 "https://www.mql5.com/en/code/8004").

**How it works**

The Expert Advisor analyses many [Moving Averages](https://www.metatrader5.com/en/terminal/help/indicators/trend_indicators/ma "https://www.metatrader5.com/en/terminal/help/indicators/trend_indicators/ma") from several timeframes (by 5 Moving Averages on 3 timeframes) and the [AC](https://www.metatrader5.com/en/terminal/help/indicators/bw_indicators/ao "https://www.metatrader5.com/en/terminal/help/indicators/bw_indicators/ao") indicators (total 2 on 2 timeframes). The power of the signal is calculated by the indicators state (high or low), the input signals can be performed on all signals or only by a high signal.

The image 1 shows the performance of the Expert Advisor in the tester's visual mode, the image 2 shows the results of the tester.

![](https://c.mql5.com/18/186/1__35.png) 

Fig. 1. Deals in the Expert Advisor tester.

![](https://c.mql5.com/18/186/2__7.png)

Fig. 2. The results of work of the Expert Advisor for the last month (09.2012) at EURUSD M15.

**Parameters**

* TF1, TF2, TF3 - Timeframes.
* maTrendPeriodv\_1, maTrendPeriodv\_2, maTrendPeriodv\_3, maTrendPeriodv\_4, maTrendPeriodv\_5 - The period of the Moving Average.
* Shift - The bar on which the indicators are checked: 0 - forming bar, 1 - first formed bar.
* OpenLevel - Open level is 0 or 1.
* CloseLevel - Close level is 0 or 1, 2 - off.
* Lots - Lot.
* StopLoss - Stop Loss in points, 0 - without Stop Loss.
* TakeProfit - Take Profit in points, 0 - without Take Profit.
* Trailing - Trailing stop level; when the value is 0, the trailing stop is disabled.
