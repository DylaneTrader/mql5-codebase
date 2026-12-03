# ADX System

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2017-01-26T09:17Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/17030
- **Fichiers** : `ADX_System.mq5`

> The Expert Advisor is based on the signals of the iADX (Average Directional Movement Index) indicator.

## Description

**Author of the idea** — [Collector](/en/users/collector "Collector (Collector)"), **author of the MQL5 code** — [barabashkakvn](/en/users/barabashkakvn).

Signals from the iADX (Average Directional Movement Index) indicator.

Making decisions about opening and closing positions based on the iADX values:

//+------------------------------------------------------------------+  
//| Expert tick function                                             |  
//+------------------------------------------------------------------+  
void OnTick()  
  {  
   double ADXP,ADXC,ADXDIPP;  
   double ADXDIPC,ADXDIMP,ADXDIMC;  
  
   ADXP = iADXGet(MAIN\_LINE, 2);  
   ADXC = iADXGet(MAIN\_LINE, 1);  
   ADXDIPP = iADXGet(PLUSDI\_LINE, 2);  
   ADXDIPC = iADXGet(PLUSDI\_LINE, 1);  
   ADXDIMP = iADXGet(MINUSDI\_LINE, 2);  
   ADXDIMC = iADXGet(MINUSDI\_LINE, 1);  
  
   int total=0;  
   for(int i=PositionsTotal()-1;i>=0;i--) // returns the number of open positions  
      if(m\_position.SelectByIndex(i))  
         if(m\_position.Symbol()==Symbol() && m\_position.Magic()==m\_magic)  
            total++;  
  
   if(total==0)  
     {  
      //--- no opened positions identified  
      if(m\_account.FreeMargin()<(1000\*Lots))  
        {  
         Print("We have no money. Free Margin = ",m\_account.FreeMargin());  
         return;  
        }  
      //--- check for long position (BUY) possibility  
      if((ADXP<ADXC) && (ADXDIPP<ADXP) && (ADXDIPC>ADXC))  
        {  
         if(!RefreshRates())  
            return;  
  
         if(m\_trade.Buy(Lots,m\_symbol.Name(),m\_symbol.Ask(),m\_symbol.Bid()-ExtStopLoss\*Point(),  
            m\_symbol.Ask()+ExtTakeProfit\*Point(),"adx sample"))  
           {  
            Print("BUY order opened : ",m\_trade.ResultPrice());  
           }  
         else  
           {  
            Print("Error opening BUY. Result Retcode: ",m\_trade.ResultRetcode(),  
                  ", description of result: ",m\_trade.ResultRetcodeDescription(),  
                  ", ticket of deal: ",m\_trade.ResultDeal());  
            return;  
           }  
        }  
      //--- check for short position (SELL) possibility  
      if((ADXP<ADXC) && (ADXDIMP<ADXP) && (ADXDIMC>ADXC))  
        {  
         if(!RefreshRates())  
            return;  
  
         if(m\_trade.Sell(Lots,m\_symbol.Name(),m\_symbol.Bid(),m\_symbol.Ask()+ExtStopLoss\*Point(),  
            m\_symbol.Bid()-ExtTakeProfit\*Point(),"adx sample"))  
           {  
            Print("SELL order opened : ",m\_trade.ResultPrice());  
           }  
         else  
            Print("Error opening Sell. Result Retcode: ",m\_trade.ResultRetcode(),  
                  ", description of result: ",m\_trade.ResultRetcodeDescription(),  
                  ", ticket of deal: ",m\_trade.ResultDeal());  
         return;  
        }  
      return;  
     }  
  
   for(int i=PositionsTotal()-1;i>=0;i--) // returns the number of open positions  
      if(m\_position.SelectByIndex(i))  
         if(m\_position.Symbol()==Symbol() && m\_position.Magic()==m\_magic)  
           {  
            if(m\_position.PositionType()==POSITION\_TYPE\_BUY) // long position is opened  
              {  
               if(ADXP>ADXC && ADXDIPP>ADXP && ADXDIPC<ADXC)  
                 {  
                  m\_trade.PositionClose(m\_position.Ticket()); // close position  
                  return; // exit  
                 }  
               if(ExtTrailingStop>0)  
                 {  
                  if(!RefreshRates())  
                     return;  
  
                  if(m\_symbol.Bid()-m\_position.PriceOpen()>Point()\*ExtTrailingStop)  
                    {  
                     if(m\_position.StopLoss()<m\_symbol.Bid()-Point()\*ExtTrailingStop)  
                       {  
                        m\_trade.PositionModify(m\_position.Ticket(),m\_symbol.Bid()-Point()\*ExtTrailingStop,  
                                               m\_position.TakeProfit());  
                        return;  
                       }  
                    }  
                 }  
              }  
            else  
              {  
               if(ADXP>ADXC && ADXDIMP>ADXP && ADXDIMC<ADXC)  
                 {  
                  m\_trade.PositionClose(m\_position.Ticket()); // close position  
                  return; // exit  
                 }  
               if(ExtTrailingStop>0)  
                 {  
                  if(!RefreshRates())  
                     return;  
  
                  if((m\_position.PriceOpen()-m\_symbol.Ask())>(Point()\*ExtTrailingStop))  
                    {  
                     if((m\_position.StopLoss()>(m\_symbol.Ask()+Point()\*ExtTrailingStop)) ||   
                        (m\_position.StopLoss()==0))  
                       {  
                        m\_trade.PositionModify(m\_position.Ticket(),m\_symbol.Ask()+Point()\*ExtTrailingStop,  
                                               m\_position.TakeProfit());  
                        return;  
                       }  
                    }  
                 }  
              }  
           }  
   return;  
  }

Result on EURUSD M15, from 2016.06.01 to 2016.11.24, initial deposit - 10000:

[![ADX System tester](https://c.mql5.com/18/279/ADX_System_tester__5.png "ADX System tester")](https://c.mql5.com/18/279/ADX_System_tester__4.png "https://c.mql5.com/18/55/ADX_System_tester__2.png")
