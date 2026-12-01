# TwoBarsComparison

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-06-16T10:28Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/20635
- **Fichiers** : `TwoBarsComparison.mq5`

> The EA compares the opening prices of the zeroth and the second bar. It moves positions to a breakeven and/or enables trailing.

## Description

**Idea by**: [Dmitriy](/ru/users/budimir "Dmitriy (budimir)").

**MQL5 code by**: [Vladimir Karputov](/en/users/barabashkakvn "Vladimir Karputov (barabashkakvn)").

the EA compares the opening prices (Open) of bar#0 and bar#2:

![Uti_Puti_Trade](https://c.mql5.com/18/284/Uti_Puti_Trade__1.png "Uti_Puti_Trade")

### Inputs

* **Stop Loss (in pips)** - Stop Loss;
* **Take Profit (in pips)** - Take Profit;
* **Trailing Stop (in pips)** - trailing;
* **Trailing Step (in pips)** - trailing step;
* **Breakeven** - breakeven;
* **Breakeven Profit** - profit for breakeven;
* **Lots (or "Lots">0 and "Risk"==0 or "Lots"==0 and "Risk">0)** - position volume (for manual defining);
* **Risk (or "Lots">0 and "Risk"==0 or "Lots"==0 and "Risk">0)** - risk per trade as percent of free margin;
* **magic number** - unique identifier of the EA.

Test results in the "Every tick" mode for all symbols on D1:

![Uti_Puti_Trade All symbols D1](https://c.mql5.com/18/284/Uti_Puti_Trade_All_symbols_D1__1.png "Uti_Puti_Trade All symbols D1")
