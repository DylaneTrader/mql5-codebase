# Universal_Investor

- **Catégorie** : Experts
- **Auteur** : [Dmitry Fedoseev](https://www.mql5.com/en/users/integer)
- **Publié** : 2012-11-20T11:32Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/1076
- **Fichiers** : `universal_investor.mq5`

> The Expert Advisor operating based on exponential and linear weighted moving averages of the same period.

## Description

This Expert Advisor is rewritten from MQL4 and was originally published here [https://www.mql5.com/en/code/8079](https://www.mql5.com/en/code/8079 "https://www.mql5.com/en/code/8079") by its author [Olek](https://www.mql5.com/en/users/olek "https://www.mql5.com/en/users/olek").

**How It Works**

The operation of the Expert Advisor is based on exponential (EMA) and linear weighted (LWMA) [moving averages](https://www.metatrader5.com/en/terminal/help/indicators/trend_indicators/ma "https://www.metatrader5.com/en/terminal/help/indicators/trend_indicators/ma"). A buy position opens when EMA is above LWMA, while both MA's are going upward. A sell position opens when EMA is below LWMA, while both MA's are going downward.

When EMA gets lower than LWMA, a buy position is closed. When EMA gets higher than LWMA, a sell position is closed.

The lot size for positions to be opened can be fixed or proportional to free margin. There is an additional function to reduce the lot size at losses - the more consecutive losing trades, the smaller the lot size.

The image below shows the performance of the Expert Advisor in the strategy tester's visual mode.

![](https://c.mql5.com/18/186/1__5.png)

**Parameters**

* MovingPeriod - Smoothing period.
* MaximumRisk - Risk (it is used if Lots=0).
* Lots - Lot.
* DecreaseFactor - Lot reduction factor after losing trades. 0 - reduction disabled. The smaller the value, the greater the reduction. Where it is impossible to reduce the lot size, the minimum lot position is opened.
