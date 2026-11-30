# Dynamic Trailing Stop Loss and Profit Target Management

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2023-04-27T18:03Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/44099
- **Fichiers** : `test.mq5`

> This code snippet implements a dynamic risk management strategy for existing trades. It focuses on closing trades based on profit or loss thresholds and employs a trailing stop loss to lock in profits as the trade moves favorably. The strategy helps manage risk and enhance profitability in a streamlined manner.

## Description

This code is a risk management strategy for an Expert Advisor in MetaTrader that manages existing trades based on the input parameters. It focuses on closing trades when a profit or loss threshold is reached and employs a trailing stop loss to lock in profits as the trade moves in the trader's favor.

![](https://c.mql5.com/18/296/Annotation_2023-05-19_085804__1.png)

Here is a brief explanation of the code:

1. Necessary header files are included for trade and symbol information classes.
2. Input parameters are defined for risk percentage, profit percentage, and trailing stop points.
3. Global variables are declared for trade and symbol information objects.
4. The OnInit function initializes the symbol information object and checks for errors.
5. The OnDeinit function does nothing in this case.
6. The OnTick function is called every time a new tick is received, and it calls the CheckTrades function.
7. The CheckTrades function iterates through all open positions and checks if the position belongs to the current symbol. If it does, it calculates the current profit and determines whether the profit or loss thresholds have been reached. If either threshold is reached, it closes the position.
8. If neither threshold is reached, the code checks if the position type is a buy or sell order and updates the stop loss level with a trailing stop loss. If the new stop loss level is more favorable than the current stop loss level, the position is modified with the new stop loss level.

This code provides a simple risk management strategy to manage existing trades by adjusting the stop loss level dynamically based on a trailing stop loss and closing trades when profit or loss thresholds are reached.
