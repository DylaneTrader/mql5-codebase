# Expotest

- **Catégorie** : Experts
- **Auteur** : [Iurii Tokman](https://www.mql5.com/en/users/satop)
- **Publié** : 2018-06-16T10:54Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/20676
- **Fichiers** : `Expotest.mq5`

> An Expert Advisor based on indicator SAR.

## Description

The EA uses the indications of SAR for making trading decisions. If the Ask price is higher than the indicator values, we assume buying; if it is lower, then selling.

### Settings

* **TimeFrames** - selecting the chart timeframe for signals from the indicator;
* **SL** - stop loss level;
* **TP** - take profit level;
* **Volume** - volume of orders; if it is 0, the volume will be defined automatically according to the Risk setting;
* **Risk** - risk setting in percents; it runs at Volume = 0;
* **MAGIC** - identifier of the EA's orders;
* **Slippage** - the maximum allowed slippage;
* **step** - price changing step - acceleration factor, for indicator SAR;
* **maximum** - maximum step, for indicator SAR.

![SAR 1](https://c.mql5.com/18/284/cs3gt9231y__1.jpg "SAR 1")

![SAR 2](https://c.mql5.com/18/284/EURUSDM3__2.png "SAR 2")

![SAR 3](https://c.mql5.com/18/284/EURUSDM32__1.png "SAR 3")
