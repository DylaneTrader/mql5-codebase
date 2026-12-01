# Donchain counter

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-06-06T14:22Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/20444
- **Fichiers** : `Donchain_counter.mq5`, `donchian_channel.mq5`

> A trading system based on the Donchian Channel indicator.

## Description

**The author of the idea**: [Scriptor](/en/users/scriptor "Scriptor (Scriptor)").

**The MQL5 code author**: [Vladimir Karputov](/en/users/barabashkakvn "Vladimir Karputov (barabashkakvn)").

The Expert Advisor uses the [Donchian Channel](/en/code/1601 "Donchian Channel - indicator for MetaTrader 5") indicator. Limitations: no more than one position can exist in the market, the next position can be opened not earlier than in 24 hours.

Donchian Channel indicator values are used as signals for opening a position and applying the trailing stop function.

An example of a BUY signal: if the upper buffer of the indicator on the first bar is greater than that on the second bar, open BUY:

![Donchain counter signal BUY](https://c.mql5.com/18/194/Donchain_counter_signal_BUY__1.png "Donchain counter signal BUY")

The lower indicator buffer is analyzed for SELL signals: if the lower buffer of the indicator on the first bar is less than on the second one, it is a signal to open SELL.

### Input Values

* **Lots** - the size of the position to open;
* **Donchian Channel: averaging period** - indicator parameter;
* **Donchian Channel: Time frame** - indicator parameter;
* **Magic number of the strategy** - the unique ID number for the Expert Advisor.

Testing results on EURUSD (with default settings):

![Donchain counter EURUSD H1](https://c.mql5.com/18/194/Donchain_counter_EURUSD_H1__1.png "Donchain counter EURUSD H1")
