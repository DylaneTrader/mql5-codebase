# TrendMeLeaveMe

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2017-01-19T17:12Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/16921
- **Fichiers** : `TrendMeLeaveMe.mq5`

> The semi-automated Expert Advisor using a trend line (TrendLIne).

## Description

**Author of the idea** — [Ahmad Waddah Attar](/en/users/waddahattar "Ahmad Waddah Attar (waddahattar)"), **author of the mq5 code** — [barabashkakvn](/en/users/barabashkakvn).

TrendMeLeaveMe is a MetaTrader 5 EA. The semi-automated Expert Advisor using a trend line (TrendLIne).

Before launching the EA, simply draw a bullish or a bearish trend. Set the properties, launch the EA and you are free to focus your attention on something else.

This is an automated EA. First, you should draw an upward, downward or horizontal trend:

![Trend Line](https://c.mql5.com/18/279/TrendMeLeaveMe_Trend_Line__1.png "Trend Line")

Name it **buystop** or **sellstop** and set the **BuyStop\_StepUpper**, **BuyStop\_StepLower**, **SellStop\_StepUpper** and **SellStop\_StepLower** parameters 

When the price enters the area between your buystop and BuyStop\_StepLower levels, the EA opens a buystop order following the BuyStop\_StepUpper price. When the price enters the area between your sellstop and SellStop\_StepUpper levels, the EA opens a sellstop order following the SellStop\_StepLower price.   
  
The EA always changes the OpenPrice for both order types when the price follows a trend till it leaves the displayed area.  
  
 You can adjust **BuyStop\_StopLoss** , **BuyStop\_Takeprofit** and **BuyStop\_Lot** to open a buystop order. You can also set **SellStop\_StopLoss**, **SellStop\_Takeprofit** and **SellStop\_Lot** for a sellstop order.  
   
Here is how it looks on the charts:

![](https://c.mql5.com/18/279/chart_1__3.gif)

Another example:

![](https://c.mql5.com/18/279/chart1__1.gif)
