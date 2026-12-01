# DojiTrader

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-01-22T10:04Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/19603
- **Fichiers** : `DojiTrader.mq5`

> The Expert Advisor trades using the "Japanese Doji Candlestick" pattern.

## Description

**The author of the idea**: [John Smith](/en/users/scriptor "John Smith (Scriptor)"), **the mq5 code author**: [barabashkakvn](/en/users/barabashkakvn).

The Expert Advisor trades using the Japanese [Doji](https://www.investopedia.com/terms/d/doji.asp "/go?link=https://www.investopedia.com/terms/d/doji.asp") Candlestick pattern.

![Doji](https://c.mql5.com/18/282/Doji__1.png "Doji")

The Doji candlestick has practically no body, it only has shadows. But this code provides the "Maximum Doji height" setting, in which you can set the height of the candlestick body.

Only one open position is allowed. If the EA accidentally opens more than one position, all positions will be closed. The EA performs trading operations on a new bar (when a new bar emerges), and checks the previous three bars (skipping the zero bar). If a "doji" like bar is detected, a signal to open a position is generated.

### Input Parameters

* **Lots** - position volume;
* **Stop Loss (in pips)** - Stop Loss value;
* **Take Profit (in pips)** - Take Profit value;
* **Start hour** - trading start time;
* **End hour** - trading end time;
* **Maximum Doji height** - the maximum height of the Doji candlestick;
* **magic number** - Expert Advisor identifier.

Example of testing on EURUSD, H1:

![DojiTrader EURUSD H1](https://c.mql5.com/18/282/DojiTrader_EURUSD_H1__1.png "DojiTrader EURUSD H1")
