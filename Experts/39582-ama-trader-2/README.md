# AMA Trader 2

- **Catégorie** : Experts
- **Auteur** : [Vladimir Karputov](https://www.mql5.com/en/users/barabashkakvn)
- **Publié** : 2022-06-02T18:13Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/39582
- **Fichiers** : `AMA_Trader_2.mq5`

> Trading strategy based on the iAMA (Adaptive Moving Average, AMA) and iRSI (Relative Strength Index, RSI) indicator. Doubling the position at a loss (not Martingale!)

## Description

Version 2 added ' **Time control** ' group and removed ' **Profit limit for close all** ' and ' **Withdrawal** ' parameters. Added trailing lot size control (description of new functions is in the [RSI Dual Cloud EA](/en/code/39497) code).

Checking the trading signal - only at the moment of the birth of a new bar.

When generating a trading signal, the Expert Advisor considers two indicators: iAMA (Adaptive Moving Average, AMA) and iRSI (Relative Strength Index, RSI). The signal itself is created in two steps. On the example of the "Open Buy" signal:

![AMA Trader](https://c.mql5.com/18/296/AMA_Trader__1.png "AMA Trader")

Step 1: RSI Must be below level 30 (this level in the EA is set in the parameter   **RSI Level Down** ). Step 2: The price must overcome the AMA indicator. To search for the optimal combination of two indicators, the **Step Length** parameter is introduced   - distance in bars between Step 1 and Step 2.

**Martingale**

When a trading order is received, we separately request profit for BUY positions and SELL positions. If a trade order is received:

* "Open Buy"

+ if profit on BUY positions is less than 0.0 - open two BUY positions
+ otherwise open one BUY position

* "Open Sell"

+ if profit on SELL positions is less than 0.0 - open two SELL positions
+ otherwise open one SELL position
