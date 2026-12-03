# Altarius RSI Stohastic

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2017-03-02T09:51Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/17236
- **Fichiers** : `Altarius_RSI_Stohastic.mq5`

> Uses two iStochastic (Stochastic Oscillator) indicators and one iRSI (RSI, Relative Strength Index). Calculates the lot size based on the analysis of closed trades.

## Description

The EA uses two iStochastic (Stochastic Oscillator) indicators and one iRSI (RSI, Relative Strength Index).

**Author of the idea** — [cxa](/en/users/altarius "cxa (Altarius)"), **author of the MQL5 code** — [barabashkakvn](/en/users/barabashkakvn).

Calculates the lot size based on the analysis of closed trades:

//+------------------------------------------------------------------+  
//| Calculating optimal lot size                                  |  
//+------------------------------------------------------------------+  
double LotsOptimized()  
  {  
   double lot=Lots;  
   int    losses=0;                  // number of losses deals without a break  
//--- select lot size  
   lot=NormalizeDouble(m\_account.FreeMargin()\*MaximumRisk/1000.0,2);  
//--- calcuulate number of losses orders without a break  
   if(DecreaseFactor>0)  
     {  
      //--- request trade history   
      HistorySelect(TimeCurrent()-86400,TimeCurrent()+86400);  
      //---   
      uint     total=HistoryDealsTotal();  
      //--- for all deals   
      for(uint i=0;i<total;i++)  
        {  
         if(!m\_deal.SelectByIndex(i))  
           {  
            Print("Error in history!");  
            break;  
           }  
         if(m\_deal.Symbol()!=Symbol() || m\_deal.Entry()!=DEAL\_ENTRY\_OUT)  
            continue;  
         //---  
         if(m\_deal.Profit()>0)  
            break;  
         if(m\_deal.Profit()<0)  
            losses++;  
        }  
      if(losses>1)  
         lot=NormalizeDouble(lot-lot\*losses/DecreaseFactor,1);  
     }  
//--- return lot size  
   if(lot<0.1)  
      lot=0.1;  
   return(lot);  
  }

Results of Backtests on EURUSD and USDJPY:

![Altarius RSI Stohastic USDJPY, H1](https://c.mql5.com/18/193/Altarius_RSI_Stohastic_USDJPY_H1__1.png "Altarius RSI Stohastic USDJPY, H1")

![Altarius RSI Stohastic EURUSD,H1](https://c.mql5.com/18/193/Altarius_RSI_Stohastic_EURUSD_H1__1.png "Altarius RSI Stohastic EURUSD,H1")

![Altarius RSI Stohastic USDJPY,M15](https://c.mql5.com/18/193/Altarius_RSI_Stohastic_USDJPY_M15__1.png "Altarius RSI Stohastic USDJPY,M15")

![Altarius RSI Stohastic EURUSD,M15](https://c.mql5.com/18/193/Altarius_RSI_Stohastic_EURUSD_M15__1.png "Altarius RSI Stohastic EURUSD,M15")
