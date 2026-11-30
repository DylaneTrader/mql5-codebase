# Three indicators

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-12-18T19:13Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22550
- **Fichiers** : `Three_indicators.mq5`

> The Expert Advisor is based on OHLC and three indicators: iMACD (Moving Average Convergence/Divergence, MACD), iStochastic (Stochastic Oscillator) and iRSI (Relative Strength Index, RSI)

## Description

**Author of the idea** - [Yury Reshetov](/en/users/reshetov "Yury Reshetov (Reshetov)")

**mq5 code author** - [barabashkakvn](/en/users/barabashkakvn)

The Expert Advisor works both on netting and hedging accounts. The EA works at the moment of forming a new bar only, and allows holding only one position in the market. It compares Open prices and values of three indicators: iMACD (Moving Average Convergence/Divergence, MACD), iStochastic (Stochastic Oscillator) and iRSI (Relative Strength Index, RSI).

When searching for parameters, users can run optimization in the "1 minute OHLC" tick generation mode.

For more convenient search, the working timeframe has been added to inputs (Work timeframe). This is the timeframe indicators are built on and the EA receives Open prices from. Therefore, the EA is recommended for the M1 timeframe.
