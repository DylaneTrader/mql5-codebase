# 1H EUR_USD

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-09-27T15:10Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/21672
- **Fichiers** : `1H_EUR_USD.mq5`

> The Expert Advisor utilizes the High and Low analysis, as well as one iMACD (Moving Average Convergence/Divergence, MACD) and two iMAs (Moving Average, MA).

## Description

**Idea by**: [Alberto Tortella](/en/users/alberto_jazz "Alberto Tortella (Alberto_jazz)")

**MQL5 code author**: [barabashkakvn](/en/users/barabashkakvn)

### Input Parameters

* **Lots** - position volume (always fixed, dynamic calculation is not used);
* **Stop Loss** - stop loss ("0.0" == off);
* **Take Profit** - take profit ("0.0" == off);
* **Trailing Stop** - trailing stop ("0.0" == off);
* **Trailing Step** - trailing step;
* **Number of elements (check iHighest and iLowest)** - amount of bars, among which the highest and the lowest bars will be searched

* **Moving Average First** - parameters of the first Moving Average:
  + MA First: averaging period;
  + MA First: horizontal shift;
  + MA First: smoothing type;
  + MA First: type of price or handle.

* **Moving Average Second** - parameters of the second Moving Average:
  + MA Second: averaging period;
  + MA Second: horizontal shift;
  + MA Second: smoothing type;
  + MA Second: type of price or handle.

* **MACD** - MACD indicator parameters:
  + MACD: period for Fast average calculation;
  + MACD: period for Slow average calculation;
  + MACD: period for their difference averaging;
  + MACD: type of price.

* **magic number** - unique EA identifier.

EURUSD, H1, "Every tick based on real ticks":

![1H EUR_USD](https://c.mql5.com/18/286/1H_EUR_USD__1.png "1H EUR_USD")
