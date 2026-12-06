# Info Panel – candle countdown, spread, ATR and daily range

- **Catégorie** : Indicators
- **Auteur** : [Valerio Sgro'](https://www.mql5.com/en/users/fratomo69)
- **Publié** : 2026-11-13T10:21Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/78379
- **Fichiers** : `InfoPanel.mq5`

> Panel showing a candle countdown, spread, daily ATR and the proportion of the daily range already used.

## Description

InfoPanel is a compact panel displayed on the chart that shows the information you check regularly: the time remaining until the current candle closes, the current spread, the daily ATR and what proportion of the average daily range has already been used today.

![EURUSD M30 Info Panel](https://c.mql5.com/18/559/screenshot_750x500__5.png)

What it shows:

- Symbol and countdown to the close of the current candle

- Spread in points (turns red when it is wide)

- ATR for the daily timeframe, in points

- Today’s range as a percentage of the daily ATR (turns gold above 100 per cent)

Inputs:

- ATR period

- Corner of the chart, X and Y offsets, font size and text colour

Notes:

- Works on any symbol and any timeframe

- Light on resources: one timer per second and four text labels

- No signals: purely for information purposes

How to use:

1. Copy InfoPanel.mq5 into the MQL5\Indicators folder of your terminal (File – Open Data Folder) and compile it in MetaEditor.

2. Drag InfoPanel from the Navigator window onto any chart.

3. Adjust the corner, offsets and colour in the ‘Inputs’ tab if you wish to reposition the panel.

Tips:

- When the range used is already above 100 per cent, the day’s price movement has been greater than usual: exercise caution with new entries.

- A wide spread (red) is a good time to avoid market orders.
