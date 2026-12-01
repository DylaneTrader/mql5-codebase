# JS MA SAR Trades

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-10-25T15:44Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/22024
- **Fichiers** : `JS_MA_SAR_Trades.mq5`

> The Expert Advisor based on ZigZag.

## Description

**The author of the idea**: [JS\_Sergey](/en/users/js_sergey "JS_Sergey (JS_Sergey)")

**MQL5 code author**: [barabashkakvn](/en/users/barabashkakvn)

ZigZag, Parabolic Sar and two Moving Averages are applied.

**BUY open signal**

**Zigzag Low 0** bottom should be higher than **Zigzag Low 1** bottom, **Moving Average Fast** should be higher than **Moving Average Slow**, close price should exceed **Parabolic Sar** indicator:

![JS MA SAR Trades Open buy signal](https://c.mql5.com/18/287/JS_MA_SAR_Trades_Open_buy_signal__1.png "JS MA SAR Trades Open buy signal")

**BUY close signal**

Moving Averages are not used here. **Zigzag Low 0** bottom should be higher than **Zigzag Low 1** bottom, **while**close price should be below **Parabolic Sar** indicator:

![JS MA SAR Trades Close buy signal](https://c.mql5.com/18/287/JS_MA_SAR_Trades_Close_buy_signal__1.png "JS MA SAR Trades Close buy signal")

**SELL open signal**

**Zigzag High 0** top should be lower than **Zigzag High 1**, **Moving Average Fast** should be lower than **Moving Average Slow**, while close price should be below **Parabolic Sar** indicator.

**SELL close signal**

Moving Average are not used in a SELL close signal. **Zigzag High 0** top should be lower than **Zigzag High 1** top, while close price should be above **Parabolic Sar** indicator.

If we need to open and close positions by trading signals only within a certain working time interval, set the **Use start and end hours** flag to 'true', while use the **Start hour** and **End hour** parameters to set the working time interval.

EURUSD M15

![JS MA SAR Trades](https://c.mql5.com/18/287/JS_MA_SAR_Trades__1.png "JS MA SAR Trades")
