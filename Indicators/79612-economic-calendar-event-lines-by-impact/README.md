# Economic Calendar Event Lines by Impact

- **Catégorie** : Indicators
- **Auteur** : [Kenichiro Sakamoto](https://www.mql5.com/en/users/app.develop.sk)
- **Publié** : 2026-11-16T08:15Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/79612
- **Fichiers** : `FXEA_News_Marker.mq5`

> Draws a dotted vertical line at the release time of each economic calendar event of the selected currencies, coloured by impact, from the built-in MetaTrader 5 calendar.

## Description

The indicator marks economic releases on the chart. It reads the built-in MetaTrader 5 economic calendar and draws a dotted vertical line at the time of every event of the selected currencies, from InpDaysBack days before the current server time to InpDaysForward days after it. Each line has a tooltip with the currency and the name of the event.

Only events whose impact is at least InpImportance are drawn. High-impact events use the high-impact colour, medium-impact events the medium colour and low-impact events the low colour. InpCurrencies is a comma-separated list of currency codes such as USD,EUR,JPY. When it is empty, the events of all currencies are shown.

The lines are rebuilt on every new bar and every five minutes by a timer, so newly scheduled events appear without reloading the indicator. The lines are drawn in the background and cannot be selected, so they do not get in the way of other objects. All lines are removed when the indicator is deleted from the chart.

The calendar is provided by the terminal and needs a connection to the trade server. It is not available in the strategy tester, so in the tester the indicator loads without drawing anything.

**Input parameters**

* **InpDaysBack** - number of past days to show (default 2).
* **InpDaysForward** - number of days ahead to show (default 3).
* **InpImportance** - minimum impact to show: 1 low, 2 medium, 3 high (default 2).
* **InpCurrencies** - comma-separated currency codes to include; empty shows all currencies (default USD,EUR,JPY).
* **InpHighColor** - colour of high-impact events (default Tomato).
* **InpMidColor** - colour of medium-impact events (default Goldenrod).
* **InpLowColor** - colour of low-impact events (default Gray).

The indicator only draws objects and has no buffers. It does not place or manage trades.

![](https://c.mql5.com/18/561/news_marker.png)

Economic calendar event lines on EURUSD H1 (InpDaysBack = 7)
