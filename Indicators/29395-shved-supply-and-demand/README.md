# Shved Supply and Demand

- **Catégorie** : Indicators
- **Auteur** : [Behzad Movaghar](https://www.mql5.com/en/users/behzad.mvr)
- **Publié** : 2020-05-26T10:43Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/29395
- **Fichiers** : `shved_supply_and_demand_v1_6.mq5`, `shved_supply_and_demand_v1_7.mq5`

> This is MQL5 version of Shved Supply and Demand written by Shved and upgraded by eevviill7 with history mode.

## Description

This is MQL5 version of Shved Supply and Demand indicator written by Shved and upgraded by eevviill7 from [this link](/en/code/14545).

I also added history mode to indicator. Set "historyMode" parameter to true then "double click" on any point in price chart to see Support and Resistance zones in that point.

Indicator uses fractals and ATR indicator to find and draw support resistance zones on price chart. Types of zones are:

* weak: important high and low points in trend
* untested: major turning points in price chart that price still didn't touch the again
* verified: strong zones, price touched them before but couldn't break them
* proven: verified zone that at least four time price couldn't break it
* broken: zones that price breaks them (not applied for weak zones)

v1.1:

* Fixed warnings when compiling the code and error when there was low number of bars in the chart.
* Checked zones with MT4 version and now they are exactly the same.

v1.2:

* History mode added

v1.3:

* Added parameter for sending notification to mobile phone when price entering S/R zones.

v1.4:

* Fixed Sup. & Res. labels in history mode.

v1.5:

* Added Timeframe option to show S/R zones from a timeframe on other timeframes. For example you can show H4 zones on D1 and H1 and other timeframes.
* Optimizing the alert function to not receive alerts when you set the weaker zones to not show on the chart.

v1.6:

* Optimization in finding the broken zones.
* Reorganizing input parameters and deleting the unused codes.
* Added prefix parameter, now you can add multiple instances of the indicator to the chart by changing the prefix.
* Fixed array out of range error when showing zones of a timeframe on other timeframes.

v1.7:

* Buffers added for data window to show the strength of support and resistance zones and the type of zone if price is inside a zone.

Please check out [my profile](/en/users/behzad.mvr/) if you want to buy multi-timeframe dashboard of this indicator.

  

[![shved_supply_and_demand](https://c.mql5.com/18/293/shved_supply_and_demand__3.png "shved_supply_and_demand")](https://c.mql5.com/18/293/shved_supply_and_demand__2.png "https://c.mql5.com/18/91/shved_supply_and_demand.png")
