# Aeron JJN Scalper EA

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-04-18T17:18Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/20195
- **Fichiers** : `Aeron_JJN_Scalper_EA.mq5`

> The Expert Advisor places pending Buy Stop and Sell Stop orders. Includes checks for the minimum distance of orders in points (SYMBOL_TRADE_STOPS_LEVEL).

## Description

**The author of the idea**: [Hemant Agarwal](/en/users/aeroninfo "Hemant Agarwal (aeroninfo)"), **the MQ5 code author**: [barabashkakvn](/en/users/barabashkakvn).

The Expert Advisor places pending Buy Stop and Sell Stop orders.

The EA searches through an array of the last 100 bars for the prices to be used for pending orders. The price of the placed order is calculated taking into account the minimum allowed distance for that symbol (SYMBOL\_TRADE\_STOPS\_LEVEL).

### Input Parameters

* **Lots** - the volume for pending orders
* **Trailing Stop (in pips)** - trailing value
* **Trailing Step (in pips)** - trailing step value
* **Reset time** (minutes) - pending order lifetime in minutes;
* **Doji diff 1** - minimum size of bar #1;
* **Doji diff 2** - minimum size of the bar following bar #1;
* **magic number** - unique identifier for the EA.

Symbol USDJPY, H1:

![Aeron JJN Scalper EA](https://c.mql5.com/18/283/Aeron_JJN_Scalper_EA__1.png "Aeron JJN Scalper EA")
