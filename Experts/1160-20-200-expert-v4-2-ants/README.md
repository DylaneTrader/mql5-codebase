# 20_200 expert_v4.2_AntS

- **Catégorie** : Experts
- **Auteur** : [Dmitry Fedoseev](https://www.mql5.com/en/users/integer)
- **Publié** : 2012-12-11T15:05Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/1160
- **Fichiers** : `20_200_expert_v4a2_ants.mq5`

> The Expert Advisor with a very simple price analysis in two bars and with the increasing lot after a loss

## Description

The Expert Advisor is rewritten from MQL4, the author is [AntS](https://www.mql5.com/en/users/ants "https://www.mql5.com/en/users/ants"), link to the source [https://www.mql5.com/en/code/7891](/en/code/7891).

**How it works**

If the price rises, it is a buy, if it falls it is a sell. When loss, a lot must be increased. Price movement is determined by two bars with t1 and t2 shift (open prices), if the difference in prices is more than Delta\_L (for a buy) and Delta\_S (for a sell), then position opens.

The image shows the performance of the Expert Advisor in the strategy tester's visual mode., Fig. 2 shows the results of the tester.

![](https://c.mql5.com/18/186/1__31.png)  
Fig. 1. Deals in the Expert Advisor tester.

![](https://c.mql5.com/18/186/2__5.png)   
Fig. 2. The results of work of the Expert Advisor for the last month (09.2012) at EURUSD M15.

**Parameters**

* t1 - First bar shift.
* t2 - Second bar shift.
* Delta\_L - Price difference of first and the second bars for a long (a buy).
* Delta\_S - Price difference of first and the second bars for a short (a sell).
* TakeProfit\_L - Take Profit in points of a long.
* StopLoss\_L - Stop Loss in points of a long.
* TakeProfit\_S - Take Profit in points of a short.
* StopLoss\_L - Stop Loss in points of a short.
* Lots - Initial position volume when AutoLot=false.
* AutoLot - Proportional lot input.
* BigLotSize - Coefficient for multiplying the lot after a loss.
* OneMult - One multiplication of a lot. After a loss the lot is multiplied with the lot the Expert Advisor opens positions to profit. If false, then each new opening position is multiplied.
* TradeTime - Hour of entry to the trading market.
* MaxOpenTime - Maximum lifetime of the position (in hours).
