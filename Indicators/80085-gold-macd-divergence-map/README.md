# Gold MACD Divergence Map

- **Catégorie** : Indicators
- **Auteur** : [Pavel Polikarpov](https://www.mql5.com/en/users/krechet233)
- **Publié** : 2026-11-26T14:35Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/80085
- **Fichiers** : `GoldMACDDivergenceMap.mq5`

> MACD regular and hidden divergences on closed bars with an honest first-touch statistics panel. Not a trading signal.

## Description

Gold MACD Divergence Map marks regular and hidden MACD divergences on closed bars and shows an honest first-touch table on the chart.

It does not trade, it does not give entries, and it does not place orders. The forming bar is not used. A swing is confirmed only after a set number of bars (5 by default) and is never moved afterwards. Divergences are scored on the MACD line (12, 26, 9 by default), not on the histogram.

The corner panel reports how many already-completed events can be scored, how often price reached 1×ATR in the reversal direction, and how often the reversal arrived first. An event is scored only after its full forward window has closed. The default window is 24 bars on H1 and is configurable.

The default palette is light: background #EEF2FA, accent #183AC7. Language of the panel can be switched between English and Russian.

This is a study tool, not a signal. On a 2020–2026 XAUUSD sample the first-touch rate at 1×ATR was close to a coin toss; the raw “hit-rate” looks higher because gold often travels 1×ATR both ways inside a day. Check the numbers on your own broker’s history.

Other free tools by the same author: https://www.mql5.com/en/users/krechet233

![](https://c.mql5.com/18/562/screenshot_750x500.png)
