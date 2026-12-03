# ZZ Fibo Trader

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2017-01-18T09:06Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/16027
- **Fichiers** : `ZZFiboTrader.mq5`

> The ZZ Fibo Trader is a simple illustration of the use of the Simple ZZ Fibo, which plots Fibonacci lines on long impulse waves of the ZigZag. In addition, the algorithm illustrates operation of the parabolic system for moving the stop loss.

## Description

The ZZ Fibo Trader Expert Advisor has been designed to illustrate the use of the [Simple ZZ Fibo](/en/market/product/17687) indicator in a simple trading system.

The [Simple ZZ Fibo](/en/market/product/17687) has been specially designed for use in trading experts. Information on the price values corresponding to the plotted Fibonacci levels are stored to the indicator buffers (from 2 to 8), from where they can be copied to an expert.

The EA opens a position after a reverse breakout of the top level, which is the simplest filter of false breakouts.

To close positions, the EA uses the parabolic system of price trailing (SAR) by Wilder.

![](https://c.mql5.com/18/192/Parameters_Window__1.png)

![EA waits for price to breakethrough one of the fibo. level. In case of reverse breakthrough EA trades in a direction of reverse breakthrough.](https://c.mql5.com/18/192/Chart_Window__2.png "EA waits for price to breakethrough one of the fibo. level. In case of reverse breakthrough EA trades in a direction of reverse breakthrough.")
