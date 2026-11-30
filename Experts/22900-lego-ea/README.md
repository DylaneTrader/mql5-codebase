# Lego EA

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-11-20T12:55Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22900
- **Fichiers** : `Lego_EA.mq5`

> The Expert Advisor combines signals from several indicators. It can also follow a certain indicator.

## Description

**The author of the idea** - [Roman](/en/users/romari "Roman (Romari)")

**mq5 code author** - [barabashkakvn](/en/users/barabashkakvn)

The Expert Advisor combines signals from several indicators:

* iCCI (Commodity Channel Index, CCI)
* iMA (Moving Average, MA)
* iStochastic (Stochastic Oscillator)
* iAC (Acceleration/Deceleration, Accelerator/Decelerator Oscillator, AC)
* iDeMarker (DeMarker, DeM)
* iAO (Awesome Oscillator, AO)

or uses only one of the indicators.

You can combine conditions: use entry signals from one indicator, while using exit signals from another. For example, **CCI: use CCI to open** is responsible for using CCI entry signals, while **CCI: use CCI to close** applies CCI indicator for closing. The principle is the same for other indicators.

Lot size management

If the **Multiply a lot if the last deal was unprofitable** ratio parameter is not equal to "1.0", while the previous position was closed with a loss, the lot of the loss-making position is increased by this ratio.
