# EA Stop Order

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-06-06T12:48Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/20304
- **Fichiers** : `EA_Stop_Order.mq5`

> The Expert Advisor places a grid of pending Buy Stop and Sell Stop orders.

## Description

**Author of the idea**: [Vladimir Khlystov](/en/users/cmillion "Vladimir Khlystov (cmillion)"), **MQL5 code author**: [barabashkakvn](/en/users/barabashkakvn).

The Expert Advisor places a grid of pending Buy Stop and Sell Stop orders. When the profit reaches or exceeds **Profit purpose**, all positions are closed and all pending orders are deleted. After that the cycle is repeated anew.

### Input Values

* **Profit purpose** (in money) - profit target in money;
* **Use Buy stop** - enable/disable Buy Stop orders;
* **Use Sell stop** - enable/disable Sell Stop orders;
* **Maximum pending orders** - the maximum number of orders of each type;
* **StopLoss ("0" -> off)**;
* **TakeProfit ("0" -> off)**;
* **Distance from current price** - distance from the current price;
* **Lots** - the lot size of the first order;
* **Lot Ratio** - lot increase ratio; if you do not want to increase lot, set the parameter to 1.0;
* **magic number** - unique identifier for the EA.

Example of testing in the "Every tick based on real ticks" mode on EURUSD:

![EA Stop Order](https://c.mql5.com/18/283/EA_Stop_Order__1.png "EA Stop Order")
