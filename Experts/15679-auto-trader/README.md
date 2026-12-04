# Auto Trader

- **Catégorie** : Experts
- **Auteur** : [Andrey Kornishkin](https://www.mql5.com/en/users/am2)
- **Publié** : 2016-07-20T14:27Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/15679
- **Fichiers** : `AutoTraderRus.mq5`

> The Expert Advisor enables and disables the "AutoTrading" button at a certain time and closes all opened positions on the account once the specified period of time expires.

## Description

The **Auto Trader** Expert Advisor is designed for enabling/disabling the **AutoTrading** button of the MetaTrader 5 terminal. At the time specified in **StartHour** and **StartMinute** the EA enables the **AutoTrading** button, if it is released, and disables itif the time is greater than **StopHour** and **StopMinute**, as well as close all currently opened positions on the terminal.

**Parameters:**

```
input int StartHour   = 9;   // Trading start hour
input int StartMinute = 30;  // Trading start minute
input int StopHour    = 23;  // Trading end hour
input int StopMinute  = 30;  // Trading end minute
```

![](https://c.mql5.com/18/277/1__2.png)

Fig.1. The EA on the chart

**Recommendations:**

* Used for enabling and disabling all the experts running in the terminal and for closing all positions.
