# Support and Resistance Channels Ranked by Strength

- **Catégorie** : Indicators
- **Auteur** : [Bruno Nunes Myrrha Ribeiro](https://www.mql5.com/en/users/bruno_myrrha)
- **Publié** : 2026-10-10T11:09Z
- **Mis à jour** : 2026-10-10T11:15Z
- **Source** : https://www.mql5.com/en/code/78233
- **Fichiers** : `SRChannelZones.mq5`

> Support and resistance channels built from price pivots and ranked by strength: each pivot inside a channel and each bar that touched it adds to its score. The strongest channels run across the whole chart, colored by where price is, with break arrows, pivot marks, two averages and alerts.

## Description

A line drawn at an old high is a guess. A price band where several tops and bottoms cluster, and where price kept coming back bar after bar, carries real weight, and this indicator measures that weight. It collects the latest pivots, groups the ones that sit close together into channels, gives each channel a score and draws the strongest ones as shaded bands across the whole chart.

The bands are colored by where price is right now. A channel entirely above the current price is resistance and turns vermilion; a channel entirely below it is support and turns teal; the channel price is trading inside turns violet gray. The color follows the live price, so a band changes role on the chart the moment price crosses it.

![The default six channels on XAUUSD H1: resistance above, support below, price inside the violet band](https://c.mql5.com/18/559/srchannels_xauusd_h1.png "The default six channels on XAUUSD H1: resistance above, support below, price inside the violet band")

### How a channel earns its score

With the default settings, pivots are tops and bottoms with ten bars on each side, taken on the wicks or on the candle body. A pivot stays in use for 290 bars after it is confirmed. Each one is the seed of a candidate channel, which then takes in, from the newest pivot to the oldest, every other pivot that keeps it within the width limit.

That limit is 5% of the high-low range of the last 300 bars, so the width adapts on its own: narrow on a quiet M15 chart, wider on a volatile H4. A channel scores 20 points for each pivot inside it and one more point for every bar across the lookback whose high or low landed inside it. Both kinds of evidence count: the turns that built the level and the bars that tested it.

The selection is greedy. The best score wins a place, every other candidate with an edge inside the winner is discarded, and the process repeats until up to ten channels are kept. The six strongest are drawn by default.

### Levels that hold still

Channels are rebuilt only when a new pivot is confirmed. Between pivots they stay exactly where they are, so the bands do not shift with every tick. Closed bars feed a confirmed state, and the bar in progress is applied to a copy of it, so a tick on the open bar never rewrites the confirmed history. On load the indicator works through the last 5,000 closed bars, and the bands are drawn on the background, behind the candles, at a quarter of their color's strength over the chart background, which keeps them readable on light and dark themes alike. A channel built from a single pivot has no height and shows as a thin outline.

### Breaks, pivot marks and averages

* **Break arrows:** an up arrow under the bar when the close moves above the top of a channel on the chart, and a down arrow over the bar when it drops below the bottom. A close that lands inside another channel shown is not a break, so price moving from one band straight into the next is left unmarked.
* **Pivot marks:** H above every top and L below every bottom, in the resistance and support colors. They show which turns are feeding each channel.
* **Two moving averages** of the close, each one off, simple or exponential, with its own period. Their colors are set in the Colors tab.

![Marks and averages on: H and L pivot marks, break arrows, SMA 50 in blue and EMA 200 in orange](https://c.mql5.com/18/559/srchannels_marks_averages.png "Marks and averages on: H and L pivot marks, break arrows, SMA 50 in blue and EMA 200 in orange")

### Alerts

A channel break can raise a pop-up alert, or a pop-up plus a push notification to the MetaTrader mobile app. The alert fires once per bar, when the bar closes, with the symbol, the timeframe and whether resistance or support was broken. It works whether the break arrows are on the chart or not.

### Inputs

* **Pivots:** pivot period, the bars on each side of a top or bottom (10, from 4 to 30), and the pivot price, high and low or candle body.
* **Channels:** widest channel as a percentage of the 300-bar range (5, from 1 to 8), pivots a channel needs (1), channels shown (6, up to 10) and bars a pivot stays in use (290, from 100 to 400). The pivots setting is a strength floor of 20 points per pivot: at 2, only channels scoring 40 or more are drawn.
* **Colors:** resistance, support and price inside the channel. The arrows and pivot marks use the same colors.
* **Marks:** pivot marks and break arrows, both off by default.
* **Averages:** average 1 with its period (50) and average 2 with its period (200), each off by default, simple or exponential.
* **Alerts:** channel break alert, off, pop-up, or pop-up and push.

![Inputs window: sixteen settings in six groups](https://c.mql5.com/18/559/srchannels_inputs.png "Inputs window: sixteen settings in six groups")

Works on any symbol and timeframe, draws with chart objects and indicator buffers only, and removing it clears everything it drew.

Educational content, not financial advice. Trading involves risk of loss.
