# VR Breakdown level - Trading strategy based on a breakout of the previous High or Low

- **Catégorie** : Experts
- **Auteur** : [Vladimir Pastushak](https://www.mql5.com/en/users/voldemar)
- **Publié** : 2026-02-23T11:37Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/69545
- **Fichiers** : `VR_Breakdown_level.mq5`

> A simple trading strategy based on breakouts of prior Highs and Lows.

## Description

**VR Breakdown Level** - A simple trading strategy based on breaking previous High or Low levels. The period for calculating the levels is selected by the user in the trading robot's settings.

Strategy Logic:

At the start of a new trading period (selected by the user in the settings), the trading robot records the High and Low prices of the previous period. Then, if the price reaches one of these levels, a position is opened in the direction of that level. In other words, if the price rises and exceeds the previous High, the trading robot buys the financial instrument with a volume specified by the user in the settings. A Stop Loss and Take Profit are set for all open positions (as defined by the user in the settings). Positions are closed only by Stop Loss or Take Profit.

A similar strategy can be implemented using pending orders such as BUY STOP and SELL STOP. The difference is that with pending orders, we need to delete the opposite pending order in a timely manner. Placing pending orders signals to the broker at which price levels we intend to enter the market. Using "internal" levels hides this information from the broker.

[![](https://c.mql5.com/18/177/metatester64_7ZwPlDxBOk__1.png)](https://c.mql5.com/18/177/metatester64_7ZwPlDxBOk__1.gif "https://c.mql5.com/18/176/metatester64_7ZwPlDxBOk.gif")
