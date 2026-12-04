# Multicurrency trading panel or a game system

- **Catégorie** : Experts
- **Auteur** : [Sergey Pavlov](https://www.mql5.com/en/users/dc2008)
- **Publié** : 2016-06-30T12:46Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/15412
- **Fichiers** : `ClassRow.mqh`, `ClassUnit.mqh`, `ClassWin.mqh`, `mult_panel.mq5`

> An example of using the MasterWindows library for creating a multicurrency game trade panel.

## Description

The game panel for multicurrency manual and automated trading demonstrates the possibilities of the [MasterWindows](/en/code/15059) library. The panel code has been automatically generated using the environment for visual design of interface windows [MasterWindows for MQL5](/en/market/product/15239).

By analyzing the price databases of the [ENUM\_APPLIED\_PRICE](/en/docs/constants/indicatorconstants/prices#enum_applied_price_enum) type of three symbols (EURUSD, USDJPY and GBPUSD), you can make an assumption about the future price movement. The probability of such movement is shown as a scale and in terms of percentage on the buttons. The functionality of the trade panel allows sending requests for the broker to execute trading operations. Market orders are used in this example. You can additionally reduce or increase the volume of a position, set a lot volume for each of the symbols, close a position and enable **AutoTrader**.

**AutoTrader** means automated trading based on the signals of the panel. The mode can be activated by pressing the appropriate button.

The panel consists of three blocks for each of the symbols allowing you to perform "manual" trading.

The lower line of the panel contains three buttons: managing autotrader; resetting a lot size for each symbol (ClrLot) and the button for closing all positions (CLOSE ALL).

**Input data:**

```
input ENUM_TIMEFRAMES   tf1=PERIOD_M5;// EURUSD chart period for signal calculation
input ENUM_TIMEFRAMES   tf2=PERIOD_M5;// USDJPY chart period for signal calculation
input ENUM_TIMEFRAMES   tf3=PERIOD_M5;// GBPUSD chart period for signal calculation
```

You can set the required chart period, from which the program will copy price data for calculation, for each of the symbols.

![Fig. 1. The multicurrency game trade panel](https://c.mql5.com/18/192/EURUSDM1__3.png "Fig. 1. The multicurrency game trade panel")

Fig. 1. The multicurrency game trade panel.

**Tips:**

* The [MasterWindows](/en/code/15059) library should be added to the \MQL5\Include\ folder. The library provides adequate operation of the interface windows you create.
* For a better display of created interface windows, use graphical schemes with a black background.
* This is a demo panel (a joke program) and is not intended for live accounts. However, you can modify or replace the **BUYorSELL()** signal generation function in accordance with your trading system, add position support function , and try to use it on a live account.
