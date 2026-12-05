# Multik

- **Catégorie** : Experts
- **Auteur** : [Andrey Kornishkin](https://www.mql5.com/en/users/am2)
- **Publié** : 2010-08-09T11:24Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/158
- **Fichiers** : `multik.mq5`

> The Multicurrency Expert Advisor.

## Description

**Real author:**

This Expert Advisor is based on the idea, presented in the article [Creating an Expert Advisor, which Trades on a Number of Instruments.](/en/articles/105)

It trades on the EURUSD and GBPUSD daily bars. It buys when [MA](https://www.metatrader5.com/en/terminal/help/indicators/trend_indicators/ma "https://www.metatrader5.com/en/terminal/help/indicators/trend_indicators/ma") is upwards, and sells when [MA](https://www.metatrader5.com/en/terminal/help/indicators/trend_indicators/ma "https://www.metatrader5.com/en/terminal/help/indicators/trend_indicators/ma") downwards.

It uses a special function for money management. The testing period was the Last year.

**Input parameters:**

* Symb\* - symbol;
* Trade\* - trade allowed;
* Per\* - MA period;
* ApPrice\* - applied price (close price by default);
* MaMethod\* - Moving Average method (Simple MA by default);
* StLoss\* - Stop Loss in points;
* TkProfit\* - Take profit in points;
* Lots\* - Position volume;
* Slippage\* - Slippage.

![Multicurrency Expert Advisor](https://c.mql5.com/18/255/Image_1__1.png "Multicurrency Expert Advisor")

![Multicurrency Expert Advisor](https://c.mql5.com/18/255/Image_2__1.png "Multicurrency Expert Advisor")

**Recommendations:**

It isn't recommeded to use it in a real trade.
