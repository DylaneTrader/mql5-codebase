# A la "Bobsley" Expert Advisor

- **Catégorie** : Experts
- **Auteur** : [Andrey Kornishkin](https://www.mql5.com/en/users/am2)
- **Publié** : 2011-01-27T14:01Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/275
- **Fichiers** : `bobnaley.mq5`

> The Expert Advisor uses the Moving Average and Stochastic indicators.

## Description

It isn't the original version of ["Mover3MkII"](https://championship.mql5.com/2010/en/users/bobsley "https://championship.mql5.com/2010/en/users/bobsley") Expert Advisor by Boris Odintsov, it's my viewpoint on deals of Automated Trading Championship 2010.

To open positions it uses the signals of [Moving Average](https://www.metatrader5.com/en/terminal/help/indicators/trend_indicators/ma "https://www.metatrader5.com/en/terminal/help/indicators/trend_indicators/ma") and [Stochastic](https://www.metatrader5.com/en/terminal/help/indicators/oscillators/so "https://www.metatrader5.com/en/terminal/help/indicators/oscillators/so") indicators.

EURUSD, M5, every tick, 5-15 lots.

**The strategy****:**

* **Open long position:** MA increases, Stochastic increases and located below the oversold level.
* **Open short position:** MA decreases, Stochastic decreases and located above the overbought level.
* **Close positions:** Stop Loss and Take Profit levels.

![](https://c.mql5.com/18/255/b2__4.gif)

Figure 1. Expert Advisor, tested in optimization period with best parameters.

![](https://c.mql5.com/18/255/b1__4.gif)

Figure 2. Expert Advisor, tested in post-optimization period.

**Input parameters:**

* TakeProfit             =   0.007   -  Take Profit.
* StopLoss               =   0.0035 -  Stop Loss.
* MA\_Period             =      76    - Moving Average period.
* Stoch\_OverSold     =      30     - Stochastic oversold level.
* Stoch\_OverBought  =      70    - Stochastic overbought level.
* Lot                        =   5-15    -  Lots to trade

**Recommendations:**

It's recommended to use this Expert Advisor as a base of your own strategy.
