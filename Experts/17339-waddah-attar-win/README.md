# Waddah Attar Win

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2017-03-02T10:01Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/17339
- **Fichiers** : `Waddah_Attar_Win.mq5`

> Pending Buy Limit (BuyLimit) and Sell Limit (SellLimit) orders. Using OnTradeTransaction().

## Description

**Author of the idea** — [Ahmad Waddah Attar](/en/users/waddahattar "Ahmad Waddah Attar (waddahattar)"), **author of thr MQL5 code** — [barabashkakvn](/en/users/barabashkakvn). 

The Expert Advisor trades using pending Buy Limit (BuyLimit) and Sell Limit (SellLimit) orders. Once the price moves very close to the pending order:

if((m\_symbol.Ask()-LastBuyLimitPrice)<=5\*m\_symbol.Point()) // FirstLot очень близко  
      m\_trade.BuyLimit(LastBuyLimitLot+IncLot,m\_symbol.NormalizePrice(LastBuyLimitPrice-ExtStep));  
  
   if((LastSellLimitPrice-m\_symbol.Bid())<=5\*m\_symbol.Point()) // FirstLot очень близко  
      m\_trade.SellLimit(LastBuyLimitLot+IncLot,m\_symbol.NormalizePrice(LastSellLimitPrice+ExtStep));

Place one more pending order.

To get the last price of the placed order we use [OnTradeTransaction](/en/docs/basis/function/events)():

//+------------------------------------------------------------------+  
//| TradeTransaction function                                        |  
//+------------------------------------------------------------------+  
void OnTradeTransaction(const MqlTradeTransaction &trans,  
                        const MqlTradeRequest &request,  
                        const MqlTradeResult &result)  
  {  
//--- Get the trade type as a value of the enumeration   
   ENUM\_TRADE\_TRANSACTION\_TYPE type=trans.type;  
   Print(EnumToString(type));  
//--- if a deal — the result of deal adding to history  
   if(type==TRADE\_TRANSACTION\_ORDER\_ADD)  
     {  
      long     order\_type        =0;  
      double   order\_price       =0.0;  
      double   order\_volume      =0.0;  
      string   order\_symbol      ="";  
      long     order\_magic       =0;  
      if(OrderSelect(trans.order)) // Select pending orders   
        {  
         order\_type=OrderGetInteger(ORDER\_TYPE);  
         order\_price=OrderGetDouble(ORDER\_PRICE\_OPEN);  
         order\_volume=OrderGetDouble(ORDER\_VOLUME\_INITIAL);  
         order\_symbol=OrderGetString(ORDER\_SYMBOL);  
         order\_magic=OrderGetInteger(ORDER\_MAGIC);  
        }  
      else  
         return;  
      if(order\_symbol==m\_symbol.Name() && order\_magic==m\_magic)  
        {  
         if(order\_type==ORDER\_TYPE\_BUY\_LIMIT)  
           {  
            LastBuyLimitPrice=order\_price;  
            LastBuyLimitLot=order\_volume;  
           }  
         if(order\_type==ORDER\_TYPE\_SELL\_LIMIT)  
           {  
            LastSellLimitPrice=order\_price;  
            LastSellLimitlLot=order\_volume;  
           }  
        }  
     }  
  }

Testing on EURUSD, M15 from 2015.06.07 to 2016.12.31 — "Every tick" mode, initial deposit 10000:

![Waddah Attar Win tester](https://c.mql5.com/18/280/Waddah_Attar_Win_tester__1.png "Waddah Attar Win tester")
