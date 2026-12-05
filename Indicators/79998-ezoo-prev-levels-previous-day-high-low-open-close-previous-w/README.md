# EzoO Prev Levels - previous day high/low/open/close, previous week high/low and today's open

- **Catégorie** : Indicators
- **Auteur** : [Vinay Saini](https://www.mql5.com/en/users/ezoobots)
- **Publié** : 2026-11-24T12:39Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/79998
- **Fichiers** : `EzoO_Prev_Levels.mq5`

> Previous day high/low/open/close, previous week high/low and today's open, drawn as a segment for each of the last N days with price labels.

## Description

![](https://c.mql5.com/18/562/prev_levels_timer__1.png)EzoO Prev Levels draws the key reference levels that many intraday traders watch: the previous day's high, low, open and close, the previous week's high and low, and today's open.

Each day gets its own segment from that day's open to its close, so you can see how price reacted to the previous day's levels on earlier days too. The current day's lines are extended to the right. Every line has a small label with its name and exact price (PDH, PDL, PDO, PDC, PWH, PWL, Open).

Colours are chosen automatically for light or dark chart backgrounds (or you can set your own).

Inputs:

- Days to draw, show labels, line style and width.

- Previous day high / low / open / close on or off, with colours.

- Previous week high / low on or off, today's open on or off, with colours.

Use it on any timeframe below D1. The indicator only draws objects; it does not trade.
