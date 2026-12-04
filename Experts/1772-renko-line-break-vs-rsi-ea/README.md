# Renko Line Break vs RSI EA

- **Catégorie** : Experts
- **Auteur** : [Serhii Ivanenko](https://www.mql5.com/en/users/rone)
- **Publié** : 2013-08-05T22:16Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/1772
- **Fichiers** : `renkolinebreakvsrsi_ea.mq5`

> An Expert Advisor based on two indicators - Renko Line Break and RSI. It trades stop orders.

## Description

The idea is quite simple - Renko Line Break determines the direction of the trend, and then, on the rollback of the trend place a stop order based on the signal of RSI. Here is an example:

* Renko Line Break tells you that you are in an uptrend;
* if the RSI moves down into the oversold area, place a buy stop above the bar maximum. A stop loss a few pips below the lowest minimum of the last three bars, and a take profit in accordance with the parameter set by a trader;
* if the order does not trigger, and on the next bar RSI is still in oversold, delete the previous order and place a new order;
* if the the buy stop triggers, the position will be closed either by a stop loss, or on a trend reversal detected by Renko Line Break, or by a take profit, or if the RSI enters the overbought area;
* if the buy stop does not work and Renko Line Break changes the trend direction, then delete the order.

**Set up:**

* Download the [Renko Line Break](/en/code/1588) indicator into the folder MetaTrader 5\MQL5\Indicators;
* download the EA file to MetaTrader 5\MQL5\Experts.

**Parameters:**

* **Min Box Size** - the minimum size of the indicator box;
* **RSI Period** - the period of RSI;
* **RSI Vertical Shift** - a vertical shift of the overbought/oversold areas. Added/subtracted from 50. For example, if the parameter is 20, the overbought area is above 70 and the oversold area is below 30. If the parameter is 30, the overbought area is above 80 and the oversold area is below 20;
* **Take Profit** - the value of take profit;
* **Indent From High/Low** - Distance from the bar extremes for placing stop orders and stop losses;
* **Volume** - position volume in lots.

A test example on EURUSD H4 from January 2012 (in the attached file).

a) Example of trades:

![EURUSD H4 Renko Line Break vs RSI EA Trades Chart](https://c.mql5.com/18/260/RenkoLineBreakVsRSI_EA_Chart__1.png "EURUSD H4 Renko Line Break vs RSI EA Trades Chart")

b) Test chart:

![EURUSD H4 Renko Line Break vs RSI EA test chart](https://c.mql5.com/18/260/RenkoLineBreakVsRSI_EA_Balance__1.png "EURUSD H4 Renko Line Break vs RSI EA test chart")
