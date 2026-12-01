# FullDump

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-07-09T12:51Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/21032
- **Fichiers** : `FullDump_.mq5`

> A trading strategy based on indicators iBands (Bollinger Bands, BB) and iRSI (Relative Strength Index, RSI).

## Description

**Idea by**: [Yuri](/en/users/fortrader.ru "Yuri (fortrader.ru)").

**MQL5 code by**: [Vladimir Karputov](/en/users/barabashkakvn "Vladimir Karputov (barabashkakvn)").

### Operation algorithm

Searching for a signal within the interval from bar "0" to **Depth of search**.

**Buying**:

1. RSI must be below 30;
2. The price must reach the lowest Bollinger Band;
3. Then wait until the candlestick moves to above the middle Bollinger Band;
4. Stop Loss is placed below the last local Low. Take Profit is placed above the upper Bollinger Band;
5. As soon as the upper line is reached, the stop must be moved to the breakeven point.

**Sell**:

1. RSI must be above 70;
2. The price must reach the upper Bollinger Band;
3. Then wait until the candlestick moves to below the middle Bollinger Band;
4. Stop Loss is placed above the last local High. Take Profit is placed below the lower Bollinger Band;
5. As soon as the lower line is reached, the stop must be moved to the breakeven point.

### Inputs

* **Lots** - position volume.
* **Bands** - Bands: Averaging period;
* **RSI** - RSI: Averaging period;
* **Indent from High and Low** - indent from High and Low when placing Stop Loss and Take Profit;
* **Depth of search** - number of bars, among which the signal is searched for;
* **magic number** - unique identifier for the EA.

Upon optimization (attention: Non-optimized parameters are in the code; you have to search for the necessary values independently) on EURUSD,H1:

![FullDump](https://c.mql5.com/18/285/FullDump__1.png "FullDump")
