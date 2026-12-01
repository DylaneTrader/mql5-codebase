# Forex Fraus M1

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-09-27T15:16Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/21679
- **Fichiers** : `Forex_Fraus_M1.mq5`

> An Expert Advisor based on the iWPR (Williams' Percent Range, %R) indicator with the operation time control.

## Description

**Idea by**: [Dmitriy Zaytsev](/en/users/dima-z "Dmitriy Zaytsev (Dima-Z)")

**MQL5 code author**: [barabashkakvn](/en/users/barabashkakvn)

### How it works

The EA only operates (opens new positions) when a new bar emerges.

The volume of the opened position is equal to **Lots**. **Stop Loss**, **Take Profit** and **Trailing Stop** can be disabled by setting the appropriate parameter to "0.0".

The EA checks the value of [iWPR](/en/docs/indicators/iwpr "MQL5 Reference → Technical Indicators → iWPR") (Williams' Percent Range, %R) at the #0 bar. The EA sells in the overbought zone and buys in the oversold zone. If the time period control is enabled (**Use Timecontrol** == true), the time interval is configured from **Start hour** to **End hour.**

When a signal emerges, opposite positions can be closed: this can be done by setting **Use close opposite positions** = true.

EURUSD, M1, "Every tick based on real ticks"

![Forex Fraus M1](https://c.mql5.com/18/286/Forex_Fraus_M1__1.png "Forex Fraus M1")
