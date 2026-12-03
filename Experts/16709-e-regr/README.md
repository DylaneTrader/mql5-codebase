# e-Regr

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2017-01-19T16:53Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/16709
- **Fichiers** : `e-Regr.mq5`, `i-Regr.mq5`

> e-Regr MetaTrader 5 Expert Advisor. Trading by i-Regr (Regression Channel). Extensive use of the standard library classes.

## Description

Trading by [i-Regr](/en/code/16691 "i-Regr") (Regression Channel):

![i Regr Buy](https://c.mql5.com/18/278/i_Regr_Buy__1.png "i Regr Buy")

![i Regr Take Profit](https://c.mql5.com/18/278/i_Regr_Take_Profit__1.png "i Regr Take Profit")

Regression Channel: Linear Regression Channel, Quadratic (Parabolic) Regression Channel, Cubic Regression Channel.

Implemented the trend protection: if a previous day's D1 exceeds 1500 pips ("**protection size D1 bar"** input) – disable trading and close all open positions.

Test period: 2016.01.01 — 2016.10.26, initial deposit — 10 000, timeframe — H1:

![i Regr tester](https://c.mql5.com/18/278/i_Regr_tester__1.png "i Regr tester")

In the below code, it is already assumed that i-Regr indicator is already in the \MQL5\Indicators\ folder:

//+------------------------------------------------------------------+  
 //| Expert initialization function                                   |  
 //+------------------------------------------------------------------+  
 int OnInit()  
   {  
    m\_symbol.Name(Symbol());                  // sets symbol name  
    m\_trade.SetExpertMagicNumber(m\_magic);    // sets magic number  
 //--- create handle of the indicator i-Regr  
    handle\_i\_Regr=iCustom(Symbol(),Period(),"i-Regr",  
                          Regr\_kstd,  
                          Regr\_degree,  
                          Regr\_bars,  
                          Regr\_shift  
                          );  
 //--- if the handle is not created   
    if(handle\_i\_Regr==INVALID\_HANDLE)
