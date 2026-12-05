# EzoO Session Boxes - Asian, London and New York high-low boxes with auto GMT offset

- **Catégorie** : Indicators
- **Auteur** : [Vinay Saini](https://www.mql5.com/en/users/ezoobots)
- **Publié** : 2026-11-23T17:17Z
- **Mis à jour** : 2026-11-24T08:04Z
- **Source** : https://www.mql5.com/en/code/79951
- **Fichiers** : `EzoO_Session_Boxes.mq5`

> Draws Asian, London and New York session boxes (high/low and range in points) for the last N days. Session hours are set in GMT; the broker's GMT offset is detected automatically.

## Description

![](https://c.mql5.com/18/562/session_boxes__1.png)

EzoO Session Boxes marks the three main trading sessions on the chart: Asian, London and New York. For every day it draws one box per session from the session start to its end, from the highest high to the lowest low inside the session, with a small label that shows the session name and its range in points. The current session box grows live until the session ends.

Session hours are entered in GMT, so you can use the same settings with any broker. On live charts the broker's GMT offset is calculated automatically (server time minus GMT, including summer time changes). In the Strategy Tester, or if you switch the auto mode off, the manual offset input is used.

Typical uses: Asian range breakouts, London session liquidity sweeps of the Asian high/low, New York reversals, and comparing session volatility day by day.

Inputs:

- Days to draw: how many past days get boxes.

- Detect broker GMT offset automatically / Broker GMT offset: offset handling.

- Fill the boxes, Show session name and range.

- For each session: show on/off, start hour and end hour (GMT), colour.

Use it on any timeframe below D1. The indicator only draws objects; it does not trade.
