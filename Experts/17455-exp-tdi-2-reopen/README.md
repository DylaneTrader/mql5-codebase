# Exp_TDI-2_ReOpen

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2017-03-02T12:02Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/17455
- **Fichiers** : `Exp_TDI-2_ReOpen.mq5`, `SmoothAlgorithms.mqh`, `TradeAlgorithms.mqh`, `TDI-2.mq5`

> The Exp_TDI-2_ReOpen trading system based on the intersection of TDI-2 indicator lines, with adding to trend-following positions.

## Description

The Exp\_TDI-2\_ReOpen trading system based on the intersection of [TDI-2](/en/code/1440 "TDI-2") indicator lines, with adding to trend-following positions. The signal is formed when a bar is closing if the indicator lines were crossed. When there is an open position, the trading system increases the volume of the open position if profit in points from the last trade increases a threshold fixed in the EA inputs.

Information on position scaling is stored in string comment to the trade in the format of: *number of scales / price of last deal / volume of last deal*.

This Expert Advisor requires the compiled indicator file TDI-2.ex5 in order to run. Place it to <terminal\_data\_folder>\MQL5\Indicators.

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig1. Examples of deals on the chart](https://c.mql5.com/18/193/yTesterGraph__1.png "Fig1. Examples of deals on the chart")

Fig1. Examples of deals on the chart

Testing results for 2015 on USDCHF H4:

![Fig.2. Chart of testing results](https://c.mql5.com/18/193/xTesterGraphReport__1.png "Fig.2. Chart of testing results")

Fig.2. Chart of testing results
