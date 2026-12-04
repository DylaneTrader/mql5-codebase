# Trade panel from MasterWindows

- **Catégorie** : Experts
- **Auteur** : [Sergey Pavlov](https://www.mql5.com/en/users/dc2008)
- **Publié** : 2016-04-14T10:03Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/15224
- **Fichiers** : `panel_for_trade.mq5`

> An example of using the MasterWindows library for creating a trade panel.

## Description

The manual trade panel demonstrates the features of the [MasterWindows](/en/code/15059) library. The panel code has been automatically generated using the environment for visual design of interface windows [MasterWindows for MQL5](/en/market/product/15239).

The functionality of the trade panel allows sending requests for the broker to execute trading operations. Market orders are used in this example. You can additionally reduce or increase the volume of a position, close a position, and manage lot size.

![Fig. 1. The trade panel](https://c.mql5.com/18/276/usdjpy-m1-metaquotes-software-corp__1.png "Fig. 1. The trade panel")

Fig. 1. The trade panel

**Recommendations:**

* The [MasterWindows](/en/code/15059) library should be added to the \MQL5\Include\ folder. The library provides adequate operation of the interface windows you create.
* For a better display of created interface windows, use graphical schemes with a black background.
