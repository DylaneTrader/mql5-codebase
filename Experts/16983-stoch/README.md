# Stoch

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2017-01-26T09:09Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/16983
- **Fichiers** : `Stoch.mq5`

> Trades using the pending Sell Limit and Buy Limit orders. Removes all orders and closes positions at 23:59.

## Description

**Author of the idea** — [Collector](/en/users/collector "Collector (Collector)"), **author of the MQL5 code** — [barabashkakvn](/en/users/barabashkakvn).

Trades using the pending Sell Limit and Buy Limit orders. Removes all orders and closes positions at 23:59.

Calculation of prices for pending orders:

double temp\_h=iHigh(1);  
   double temp\_l=iLow(1);  
   double temp\_c=iClose(1);  
   double H4,L4;  
   H4 = (((temp\_h - temp\_l)\*1.1) / 2.0) + temp\_c;  
   L4 = temp\_c - ((temp\_h - temp\_l)\*1.1) / 2.0;  
//---  
   if(db!=str1.day\_of\_week && s==0)  
     {  
      if(!m\_trade.SellLimit(Lots,H4,Symbol(),  
         H4+ExtStopLoss\*Point(),  
         H4-ExtTakeProfit\*Point(),0,0,"H4"))  
         GlobalVariableSet("SELLLIMIT",0);  
      else  
        {  
         GlobalVariableSet("SELLLIMIT",1);  
         GlobalVariableSet("DateS",str1.day\_of\_week);  
        }  
     }  
//----  
   if(db!=str1.day\_of\_week && b==0)  
     {  
      if(!m\_trade.BuyLimit(Lots,L4,Symbol(),  
         L4-ExtStopLoss\*Point(),  
         L4+ExtTakeProfit\*Point(),0,0,"L4"))  
         GlobalVariableSet("BUYLIMIT",0);  
      else  
        {  
         GlobalVariableSet("BUYLIMIT",1);  
         GlobalVariableSet("DateB",str1.day\_of\_week);  
        }  
     }

In this case, if there are pending orders or open positions at 23:59, the orders are deleted and the positions are closed:

if(total\_pos>0 && str1.hour==23 && str1.min==59)  
      DeleteAllPositions();  
  
   if(total\_orders>0 && str1.hour==23 && str1.min==59)  
      DeleteAllOrders();

It is recommended to use it on H1:

![Stoch tester](https://c.mql5.com/18/193/Stoch_tester__1.png "Stoch tester")
