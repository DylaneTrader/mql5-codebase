# Session Range Boxes with Asia Breakout Alert

- **Catégorie** : Indicators
- **Auteur** : [Maximilian Lukas Limbrunner](https://www.mql5.com/en/users/gamer1603)
- **Publié** : 2026-11-17T06:53Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/79675
- **Fichiers** : `SessionRange.mq5`

> Draws Asia, London and New York session boxes with high/low range and an optional Asia breakout alert.

## Description

Session Range marks the high and low of the three main trading sessions (Asia, London and New York) directly on the chart. The boxes show at a glance where each session traded, how wide its range was and where the sessions overlap. Many intraday traders use the Asia range as a reference for breakouts during the London and New York sessions.

![](https://c.mql5.com/18/561/785423937682.png)

**Features**

* Boxes for Asia, London and New York, each with its own color
* Session hours are inputs in broker server time, so the indicator works with any broker
* Sessions that cross midnight are supported
* Tooltip with session high, low and range in points
* Optional alert and push notification when price breaks the Asia high or low (once per side and day)
* Draws the last 1 to 100 days; all objects are removed when the indicator is deleted

**Input parameters**

* **Asia / London / New York start and end hour** - session hours (0-24) in broker server time. Defaults: Asia 0-8, London 8-16, New York 13-21.
* **Number of days to draw** - how many days are shown (1-100, default 5).
* **Show Asia / London / New York** - turn each session on or off.
* **Box colors** and **Fill boxes** - appearance of the boxes.
* **Alert when price breaks the Asia range** - pop-up alert after the Asia session has closed.
* **Also send push notification** - sends the same alert to the MetaTrader mobile app.

Use the indicator on H1 or lower timeframes. On higher timeframes it shows a short note instead of boxes. Check your broker's server time zone and adjust the session hours if needed.

This is a free tool for chart analysis. It does not give trading signals or financial advice.
