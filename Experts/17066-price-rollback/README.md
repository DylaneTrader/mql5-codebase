# Price Rollback

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-07-09T10:29Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/17066
- **Fichiers** : `Price_Rollback.mq5`

> A trading system that only trades on resverse and from Thursday to Friday only.

## Description

**Idea by**: [Scriptor](/en/users/scriptor "Scriptor (Scriptor)").

**MQL5 code by**: [Vladimir Karputov](/en/users/barabashkakvn "Vladimir Karputov (barabashkakvn)").

A trading system that only trades on resverse and from Thursday to Friday only.

### Inputs

* **Lots** - position volume (lot size is set manually, trading with a constant lot size)
* **Stop Loss** (in pips) - stop loss value
* **Take Profit** (in pips) - take profit value
* **Trailing Stop** (in pips) - trailing
* **Trailing Step** (in pips) - trailing step
* **Corridor** - price band
* **Day of week** - day of the week

Default inputs are AUDUSD, M5, and "Every tick based on real ticks":

![](https://c.mql5.com/18/279/2018-06-05_17h22_25__1.png)
