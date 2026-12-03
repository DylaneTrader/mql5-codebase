# Expert MACD EURUSD 1 Hour

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2017-01-26T09:07Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/16967
- **Fichiers** : `Expert_MACD_EURUSD_1_Hour.mq5`

> Works based on the iMACD (MACD) indicators

## Description

**Author of the idea** — [Gabriel](/en/users/bifeancho "Gabriel (bifeancho)"), **author of the MQL5 code** — [barabashkakvn](/en/users/barabashkakvn).

Works based on the iMACD (MACD) indicators.

Conditions to check the signals for opening a position:

void OpenBuyOrSell()  
  {  
   double mac1,mac2,mac3,mac4,mac5,mac6,mac7,mac8;  
   mac1 = iMACDGet(MAIN\_LINE,0);  
   mac2 = iMACDGet(MAIN\_LINE,1);  
   mac3 = iMACDGet(MAIN\_LINE,2);  
   mac4 = iMACDGet(MAIN\_LINE,3);  
   mac5 = iMACDGet(SIGNAL\_LINE,0);  
   mac6 = iMACDGet(SIGNAL\_LINE,1);  
   mac7 = iMACDGet(SIGNAL\_LINE,2);  
   mac8 = iMACDGet(SIGNAL\_LINE,3);  
  
//--- check for long position (BUY) possibility  
   if(mac8>mac7 && mac7>mac6 && mac6<mac5 && mac4>mac3 && mac3<mac2 && mac2<mac1 && mac2<-0.00020 && mac4<0 && mac1>0.00020)  
     {  
      if(!RefreshRates())  
         return;  
      double volume=LotsOptimized();  
      if(volume==0)  
         return;  
      m\_trade.Buy(volume,Symbol(),m\_symbol.Bid(),0,0,"Expert MACD");  
      return;  
     }  
//--- check for short position (SELL) possibility  
   if(mac8<mac7 && mac7<mac6 && mac6>mac5 && mac4<mac3 && mac3>mac2 && mac2>mac1 && mac2>0.00020 && mac4>0 && mac1<-0.00035)  
     {  
      if(!RefreshRates())  
         return;  
      double volume=LotsOptimized();  
      if(volume==0)  
         return;  
      m\_trade.Sell(volume,Symbol(),m\_symbol.Ask(),0,0,"Expert MACD");  
      return;  
     }  
  }

Opening Buy on the chart:

![Expert MACD EURUSD 1 Hour buy](https://c.mql5.com/18/193/Expert_MACD_EURUSD_1_Hour_buy__1.png "Expert MACD EURUSD 1 Hour buy")
