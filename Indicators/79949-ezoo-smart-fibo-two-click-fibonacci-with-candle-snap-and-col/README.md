# EzoO Smart Fibo - two-click Fibonacci with candle snap and coloured levels

- **Catégorie** : Indicators
- **Auteur** : [Vinay Saini](https://www.mql5.com/en/users/ezoobots)
- **Publié** : 2026-11-23T17:16Z
- **Mis à jour** : 2026-11-24T08:04Z
- **Source** : https://www.mql5.com/en/code/79949
- **Fichiers** : `EzoO_Smart_Fibo.mq5`

> Two-click Fibonacci tool: press F or the FIBO button, click the swing start and end. Points snap to the candle high/low, every level has its own colour and price label.

## Description

![](https://c.mql5.com/18/562/smart_fibo__1.png)

EzoO Smart Fibo draws a Fibonacci retracement/extension in two clicks. Press F on the keyboard (or the FIBO button in the top-right corner), click the swing start (100%) and then the swing end (0%). With snapping on, each click is moved to the high or the low of the candle you clicked, whichever is closer, so the levels start exactly at the swing extreme.

Every level has its own colour and its own label with the percentage and the exact price, so you can read the levels without opening the object properties. You can draw as many Fibonacci objects as you like; they stay editable like normal MetaTrader objects.

Keys: F = start drawing, D = delete all Smart Fibo drawings, Esc = cancel.

Inputs:

- Level 1-9 (%) and colour: the nine levels and their colours (default 0, 23.6, 38.2, 50, 61.8, 78.6, 100, 127.2, 161.8).

- Snap clicks to the candle high / low: on by default.

- Extend levels to the right: on by default.

- Level line style and width.

- Show price in the level labels.

The indicator does not use buffers and does not trade. It works on any symbol and any timeframe.
