# Hoop master

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2019-01-02T14:41Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23297
- **Fichiers** : `Hoop_master.mq5`

> The Expert Advisor uses Buy Stop and Sell Stop pending orders. Martingale.

## Description

**The author of the idea** - [Yuri](/en/users/fortrader.ru "Yuri (fortrader.ru)")

**mq5 code author** - [barabashkakvn](/en/users/barabashkakvn)

The Expert Advisor uses Buy Stop and Sell Stop pending orders. The EA performs operations at the emergence of a new bar: if there are no positions, as well as no pending Stop orders, the EA places Buy Stop and Sell Stop at the "**Indent**" distance. If none of the orders triggers at the next bar, the EA deletes these pending orders and starts anew.

Once any of the pending orders triggers, the remaining order will be deleted. Trailing stop will be applied to the open position. At the same time, the EA will place two additional pending Stop orders with a doubled lot.

![Hoop master](https://c.mql5.com/18/290/2018-11-19_15h14_34__1.png "Hoop master")
