# exp_Amstell

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-06-16T10:25Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/20630
- **Fichiers** : `exp_Amstell.mq5`

> The EA uses a virtual Take Profit for closing gaining positions. Opening positions with a step. Catch the type of the last position and its price in OnTradeTransaction.

## Description

**Idea by**: [Iurii Tokman](/en/users/satop "Iurii Tokman (satop)").

**MQL5 code by**: [Vladimir Karputov](/en/users/barabashkakvn "Vladimir Karputov (barabashkakvn)").

### EA operation algorithm

At the first start, open a BUY position with the volume of **Lots**. Then monitor (in OnTradeTransaction) all opening positions and remember (separately for BUY and SELL positions) the opening prices:

* If the price of the last opening a BUY position is ABOVE the current Ask price by **Step** - open a new BUY position;
* If the price of the last opening a SELL position is BELOW the current Bid price by **Step** - open a new SELL position.

The virtual Take Profit is monitored, too: As soon as the position profit reaches or exceeds **Virtual Take Profit**, close the position by market.

### Inputs

* **Lots** - the volume of the position to be opened;
* **Virtual Take Profit (in pips)** - virtual Take Profit;
* **Step (in pips)** - the minimum step between the last position price;
* **magic number** - unique identifier for the EA.

![exp_Amstell](https://c.mql5.com/18/284/exp_Amstell__1.png "exp_Amstell")
