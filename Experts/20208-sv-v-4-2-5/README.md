# SV v.4.2.5

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-04-18T17:20Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/20208
- **Fichiers** : `SV_v_4_2_5.mq5`

> The Expert Advisor opens no more than one position per day. Positions are opened at the specified time. It searches for the Highest and Lowest price in an interval. Data of two iMA (Moving Average, MA) indicators are used.

## Description

**Author of the idea**: [Evgeny](/en/users/gorby777 "Evgeny (gorby777)"), **MQ5 code author**: [barabashkakvn](/en/users/barabashkakvn).

The Expert Advisor opens no more than one position per day. Conditions for opening a position are checked at the specified time. The EA searches for the highest **high price** and the lowest **low price** in the **Analyzed interval**. The EA takes into account **Shift** of the interval from the current moment.

![SV v.4.2.5](https://c.mql5.com/18/283/SV_v_4_2_5__1.png "SV v.4.2.5")

Additional conditions: analysis of the position of the found prices (**highest price** and **lowest price**) relative to two Moving Averages: "Fast" and "Slow".

### Recommendations for Optimization

Use only the following parameters during the initial optimization: **Start hour**, **Shift** and **Analyzed interval**.

![SV v.4.2.5 optimization](https://c.mql5.com/18/283/SV_v_4_2_5_optimization__1.png "SV v.4.2.5 optimization")

### Input Parameters

* **Use Manual setting ("true" -> "Lots", "false" -> "Risk")** - enable/disable manual lot setting;
* **Lots** - manually set lot;
* **Stop Loss (in pips)** - Stop Loss value
* **Take Profit (in pips)** - Take Profit value
* **Trailing Stop (in pips)** - trailing value
* **Trailing Step (in pips)** - trailing step value
* **Risk in percent for a deal from a free margin** - risk per trade (if **Use Manual setting** == false);
* **Start hour** - trading start hour;
* **Start minute** - trading start minute;
* **Shift** - shift for the analyzed interval;
* **Analyzed interval** - the width of the analyzed interval;
  
* Parameters of the "Fast" Moving Average:

  + MA Fast: averaging period;
  + MA Fast: horizontal shift;
  + MA Fast: smoothing type;
  + MA Fast: type of price.
* Parameters of the "Slow" Moving Average:

  + MA Slow: averaging period;
  + MA Slow: horizontal shift;
  + MA Slow: smoothing type;
  + MA Slow: type of price.
* **magic number** - Expert Advisor's unique identifier.

Testing on USDJPY, H1:

![SV v.4.2.5 test](https://c.mql5.com/18/283/SV_v_4_2_5_test__1.png "SV v.4.2.5 test")
