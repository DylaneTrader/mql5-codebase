# Trade on Timer

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2017-01-18T09:05Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/15849
- **Fichiers** : `timer_trade.mq5`

> Simple code that illustrates trading based on the OnTimer event. When the timer triggers, the robot alternately performs buy and sell deals with fixed stop loss and take profit values.

## Description

The code was designed to illustrate the use of the timer. This Expert Advisor opens a deal in random direction the moment a signal from the timer arrives.

If there are open positions present when the timer signal arrives, the EA will skip the timer signal.

Timer parameters, as well as the stop loss and take profit values can be set in the input parameters.

![This EA opens random direction positions on timer signals. ](https://c.mql5.com/18/192/Timer_Trader__1.png "This EA opens random direction positions on timer signals. ")

![In some random cases this random timer trader could be pretty profitable](https://c.mql5.com/18/192/Timer_Trader_Graph__1.png "In some random cases this random timer trader could be pretty profitable")
