# Risk management and bot ict daily bias

- **Catégorie** : Experts
- **Auteur** : [Niquel Mendoza](https://www.mql5.com/en/users/nique_372)
- **Publié** : 2025-06-27T12:08Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/59714
- **Fichiers** : `Bias_Ea.mq5`

> The RiskManagement library in MQL5 provides efficient and dynamic risk management, optimised to minimise resources. It allows setting maximum profit and loss limits with customisable modifiers. It includes OCO order control and tools for candlestick management and price conversions.

## Description

The Bias Ea expert advisor integrates a class to implement dynamic risk management that allows you to set daily, weekly and monthly maximum profit and loss limits. These values can be dynamically adjusted according to the percentage change of the account balance, facilitating adaptive performance control.

The code includes the **COcoOrder** class, which facilitates the handling of OCO (One-Cancels-Other) orders, and a library called **Array Functions** with more than 50 functions for working with arrays, dates and simple mathematical operations.

In addition, it contains three additional classes that help to handle equipment suspension, convert pixels to prices and candlesticks, and calculate the ATR (Average True Range) more accurately.

The advisor uses the ICT Daily Bias method to define the direction of trades. Also included is the **"Base Strategies"** file, a base class for developing new trading strategies, and the **Bias** file, which allows the calculation of the current market's ict bias (bullish, bearish or revising) at different timeframes.

Overall, the code offers a modular structure that combines risk management, order handling and technical analysis to facilitate the development and execution of automated strategies.

* **Chart.**

[![chap1](https://c.mql5.com/18/163/cap1__1.png "chap1")](https://c.mql5.com/18/163/cap1.png "https://c.mql5.com/18/163/cap1.png")

  

* **Configurations**

[![ ch2](https://c.mql5.com/18/163/cap2__1.png " ch2")](https://c.mql5.com/18/163/cap2.png "https://c.mql5.com/18/163/cap2.png")

* Results

[![ cap3](https://c.mql5.com/18/163/cap3__1.png " cap3")](https://c.mql5.com/18/163/cap3.png "https://c.mql5.com/18/163/cap3.png")
