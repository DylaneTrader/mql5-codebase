# MACD

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2017-03-22T16:26Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/17773
- **Fichiers** : `MACD.mq5`

> The implementation of the MACD pattern "Trend continuation".

## Description

**Author of the idea** — [Yuri](/en/users/fortrader.ru "Yuri (fortrader.ru)"), **author of the MQL5 code** — [barabashkakvn](/en/users/barabashkakvn).

The implementation of the MACD pattern "Trend continuation".

The Expert Advisor was written in order to check the efficiency of the trading strategy described by the author.

**Brief description of the strategy:**

1. Time-frame: H1
2. Symbol: EURUSD
3. Volume: 0.1 лот
4. Indicators: MACD 12, 26, 9.

**Searching for a buy signal:**

1. The MACD histogram must form a High above 0.0015
2. Once a Low is formed above 0.0015, the histogram must go below -0.0005 and reverse with a value greater than 0,0005 without going below zero;

**Searching for a sell signal:**

1. The MACD histogram must form a High above -0.0015
2. Once a High is formed above -0.0015, the histogram must take a value higher than -0,0005 and reverse downwards with a value lower than -0,0005 without going above zero
