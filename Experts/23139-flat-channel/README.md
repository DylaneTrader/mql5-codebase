# Flat Channel

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2019-01-02T14:30Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23139
- **Fichiers** : `Flat_Channel.mq5`, `Standard_Deviation_smoothing.mq5`

> Brief Description

## Description

**Idea** by [JS\_Sergey](/en/users/js_sergey "JS_Sergey (JS_Sergey)")

**mq5 code author** - [barabashkakvn](/en/users/barabashkakvn)

The Expert Advisor uses the  [Standard Deviation smoothing](/en/code/23119 "Standard Deviation smoothing") custom indicator, which is a smoothed [Standard Deviation](https://www.metatrader5.com/en/terminal/help/indicators/trend_indicators/sd "https://www.metatrader5.com/en/terminal/help/indicators/trend_indicators/sd"). Determine trend existence based on the indicator values on bars #0, #1, #2, #3 and #4:

(StdDev #0 > StdDev #1)  && (StdDev #1 > StdDev #2)  && (StdDev #2 > StdDev #3)  && (StdDev #3 > StdDev #4) -> there is a trend

It also determines flat within the "Minimum number of bars" bars. A flat zone is indicated by two lines:

![Flat Channel](https://c.mql5.com/18/290/2018-11-08_10h44_38__1.png "Flat Channel")

If there is no flat zone currently in the market, the EA does not place pending orders. Also, if there is no flat, appropriate lines are deleted from the chart. When any of the pending orders triggers, other pending orders are deleted, and trailing stop is further applied to positions.

Stop Loss and Take Profit can be set both as constant or dynamic values. This depends on the **Stop loss** and**Take Profit** parameters. The lot value can also be either constant ("Enable the money management function" is set to "false") or dynamic. This depends on the number of trades closed by Stop Loss and Take Profit.

EURUSD,M30:

![Flat Channel](https://c.mql5.com/18/290/2018-11-08_13h27_10__1.png "Flat Channel")
