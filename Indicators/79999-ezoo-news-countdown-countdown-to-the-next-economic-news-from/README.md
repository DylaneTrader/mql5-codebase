# EzoO News Countdown - countdown to the next economic news from the built-in MT5 calendar

- **Catégorie** : Indicators
- **Auteur** : [Vinay Saini](https://www.mql5.com/en/users/ezoobots)
- **Publié** : 2026-11-24T12:39Z
- **Mis à jour** : 2026-11-24T14:32Z
- **Source** : https://www.mql5.com/en/code/79999
- **Fichiers** : `EzoO_News_Countdown.mq5`

> Countdown to the next important economic news from the built-in MetaTrader 5 calendar, with a vertical line and a before/after zone for every event.

## Description

![](https://c.mql5.com/18/562/news_countdown.png)

EzoO News Countdown reads the economic calendar that is built into MetaTrader 5 and shows the next important events for the currencies of your chart, with a live countdown. No web requests, no DLLs and no extra settings in the terminal are needed.

The panel lists the next events (currency, event name and time left). Each event is also marked on the chart with a solid vertical line, and two dotted lines show a zone before and after the release (for example 15 minutes), so you can see at a glance when not to open new trades. Hover over a line to see the event name and time.

Currencies are taken from the symbol automatically (for XAUUSD this is USD; for EURUSD it is EUR and USD), or you can enter your own list such as USD,EUR,GBP.

Inputs:

- Minimum importance: high only, medium and above, or all.

- Currencies (empty = symbol currencies), look ahead hours, hours of past events kept on the chart.

- Zone before / after the news in minutes, number of upcoming events in the panel, panel corner, colours.

The calendar is not available in the Strategy Tester, so use the indicator on a live or demo chart. It only draws objects and does not trade.
