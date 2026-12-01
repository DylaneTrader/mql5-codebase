# Above Below MA

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-09-27T15:41Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/21733
- **Fichiers** : `Above_Below_MA.mq5`

> An Expert Advisor based on the iMA (Moving Average, MA) indicator.

## Description

**Idea by**: [Scriptor](/en/users/scriptor "Scriptor (Scriptor)")

**MQL5 code author**: [barabashkakvn](/en/users/barabashkakvn)

### How it works

The Expert Advisor uses the iMA (Moving Average, MA) indicator. It compares the open price of bar #0 and the Moving Average values on bars #0 and #1. If there is already an open position in the direction of the new signal, this signal will be ignored. The Expert Advisor performs operation on every tick.

### Signals

* **BUY opening signal**: bar #0 Open price is below MA #0 **AND** the ASK price is below MA #0 **AND** MA #1 is below MA #0.
* **SELL opening signal**: bar #0 Open price is above MA #0 **AND** the BID price is above than MA #0 **AND** MA #1 is above MA #0.

A position is closed when an opposite signal occurs, i.e. a SELL position will be closed upon the emergence of a BUY signal.

![Above Below MA](https://c.mql5.com/18/286/Above_Below_MA__1.png "Above Below MA")
