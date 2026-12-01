# DLMv

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-09-27T15:50Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/21771
- **Fichiers** : `DLMv.mq5`, `FX_Fish_2MA.mq5`

> A trading system based on the FX Fish 2MA indicator.

## Description

**Idea by**: [Scriptor](/en/users/scriptor "Scriptor (Scriptor)")

**MQL5 code author**: [barabashkakvn](/en/users/barabashkakvn)

The Expert Advisors uses signals from the [FX Fish 2MA](/en/code/21767 "FX Fish 2MA") indicator

**Buy signals** - **Fish** is below zero and is crossed by ****Fish Aver****.

**Sell signals** - **Fish** is above zero and is crossed by ****Fish Aver****.

**Fish Aver Aver** can be used either for a more conservative entry or as a position exit signal.

![FX Fish 2MA](https://c.mql5.com/18/286/FX_Fish_2MA__4.png "FX Fish 2MA")

**Input Parameters**

* **Lots** - volume for positions and pending orders
* **Stop Loss**
* **Take Profit**
* **Trailing Stop**
* **Trailing Step**
* **Maximum number of orders to open** - the maximum allowed number of positions and pending orders
* **Distance between positions or distance to Limit order** - the distance between positions or the distance from the current price to place a pending order
* **Use secure profit protection** - enable/disable profit protection
* **Secured profit: close all if profit is bigger than** - the profit size to protect
* **Number of positions to enable the account protection** - the maximum number of positions to enable the profit protection function
* **Use Equity protection** - enable/disable equity protection
* **Equity protection: percent of the account** - percent of equity to protect
* **Use account money protection** - enable/disable balance protection
* **Account money protection** - amount of balance to protect
* **Use trade on Friday** - enable/disable trading on Fridays
* **Positions Time Live in seconds** - position lifetime in seconds
* **Reverse signals** - enable/disable reversal of trading signals
* **Use Limit Orders** - enable/disable placing of pending Limit orders
* **Close Opposite** - enable/disable closing of positions at an opposite signal
* **FX Fish 2MA: Calculate Period** - FX Fish 2MA parameter: period to search for maximum and minimum, in bars
* **FX Fish 2MA: Calculate Price**- FX Fish 2MA parameter: price type for the **Fish** buffer
* **FX Fish 2MA: MA1period** - FX Fish 2MA parameter: averaging period for the **Fish Aver** buffer
* **FX Fish 2MA: MA2period** - FX Fish 2MA: averaging period for the **Fish Aver Aver** buffer
* **magic number** - unique EA identifier

EURUSD, H1:

![DLMv](https://c.mql5.com/18/286/DLMv__1.png "DLMv")
