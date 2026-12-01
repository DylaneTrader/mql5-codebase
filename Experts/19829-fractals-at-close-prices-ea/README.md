# Fractals at Close prices EA

- **Catégorie** : Experts
- **Auteur** : [Vladimir Karputov](https://www.mql5.com/en/users/barabashkakvn)
- **Publié** : 2018-03-01T11:32Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/19829
- **Fichiers** : `Fractals_at_Close_prices_EA.mq5`, `Fractals_at_Close_prices.mq5`

> An Expert Advisor based on the "Fractals at Close prices" indicator.

## Description

The Expert Advisor trades based on the indicator [Fractals at Close prices](/en/code/19820 "Fractals at Close prices - indicator for MetaTrader 5"). Compile the indicator and add it to [data folder]\MQL5\Indicators\.

Configuring time interval for trading:

* Intraday trading (**Start trade hour** is less than **End trade hour**)
* Trading with continuation the next day (**Start trade hour** is greater than **End trade hour**)
* Round-the-clock trading (**Start trade hour** is equal to **End trade hour**)

When a position is opened, preset stop loss and take profit levels are set. Also, the EA has the trailing stop function.

### Input Parameters

* **Start trade hour** - trading start time (hours);
* **End trade hour** - trading end time (hours);
* **Lots** - the volume of position to open;
* **Stop Loss (in pips)** - Stop Loss value;
* **Take Profit (in pips)** - Take Profit value;
* **Trailing Stop (in pips)** - trailing value;
* **Trailing Step (in pips)** - trailing step value;
* **magic number** - Expert Advisor identifier.

Example of opening a Sell position:

![Fractals at Close prices - open sell position](https://c.mql5.com/18/282/Fractals_at_prices_Close_Open_Sell__1.png "Fractals at Close prices - open sell position")
