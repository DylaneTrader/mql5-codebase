# Round Number Levels

- **Catégorie** : Indicators
- **Auteur** : [Winston Teddy Meyn](https://www.mql5.com/en/users/teddymeyn)
- **Publié** : 2026-12-03T05:11Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/80425
- **Fichiers** : `Round_Number_Levels.mq5`

> Auto-scaled round-number (psychological) levels with major, half and quarter lines, plus a panel showing the nearest levels and their distance in price, points and % of daily ATR.

## Description

![](https://c.mql5.com/18/563/RNL_XAUUSD_H1__1.png)Round Number Levels draws the psychological price levels that many traders watch, such as 3600.00 and 3650.00 on gold, or 1.08500 and 1.08250 on EURUSD. It chooses a sensible spacing for each symbol on its own.

### How the step is chosen

In Auto mode, the major step is the smallest "round" value (1, 2.5 or 5 x 10^n) that is at least the daily ATR x a multiplier (0.75 by default). Gold ends up on 100-dollar majors with 50-dollar halves, and most forex pairs on 50- or 100-pip majors. When volatility changes enough, the step moves to the next round value. You can also enter any fixed step in Manual mode.

### Features

* Major levels (solid), half levels (dashed) and optional quarter levels (dotted), each with its own colour.
* Price labels just to the right of the newest bar.
* Info panel: major step and the daily ATR used to pick it; the nearest major level above and below price with the distance in price, in points and as a % of daily ATR; the next minor level above and below; how many major levels lie inside today's range.
* Optional alerts (popup and/or push) when price crosses a major, half or any drawn level.
* Light on CPU: lines are rebuilt only when the step changes or price nears the edge of the drawn band. On other ticks only the labels and panel update.
* Works on any symbol and timeframe: forex, XAUUSD, oil, indices.
* All objects use the prefix RNL\_, can't be selected by accident, and are removed when the indicator is taken off.

The indicator only draws information. It does not open or manage trades.

### Inputs

|  |  |  |  |
| --- | --- | --- | --- |
| **Group** | **Input** | **Default** | **Meaning** |
| Step | Step mode | Auto (from daily ATR) | Auto or Manual |
|  | Manual major step | 0 | Price step in Manual mode, e.g. 100 for gold or 0.01 for EURUSD |
|  | Daily ATR period | 14 | ATR used in Auto mode |
|  | ATR multiple | 0.75 | The major step is at least ATR x this value |
| Levels | Major levels each side | 4 | Number of major levels drawn above and below price |
|  | Show half / quarter levels | true / false |  |
|  | Colours, major line width | gold / grey |  |
|  | Show price labels | true |  |
|  | Draw lines behind candles | true |  |
| Panel | Show panel, corner, X/Y offset, font size, colours | top-left, dark theme |  |
| Alerts | Alert when price crosses | Off | Off, Major only, Major + half, or All drawn levels |
|  | Popup / Push | true / false |  |
