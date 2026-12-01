# EMA 6.12

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-01-22T10:02Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/19546
- **Fichiers** : `EMA_6_12.mq5`

> The Expert Advisor uses the signals of "crossover of two iMAs (Moving Average, MA)". The EA uses Trailing Stop and Take Profit.

## Description

**The author of the idea**: [John Smith](/en/users/scriptor "John Smith (Scriptor)"), **the mq5 code author**: [barabashkakvn](/en/users/barabashkakvn).

The Expert Advisor uses the signals of "crossover of two iMAs (Moving Average, MA)". The EA uses Trailing Stop and Take Profit. Sell positions are closed when a Buy signal appears, and vice versa.

Take profit and trailing stop can be set to 0 to turn them off.

### Input Parameters

* **Lots** - position volume;
* **Take Profit (in pips)** - Take Profit value;
* **Trailing stop (in pips)** - trailing stop value;
* **Trailing Step (in pips)** - trailing step value;
* **MA fast: averaging period** - averaging period of the fast Moving Average;
* **MA slow: averaging period** - averaging period of the slow Moving Average;
* **magic number** - Expert Advisor identifier.

Individual parameters should be selected for each symbol. EA's default parameters are intended for EURUSD,H1. Results:

![EMA 6.12 EURUSD H1](https://c.mql5.com/18/282/EMA_6_12__1.png "EMA 6.12 EURUSD H1")
