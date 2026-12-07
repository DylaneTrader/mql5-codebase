# Real-Time Spread Monitor with Session Statistics

- **Catégorie** : Indicators
- **Auteur** : [Lorenzo Caputo](https://www.mql5.com/en/users/monkee1202)
- **Publié** : 2026-05-25T18:34Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/73289
- **Fichiers** : `SpreadMonitorLive.mq5`

> Displays the current bid-ask spread in points and pips directly on the chart, with live tracking of session minimum, maximum and average spread since the indicator was attached. Color changes to alert when spread exceeds a user-defined threshold.

## Description

This indicator places a compact information panel in the top-left corner of the

chart (position is configurable) showing four key spread metrics updated on every

tick:

- Current spread in points and in pips

- Session minimum spread (lowest recorded since attach)

- Session maximum spread (highest recorded since attach)

- Session average spread (running arithmetic mean)

The current spread value changes color when it crosses a user-defined "wide spread"

threshold. This is useful for identifying moments when execution costs are elevated

- for example during news events, session opens, or low-liquidity periods.

All statistics reset when the indicator is reattached or MetaTrader is restarted.

Input Parameters:

- Color Normal Spread: color displayed when spread is below the threshold (default: DodgerBlue)

- Color Wide Spread: color displayed when spread meets or exceeds the threshold (default: OrangeRed)

- Wide Spread Threshold (points): the point value above which the wide-spread color activates (default: 20)

- Font Size: size of the display text (default: 10)

- X Position: horizontal offset of the panel from the corner (default: 15)

- Y Position: vertical offset of the panel from the corner (default: 20)

The indicator uses OBJ\_LABEL objects and does not paint any buffers on the price

chart. It is compatible with all symbols and all timeframes.

![Spread Monitor Live Screenshot EUR/USD M1](https://c.mql5.com/18/180/SpreadMonitorLive_screenshot__2.png "Spread Monitor Live Screenshot EUR/USD M1")
