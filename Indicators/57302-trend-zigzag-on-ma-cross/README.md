# Trend Zigzag (on ma cross)

- **Catégorie** : Indicators
- **Auteur** : [Conor Mcnamara](https://www.mql5.com/en/users/phade)
- **Publié** : 2025-03-20T15:08Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/57302
- **Fichiers** : `Zigzag_on_macross.mq5`

> A static zigzag which connects the intersections of a moving average crossover

## Description

This is a static zigzag which connects the intersections of two moving average crossovers. It is another way to analyse moving averages.

When the fast period moving average crosses above the slow period moving average, it is a buy signal, and when the fast period moving average crosses under the slow period moving average, it is a sell signal. The zigzag will be forming a green leg at the bullish crossover, and will start the red leg at the next bearish crossover.

As the zigzag is static, it is to be read a certain way:

The formation of a downwards facing red leg is a buy signal, because the next leg will be green.

The formation of an upwards facing green leg is a sell signal, because the next leg will be red.

A backstep is used to help the zigzag legs become valid, and to push away noise that moving averages are naturally victim to. It is up to you which moving average periods work best. This is an experimental indicator with a new zigzag structure that's organized with enum cycles.

[![](https://c.mql5.com/18/160/5192530122120__1.png)](https://c.mql5.com/18/160/5192530122120.png "https://c.mql5.com/18/160/5192530122120.png")
