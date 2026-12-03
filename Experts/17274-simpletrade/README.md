# SimpleTrade

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2017-03-02T09:55Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/17274
- **Fichiers** : `SimpleTrade_.mq5`

> Comparing open prices of the zero and third bar.

## Description

The Expert Advisor compares open prices of the zero and third bar.

**Author of the idea** is [Oleksandr](/en/users/fduch "Oleksandr (Fduch)"), **author of the MQL5 code** is [barabashkakvn](/en/users/barabashkakvn).   

Condition to open a Buy position:

if(iOpen(0)>iOpen(3))

- If the opening price of a zero bar is higher than the opening price of the third bar.

Condition to open a Sell position:

if(iOpen(0)<=iOpen(3))

- If the opening price of a zero bar is less than or equal the opening price of the third bar.

![SimpleTrade Sell](https://c.mql5.com/18/280/SimpleTrade_Sell__1.png "SimpleTrade Sell")

Position is closed by StopLoss or at the beginning of the next bar:

![SimpleTrade Close All](https://c.mql5.com/18/280/SimpleTrade_Close_All__1.png "SimpleTrade Close All")

Since the EA works at the moment of emergence of a new bar, it is equipped with several protection steps — so as to avoid missing a whole bar due to possible position opening errors.

For example, if we cannot update the current prices, we should then reset the timer (static variable):

//--- Since we work on a new bar, if refresh of current  
            //--- prices fails, reset the timer  
            if(!RefreshRates())  
              {  
               curTime=iTime(1);  
               return;  
              }

Also we check the result of the trading operation:

1. The [Buy](/en/docs/standardlibrary/tradeclasses/ctrade/ctradebuy) or [Sell](/en/docs/standardlibrary/tradeclasses/ctrade/ctradesell) method must return true

1. and the [ResultDeal](/en/docs/standardlibrary/tradeclasses/ctrade/ctraderesultdeal) method should return a non-zero value

if an error occurs, we reset the timer:

if(iOpen(0)<=iOpen(3))  
           {  
            //--- Since we work on a new bar, if refresh of current  
            //--- prices fails, reset the timer  
            if(!RefreshRates())  
              {  
               curTime=iTime(1);  
               return;  
              }  
            //--- Since we work on a new bar, if if a trade operation fails,  
            //--- reset the timer  
            if(m\_trade.Sell(Lots,NULL,m\_symbol.Bid(),m\_symbol.Ask()+StopLoss\*m\_adjusted\_point))  
               if(m\_trade.ResultDeal()!=0)  
                  return;  
            curTime=iTime(1);  
            return;  
           }
