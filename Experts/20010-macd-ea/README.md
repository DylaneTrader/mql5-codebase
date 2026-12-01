# MACD EA

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-04-18T16:17Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/20010
- **Fichiers** : `MACD_EA.mq5`

> The Expert Advisor uses three iMA (Moving Average, MA) indicators and one iMACD (Moving Average Convergence/Divergence, MACD)

## Description

**The author of the idea**: [Danil](/en/users/projectx1 "Danil (projectX1)"), **the mq5 code author**: [barabashkakvn](/en/users/barabashkakvn).

When a signal emerges, an opposite position is closed. The EA can also close half of the position (the **Profit for closing half of the position** parameter), as well as move a position to breakeven (the **Breakeven** parameter). The size of the position can be set manually (in the **Lots** parameter) or as a risk percent of free margin (parameter **Risk in percent for a deal from a free margin**). The second option only works if the **Money Management** flag is enabled.

**Stop Loss**, **Take Profit** and **Breakeven** can be disabled by setting their values to 0.

Opening positions:

![MACD EA Buy and Sell](https://c.mql5.com/18/283/MACD_EA_Buy_and_Sell__2.png "MACD EA Buy and Sell")

EURUSD,M30 с 2017.06.09 по 2018.02.10

![MACD EA](https://c.mql5.com/18/283/MACD_EA__1.png "MACD EA")
