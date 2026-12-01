# breakdown

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-08-23T13:08Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/21457
- **Fichiers** : `breakdown.mq5`

> At the beginning of a new day, the EA places pending Buy Stop and Sell Stop orders by High and Low of the previous day.

## Description

**Author of the idea**: [arist0](/en/users/arist0 "arist0 (arist0)")

**MQL5 code author**: [barabashkakvn](/en/users/barabashkakvn)

The EA works with pending Buy Stop and Sell Stop orders. At the start of the day, pending orders from the previous day are deleted. New Buy Stop and Sell Stop orders are placed at **Minimum distance** above High and below Low.

If a pending order is triggered and the position becomes profitable, trailing is applied to it.

When any of pending orders is triggered, the remaining pending order is removed. This is done in [OnTradeTransaction](/en/docs/basis/function/events#ontradetransaction "MQL5 Reference → Language Basics → Functions → Event Handling Functions → OnTradeTransaction"): DEAL\_ENTRY\_IN (market entry) is searched for.

### Inputs

* **Stop Loss** - stop loss;
* **Take Profit** - take profit;
* **Trailing Stop** - trailing;
* **Trailing Step** - trailing step;
* **Minimum distance** - minimum indent from High and Low of the previous day;
* **Risk in percent for a deal from a free margin** - risk per trade;
* **magic number** - unique EA identifier.

EURUSD,M15:

![breakdown](https://c.mql5.com/18/286/breakdown__1.png "breakdown")
