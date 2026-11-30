# ssb5_123

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-10-25T16:03Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/21937
- **Fichiers** : `ssb5_123.mq5`

> Defining a signal based on several indicators: iMA (Moving Average, MA), iMACD (Moving Average Convergence/Divergence, MACD), iStochastic (Stochastic Oscillator), iOsMA (Moving Average of Oscillator, OsMA) and iAO (Awesome Oscillator, AO). The indicators are surveyed in a certain sequence.

## Description

**Author of the idea** — [Yury Reshetov](/en/users/reshetov "Yury Reshetov (Reshetov)")

**mq5 code author** — [barabashkakvn](/en/users/barabashkakvn)

**Obtaining trading signals.**

Indicators (iMA (Moving Average, MA), iMACD (Moving Average Convergence/Divergence, MACD), iStochastic (Stochastic Oscillator), iOsMA (Moving Average of Oscillator, OsMA) and iAO (Awesome Oscillator, AO)) are surveyed in a strict sequence: confirmation from all indicators is necessary for a positive signal. If the confirmation chain lacks confirmation even from a single indicator, the entire signal is sorted out.

The EA works only when a new bar appears, so it can be optimized in the "OHLC" ticks generation mode.

EURUSD, H1:

![ssb5_123](https://c.mql5.com/18/287/ssb5_123__1.png "ssb5_123")
