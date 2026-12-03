# Moving Average Trade System

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2017-03-02T11:37Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/17400
- **Fichiers** : `Moving_Average_Trade_System.mq5`

> The strategy is based on Moving Averages with the periods of 5/20/40/60.

## Description

**Author of the idea** — [Yuri](/en/users/fortrader.ru "Yuri (fortrader.ru)"), **author of the MQL5 code** — [barabashkakvn](/en/users/barabashkakvn).

The strategy is based on Moving Averages with the periods of 5/20/40/60.

**The algorithm of the trading strategy:**  
1. Building four SMAs (Simple Moving Average) with the periods of 5/20/40/60;  
2. Work in М30, symbol EUR/USD, lots 0,1;  
3. STOP LOSS: 60п. (EUR/USD)

**Buy:**  
1. SMA40 crosses SMA60 from bottom up;  
2. Close at the reverse crossing.

**Sell:**  
1. SMA40 crosses SMA60 from top down;

2. Close at the reverse crossing.

Results in EURUSD, M30:

![Moving Average Trade System tester](https://c.mql5.com/18/280/Moving_Average_Trade_System_tester__1.png "Moving Average Trade System tester")
