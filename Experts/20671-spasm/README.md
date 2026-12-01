# Spasm

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-06-16T10:41Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/20671
- **Fichiers** : `Spasm.mq5`

> A trading system based on detecting the market volatility.

## Description

**Idea by**: [Evgeny](/en/users/space_cowboy "Evgeny (space_cowboy)").

**MQL5 code by**: [Vladimir Karputov](/en/users/barabashkakvn "Vladimir Karputov (barabashkakvn)").

It trades on the market volatility.

### Inputs

* **Lots** - position volume;
* **Multiplier relative to current volatility** - a multiplier relative the current volatility;
* **Period for the calculation of volatility in bars** - a period in bars for calculating the volatility;
* **Volatility smoothing Mode** - averaging type: 0 - simple moving average, 1 - linear-weighted;
* **Volatility calculation Mode** - the type of calculating the volatility: 1-open/close, 0-High/Low;
* **Stop loss as a percentage of volatility** - Stop Loss in percents of volatility (from 0 to 1);
* **magic number** - unique identifier for the EA.

Testing for all symbols on H1 in the "Every tick" mode from 2017.01.01 to 2018.05.08.

![Spasm all symbols](https://c.mql5.com/18/284/Spasm_all_symbols__1.png "Spasm all symbols")
