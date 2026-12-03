# CrossMA

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2017-01-26T09:05Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/16949
- **Fichiers** : `CrossMA.mq5`

> Intersection of two iMA (MA). Uses the iATR indicator.

## Description

**Author of the idea** — [George F.Peskov](/en/users/george-on-don "George F.Peskov (George-on-Don)"), **author of the MQL5 code** — [barabashkakvn](/en/users/barabashkakvn).

Trading system based on intersection of two iMA (MA) stop loss is set automatically based on the value of ATR. Email message is sent whenever a position is opened or closed. Parameters can be selected by backtesting.

Getting the indicator values on the first and second bars:

//--- get Moving Average   
   mas=iMAGet(handle\_iMA1,1);       // long moving average 12  
   maf=iMAGet(handle\_iMA2,1);       // short moving average 4  
   mas\_p=iMAGet(handle\_iMA1,2);     // long moving average 12  
   maf\_p=iMAGet(handle\_iMA2,2);     // short moving average 4  
   Atr=iATRGet(0);

Check conditions for selling:

//--- Condition for selling  
   if(maf<mas && maf\_p>=mas\_p)  
     {  
      double lots=LotsOptimized();  
      double stop\_loss=NormalizeDouble(m\_symbol.Ask()+Atr,Digits());  
      res=m\_trade.Sell(lots,Symbol(),m\_symbol.Bid(),stop\_loss,0);  
      if(SndMl==true && res)  
        {  
         sHeaderLetter="Operation SELL by"+Symbol()+"";  
         sBodyLetter="Deal Sell by"+Symbol()+" at "+DoubleToString(m\_symbol.Bid(),Digits())+  
                     ", and set stop/loss at "+DoubleToString(stop\_loss,Digits())+"";  
         sndMessage(sHeaderLetter,sBodyLetter);  
        }  
      return;  
     }

Check conditions for buying:

//--- Condition for buying  
   if(maf>mas && maf\_p<=mas\_p)  
     {  
      double lots=LotsOptimized();  
      double stop\_loss=NormalizeDouble(m\_symbol.Bid()-Atr,Digits());  
      res=m\_trade.Buy(lots,Symbol(),m\_symbol.Ask(),stop\_loss,0);  
      if(SndMl==true && res)  
        {  
         sHeaderLetter="Operation BUY at"+Symbol()+"";  
         sBodyLetter="Deal Buy at"+Symbol()+" for "+DoubleToString(m\_symbol.Ask(),Digits())+  
                     ", and set stop/loss at "+DoubleToString(stop\_loss,Digits())+"";  
         sndMessage(sHeaderLetter,sBodyLetter);  
        }  
      return;  
     }
