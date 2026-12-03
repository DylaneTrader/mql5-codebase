# Autotrade

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2017-03-02T09:53Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/17246
- **Fichiers** : `Autotrade.mq5`

> The Expert Advisor places two pending orders (BuyStop and SellStop) with the specified expiration.

## Description

Two pending orders (BuyStop and SellStop) are placed with the specified expiration.

**Author of the idea** — [John Smith](/en/users/scriptor "John Smith (Scriptor)"), **author of the MQL5 code** — [barabashkakvn](/en/users/barabashkakvn).

**Operation Start**

Placing two pending orders:

![Autotrade start](https://c.mql5.com/18/193/Autotrade_start__1.png "Autotrade start")

Then we expect operation with only one position — if two positions are opened for any reason, both of them should be deleted:

//--- Control: the EA must work simultaneously with only one position  
   if(total>1)  
     {  
      if(count\_buy>1 || count\_sell>1 || count\_buy+count\_sell>1)  
        {  
         CloseAllPositions(); // Close all positions if anything goes wrong  
         return;              // Exit  
        }  
     }

**Managing the open position.**

First we check if minimum profit is reached. At the same time, the size of bar 1 must be less than "stabilization of points". If the condition is met, close the position and exit.

if(m\_position.Profit()>MinProfit && MathAbs(iClose(1)-iOpen(1))<=ExtStabilization)  
                 {  
                  m\_trade.PositionClose(m\_position.Ticket());  
                  DeleteOrders(ORDER\_TYPE\_SELL\_STOP);  
                  return;  
                 }

Second check — checking simultaneously if absolute profit or loss is reached. If condition is met, close the position.

if(m\_position.Profit()>=AbsoluteFixation || m\_position.Profit()<=-AbsoluteFixation)  
                 {  
                  m\_trade.PositionClose(m\_position.Ticket());  
                  DeleteOrders(ORDER\_TYPE\_SELL\_STOP);  
                 }

Results on  EURUSD, H1 from 2016.06.01 to 2016.12.21:

![Autotrade test](https://c.mql5.com/18/193/Autotrade_test__1.png "Autotrade test")
