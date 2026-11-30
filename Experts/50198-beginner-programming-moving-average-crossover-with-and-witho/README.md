# Beginner Programming: Moving Average Crossover with and without Martingale functionality

- **Catégorie** : Experts
- **Auteur** : [Peter Mueller](https://www.mql5.com/en/users/mullerp04)
- **Publié** : 2024-06-10T09:35Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/50198
- **Fichiers** : `MovingAverage.mq5`, `MovingAverageMartinGale.mq5`, `ImportantFunctions.mqh`

> Moving averages are useless. In fact, some argue that the best way to lose money for a beginner are MA-Price crossover strategies. But is it possible to make it work?

## Description

All of the functions used in the Expert Advisor are found in the ImportantFunctions.mqh include file.

There are 2 Expert Advisors, both using the price crossing the moving average as their entry signal, with a simple difference: one uses Martingale when losses occur, and the other does not.

I don't recommend using any of the EAs with a live account, they are made for demonstration purposes only.

### Simple Moving Average EA Inputs:

* **MAPeriod**: The period of the Moving Average indicator.
* **LotSize**: The lot size used to enter trades.
* **TPPoints**: Take profit points.
* **SLPoints**: Stop loss points.

### Moving Average EA with Martingale Inputs:

* **MAPeriod**: The period of the Moving Average indicator.
* **StartingLot**: The lot size used to enter the first trade; this value will increase after a loss.
* **MaxLot**: The maximum lot size. The StartingLot can be increased until this value.
* **TPPoints**: Take profit points. This will increase after a loss.
* **SLPoints**: Stop loss points. This will increase after a loss.
* **LotMultiplier**: The lot size will be multiplied by this value after a loss if it has not reached the MaxLot value yet.
* **TPMultiplier**: The Take profit and Stop loss will both increase by this amount after a loss, providing a recovery edge not only through position sizing but also because of the bigger TP.

The code contains comments, and I've made a YouTube video explaining everything you need to understand.

Thanks for reading!

[![Moving Average without Martingale](https://c.mql5.com/18/197/MovingAverageMartinGalec5fb857_autosave_tTime_0_00_01j14c__1.png "Moving Average without Martingale")](https://c.mql5.com/18/197/MovingAverageMartinGalec5fb857_autosave_2Time_0_00_01714q__1.png "https://c.mql5.com/18/155/MovingAverageMartinGalec5fb857.autosave_2Time_0_00_01714q.png")

[![Moving Average With Martingale](https://c.mql5.com/18/197/MovingAverageMartinGalec5fb857_autosave_iTime_0_00_46608j__1.png "Moving Average With Martingale")](https://c.mql5.com/18/197/MovingAverageMartinGalec5fb857_autosave_gTime_0_00_46008m__1.png "https://c.mql5.com/18/155/MovingAverageMartinGalec5fb857.autosave_gTime_0_00_46008m.png")
