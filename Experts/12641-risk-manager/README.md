# Risk Manager

- **Catégorie** : Experts
- **Auteur** : [Анатолий Сергеев](https://www.mql5.com/en/users/tol1k)
- **Publié** : 2015-04-10T15:46Z
- **Mis à jour** : 2026-09-15T12:54Z
- **Source** : https://www.mql5.com/en/code/12641
- **Fichiers** : `riskmanager.mq5`

> The Expert Advisor controls and limits the overall loss for the account, and the loss for every deal. It includes Trailing Stop for the account.

## Description

The risk manager controls and limits the overall loss for the account, and the loss for every deal.

It includes Trailing Stop for the account. When exceeding the preset values (in %) the open positions are closed by market orders. All pending orders are removed.

A balance check is performed once a day when the date changes. It uses the trade server time, i. e. the time of the last quote.

The EA has been tested on a real account for FORTS derivatives market and on a demo account MetaQuotes-Demo for FOREX.

**Expert Advisor parameters:**

* Day Risk % - maximum percentage of loss for a day.
* Deal Risk % - maximum percentage of loss for every deal. Zero value disables this function.
* Trailing Stop % - trailing stop percentage for a day profit.

![A risk manager for MetaTrader 5](https://c.mql5.com/18/191/4f7f5e__2.png)
