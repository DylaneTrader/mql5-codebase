# Simple FX

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2017-01-19T17:07Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/16877
- **Fichiers** : `Simple_FX.mq5`

> The Expert Advisor is based on moving averages crossing.

## Description

**Author of the idea** — [Glenn Bacon](/en/users/robinhood "Glenn Bacon (RobinHood)"), **author of the mq5 code** — [barabashkakvn](/en/users/barabashkakvn).

The Expert Advisor is based on moving averages crossing.

Simple FX EA trades Forex automatically using the moving averages.  
The MAs feature customizable period, method and type. Order settings (lot size, slippage and magic number) can be changed as well. The EA trades on **any pairs**. The best results are shown on **D1**.

The latest Simple FX version is simplefx2.mq4. It has the following changes:

* Added customizable s/l and t/p
* Fixed s/l and t/p code
* Now, the EA waits for the first MA crossing
* If an order reaches s/l or t/p, the EA waits for the next MA crossing
* Critical variables are saved to file automatically

![](https://c.mql5.com/18/279/chart_1__1.gif)

 

The EAa is very simple. When the short MA is above the long one, the trend is considered bullish. The EA closes sell orders (if any) and opens a buy one. When the short MA is below the long one, the trend is considered bearish. The EA closes its buy orders (if any) and opens a sell one. Thus, the EA remains on the market sliding over bullish and bearish trends.

The Stop\_Loss and Take\_Profit variables are optional which means that their values can be left at zero without affecting the EA operation. If you want more control over the EA, you may change them. For example, if you set Take\_Profit to 20, the EA will open positions with a take profit at 20 pips.
