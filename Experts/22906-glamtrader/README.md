# GlamTrader

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-11-20T12:55Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22906
- **Fichiers** : `GlamTrader.mq5`, `laguerre.mq5`

> The Expert Advisor uses iMA (Moving Average, MA), iAO (Awesome Oscillator, AO) and custom Laguerre indicators.

## Description

**The author of the idea** - [Scriptor](/en/users/scriptor "Scriptor (Scriptor)")

**mq5 code author** - [barabashkakvn](/en/users/barabashkakvn)

The Expert Advisor uses iMA (Moving Average, MA), iAO (Awesome Oscillator, AO) and custom [Laguerre](/en/code/432) indicators. Stop loss and take profit can be set separately for BUY and SELL positions.

The EA opens only one position at a time, therefore it is able to work both on hedging and netting accounts.

Trading signals:

![GlamTrader](https://c.mql5.com/18/289/GlamTrader__1.png "GlamTrader")

Trailing is applied to positions - trailing parameters (**Trailing Stop** and **Trailing Step**) are similar both for BUY and SELL positions.
