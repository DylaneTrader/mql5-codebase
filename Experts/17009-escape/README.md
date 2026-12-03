# escape

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2017-01-26T09:14Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/17009
- **Fichiers** : `escape.mq5`

> The Expert Advisor trades based on two iMA: iMA(5) and iMA(4) on the M5 timeframe.

## Description

**Author of the idea** — [pcbiz](/en/users/pcbiz "pcbiz (pcbiz)"), **author of the MQL5 code** — [barabashkakvn](/en/users/barabashkakvn).

The Expert Advisor trades based on two iMA: iMA(5) and iMA(4) on the M5 timeframe. Individual TakeProfit and StopLoss levels are set for Buy and Sell.

Block for making decisions:

if(!ExistPositions())  
     {  
      double diClose\_M5\_1=iClose(1,Symbol(),PERIOD\_M5);  
      double diMA5=iMAGet(handle\_iMA\_5,1);  
      double diMA4=iMAGet(handle\_iMA\_4,1);  
  
      if((diClose\_M5\_1<diMA5))  
        {  
         OpenBuy();  
         return;  
        }  
  
      if((diClose\_M5\_1>diMA4))  
        {  
         OpenSell();  
         return;  
        }  
     }

The conditions are checked only when a new bar appears. This way the load on CPU is greatly reduced, and testing in the "Every tick" or "Every tick based on real ticks" testing modes is performed quite fast.

Test results on EURUSD M5, from 2016.06.01 to 2016.11.23, initial deposit - 1000:

![escape tester](https://c.mql5.com/18/279/escape_tester__1.png "escape tester")
