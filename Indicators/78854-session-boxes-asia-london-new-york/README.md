# Session Boxes Asia London New York

- **Catégorie** : Indicators
- **Auteur** : [Jani Licenji](https://www.mql5.com/en/users/stille100)
- **Publié** : 2026-10-27T08:31Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/78854
- **Fichiers** : `SessionBoxes.mq5`

> Draws Asia, London and New York session boxes on the chart with each session's high and low.

## Description

This indicator draws boxes for the three main trading sessions: Asia, London and New York. Each box shows the session's high and low, which makes it easy to see ranges, breakouts and liquidity levels.

Input parameters:

- InpDays: number of days to draw

- InpAsiaStart / InpAsiaEnd: Asia session hours (broker server time)

- InpLondonStart / InpLondonEnd: London session hours

- InpNYStart / InpNYEnd: New York session hours

- InpAsiaColor / InpLondonColor / InpNYColor: box colors

- InpFill: fill the boxes

- InpShowLabels: show session names

Session hours use your broker's server time, so adjust them if your broker uses a different time zone. Works on M1 to H1 charts.

![](https://c.mql5.com/18/560/SessionBoxes__1.png)
