# TradePad_Sample

- **Catégorie** : Experts
- **Auteur** : [MetaQuotes](https://www.mql5.com/en/users/metaquotes)
- **Publié** : 2010-02-02T10:31Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/68
- **Fichiers** : `classchart.mqh`, `classcontrolbutton.mqh`, `classsymbolbutton.mqh`, `classtradepad.mqh`, `tradepad_sample.mq5`

> This is a simple example of user interface of information system with possibility to trade by pressing a button.

## Description

Here are some examples of objects implementation to build a table of trade symbols. By pressing the symbol on [graphic object](/en/docs/constants/objectconstants/enum_object) Chart (OBJ\_CHART) the price data of this symbol are loaded. Each symbol panel has color that shows the current trend of the timeframe specified. The colors are:

* Red color - downtrend (value of Stohastic > 80);
* Green color - uptrend (value of Stohastic < 20);
* Grey color - flat (the value of Stohastic between 20 and 80);
* Sand color - the price data on the symbol are absent.

The [trading functions](/en/docs/trading/ordersend) for the buttons Buy and Sell is not implemented, you can do it yourself as you need. The function for trend determination GetColorOfSymbol () also can be rewritten as you like. The code was written long ago, and quite possibly not optimized (especially for [access to the indicator and price data](/en/docs/series/timeseries_access)). All the [classes](/en/docs/basis/types/classes) used are [included](/en/docs/basis/preprosessor/include), put them in the same folder with TradePad\_Sample.mq5 expert.

![TradePad](https://c.mql5.com/18/188/Tradepad.png "TradePad")
