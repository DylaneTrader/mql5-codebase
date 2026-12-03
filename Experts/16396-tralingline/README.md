# TralingLine

- **Catégorie** : Experts
- **Auteur** : [Alexey Viktorov](https://www.mql5.com/en/users/alexeyvik)
- **Publié** : 2017-01-18T09:29Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/16396
- **Fichiers** : `TralingLine.mq5`

> Virtual Stop Loss or Trailing Stop.

## Description

The Expert Advisor is intended to be used on Forex hedging accounts. It has not been tested on netting accounts.

When a new position appears, the EA draws a trend line, which can be moved as desired.

The trend line will be below the opening price for Buy positions and above the opening price for Sell positions, and also 2 bars to the right (into future), where they will remain and will be moved when a new bar appears.

![](https://c.mql5.com/18/278/eurusd-m5-metaquotes-software-corp__1.png)

If the trend line is later moved, so that it becomes lower than the Buy position, for example, the EA will generate a message indicating the price and profit or loss with which all positions will be closed.

![](https://c.mql5.com/18/278/eurusd-m5-metaquotes-software-corp-3__1.png)
