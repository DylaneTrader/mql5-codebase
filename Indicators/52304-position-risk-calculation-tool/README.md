# Position Risk Calculation Tool

- **Catégorie** : Indicators
- **Auteur** : [Conor Mcnamara](https://www.mql5.com/en/users/phade)
- **Publié** : 2024-09-22T16:59Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/52304
- **Fichiers** : `Risk_Calculation_Tool.mq5`

> An indicator that dynamically calculates risk (in percentages and money) based on the lot size and stop loss

## Description

This is a tool to calculate position risk from a lot size and stop loss level.

Click on the chart to set a virtual stop loss, and it will calculate the risk in percentage as well as the monetary risk figure for that stop loss, and the inputted lot size.

Choose either buy or sell in the input section whether or not you intend to calculate the risk from the ask (for buy positions) or from the bid (for sell positions).

Obviously - a long stop loss distance on higher timeframes will be more risk because the price is scaled by a larger number points on higher timeframes.

It should work on all types of securities.

[![](https://c.mql5.com/18/197/6476347297683__3.png)](https://c.mql5.com/18/197/6476347297683__2.png "https://c.mql5.com/18/156/6476347297683.png")
