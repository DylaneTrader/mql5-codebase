# Equity and Balance as an indicator for MT5

- **Catégorie** : Indicators
- **Auteur** : ?
- **Publié** : 2023-04-29T06:15Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/44136
- **Fichiers** : `Equity_and_Balance.mq5`

> This is a very easy-to-use indicator that displays the changes in Equity and balance of the trading account as it dynamically moves. Particularly useful on the back tester and good for beginners to read this very easy MQL5 code.

## Description

This indicator reads balance and reads equity from the trading account and displays them on a separate chart window. Very simple, and really useful for backtesting.

Here is how it displays... the blue line represents Balance over time and the green line represents equity and it´s fluctuations over time.

[![](https://c.mql5.com/18/296/3427192095048__3.png)](https://c.mql5.com/18/296/3427192095048__2.png "https://c.mql5.com/18/146/3427192095048.png")

Known limitations:  
Because of the methods used to read balance and equity, AccountInfoDouble(), it is not able to go back in time to display data from before it was attached to the chart. It will only display dynamically the equity and balance from the time when it is attached to the chart. This means it is particularly more useful on backtests, and it is a tremendous tool to help analyze drawdown from very close, allowing the user to zoom in or zoom out, just as the user zooms in or out with the chart.  
  
Enjoy!
