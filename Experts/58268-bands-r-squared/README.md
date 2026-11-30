# Bands R-squared

- **Catégorie** : Experts
- **Auteur** : [Korollkov](https://www.mql5.com/en/users/korollkov)
- **Publié** : 2025-05-16T11:37Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/58268
- **Fichiers** : `Bands.mq5`

> Simple Expert Advisor with custom R-squared optimisation function

## Description

Good afternoon. The Expert Advisor is based on Bollinger Bands and Donchian Channel.

Sell signal: The Donchian Channel  is falling over the period, the opening price is above the upper boundary of  the Bollinger, and the closing price is below.

Buy signal: The Donchian Channel is rising over the period, the opening price is below the lower boundary of the Bollinger and the closing price is above.

The deal is closed either by stop and take or when the Donchian channel is broken.

There is also a function of R-square calculation in the code of the Expert Advisor.

Here is the EURUSD test from 01/01/2020 to 01/04/2025

![](https://c.mql5.com/18/161/5926769909216.png)

[![](https://c.mql5.com/18/161/2221561041840__1.png)](https://c.mql5.com/18/161/2221561041840.png "https://c.mql5.com/18/161/2221561041840.png")

[![](https://c.mql5.com/18/161/1899544171880__1.png)](https://c.mql5.com/18/161/1899544171880.png "https://c.mql5.com/18/161/1899544171880.png")
