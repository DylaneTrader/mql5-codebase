# Bollinger Bands RSI

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-01-22T09:52Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/19459
- **Fichiers** : `Bollinger_Bands_RSI.mq5`

> The Expert Advisor is based on the signals of indicators iBands (Bollinger Bands, BB) and iRSI (Relative Strength Index, RSI).

## Description

**Author of the idea**: [Yuri](/en/users/fortrader.ru "Yuri (fortrader.ru)"), **author of the mq5 code**: [barabashkakvn](/en/users/barabashkakvn).

The strategy uses three main Bollinger Bands indicators: red for "Bollinger Bands: number of standard deviations" specified in parameters, yellow for "Bollinger Bands: number of standard deviations" \* 2.0 and blue for "Bollinger Bands: number of standard deviations" / 2.0:

![Bollinger Bands RSI](https://c.mql5.com/18/282/Bollinger_Bands_RSI__1.png "Bollinger Bands RSI")

Optimization was performed for EURUSD,H1 at the interval from 2017.06.06 to 2017.11.20. The result of a single run in the strategy tester at the interval from 2017.01.06 to 2017.11.20:

![Bollinger Bands RSI result](https://c.mql5.com/18/282/Bollinger_Bands_RSI_result__1.png "Bollinger Bands RSI result")

The following parameters were used:

![Bollinger Bands RSI parameters](https://c.mql5.com/18/282/Bollinger_Bands_RSI_parameters__1.png "Bollinger Bands RSI parameters")
