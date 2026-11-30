# Simple EMA Cross EA with SL/TP and Magic Number

- **Catégorie** : Experts
- **Auteur** : [Edgar Alexis Benitez](https://www.mql5.com/en/users/edgarbenitez20)
- **Publié** : 2026-06-19T01:20Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/74135
- **Fichiers** : `EMA_Cross_EA5.mq5`

> A simple Expert Advisor based on the crossover of two EMAs (fast and slow), with configurable Stop Loss, Take Profit, lot size, and Magic Number.

## Description

[![BACTEST](https://c.mql5.com/18/180/Captura_de_pantalla_2026-06-11_111325__1.png "BACTEST")](https://c.mql5.com/18/180/Captura_de_pantalla_2026-06-11_111325.png "https://c.mql5.com/18/180/Captura_de_pantalla_2026-06-11_111325.png")This Expert Advisor implements a classic moving average crossover strategy. It opens a buy position when the fast EMA crosses above the slow EMA, and a sell position when the fast EMA crosses below the slow EMA. Signals are evaluated on each new candle close to avoid duplicate trades within the same bar.

Input parameters:

* Fast EMA period (default: 9)
* Slow EMA period (default: 21)
* Stop Loss in points (default: 300, set to 0 to disable)
* Take Profit in points (default: 600, set to 0 to disable)
* Fixed lot size (default: 0.10)
* Magic Number (unique identifier for trades opened by this EA)
