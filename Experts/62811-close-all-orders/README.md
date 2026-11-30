# Close All Orders

- **Catégorie** : Experts
- **Auteur** : [Duy Van Nguy](https://www.mql5.com/en/users/wazatrader)
- **Publié** : 2025-08-19T11:58Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/62811
- **Fichiers** : `Close_all_orders.mq5`

> CloseAllOrders is a powerful and user-friendly Expert Advisor designed to simplify trade management in MetaTrader 5. With an intuitive button interface directly on your chart, you can close all market positions and pending orders instantly with just one click.

## Description

## 

### Key Features:

* Visual Button Interface - Easy-to-use buttons displayed directly on the chart
* Close Market Orders - Instantly close all open positions with one click
* Delete Pending Orders - Remove all pending orders (Buy/Sell Limit/Stop) at once
* Flexible Options - Choose to close market orders, pending orders, or both
* Real-Time Display - Live counter showing the number of market and pending orders
* Confirmation Dialog - Optional safety confirmation before closing orders to prevent accidental actions
* Customizable UI - Adjust button position, size, and colors to match your preferences
* Detailed Reports - Get instant feedback on successfully closed and failed orders
* Error Handling - Robust error management with detailed logging  
    
   [![](https://c.mql5.com/18/170/1510599445698__1.png)](https://c.mql5.com/18/170/1510599445698.png "https://c.mql5.com/18/170/1510599445698.png")

### Input Parameters:

Button Settings:

* Button position (X, Y coordinates)
* Button dimensions (Width, Height)
* Custom colors for button and text

Close Settings:

* Enable/disable market order closing
* Enable/disable pending order deletion
* Slippage tolerance
* Confirmation dialog toggle

### How to Use:

1. Attach the EA to any chart
2. Enable AutoTrading (Ctrl+E)
3. Click the red "CLOSE ALL ORDERS" button to close all orders
4. Click the blue "INFO" button to view current settings and order counts

### Perfect For:

* Emergency exit situations
* End of trading session cleanup
* Quick portfolio management
* Risk management during high volatility
* Traders managing multiple positions simultaneously

### Note:

This EA requires AutoTrading to be enabled. The button interface provides a safe and efficient way to manage your orders without navigating through multiple menus.
