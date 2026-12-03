# Opening and Сlosing on time v2

- **Catégorie** : Experts
- **Auteur** : [Vladimir Karputov](https://www.mql5.com/en/users/barabashkakvn)
- **Publié** : 2017-01-19T17:08Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/16885
- **Fichiers** : `Opening_and__losing_on_time_v2.mq5`

> The Expert Advisor opens and closes at a certain time comparing two iMA indicators having different periods. A trade having a specified volume is opened at a specified symbol. Setting Stop Loss and Take Profit. Select position type: Buy or Sell.

## Description

The EA opens and closes positions at a specified time. The condition is additionally checked:

* for Buy —  if the fast iMA on the first bar exceeds the slow iMA   

  if(iMAGet(handle\_iMAFast,1)>iMAGet(handle\_iMASlow,1))  
                   {  
                    if(!RefreshRates())  
                       return;  
                    price=m\_symbol.Ask();  
                    if(Extm\_sl>0.0)  
                       sl=m\_symbol.Bid()-Extm\_sl;  
                    if(Extm\_tp>0.0)  
                       tp=m\_symbol.Bid()+Extm\_tp;  
                    m\_trade.Buy(m\_lots,InpSymbol,price,sl,tp);  
                   }

* for Sell — if the fast iMA on the first bar is less than the slow iMA  

  if(iMAGet(handle\_iMAFast,1)<iMAGet(handle\_iMASlow,1))  
                   {  
                    if(!RefreshRates())  
                       return;  
                    price=m\_symbol.Bid();  
                    if(Extm\_sl>0.0)  
                       sl=m\_symbol.Ask()+Extm\_sl;  
                    if(Extm\_tp>0.0)  
                       tp=m\_symbol.Ask()-Extm\_tp;  
                    m\_trade.Sell(m\_lots,InpSymbol,price,sl,tp);  
                   }

Only HH:mm are considered in the inputs (time).

**Inputs:**

***opening time (only HH:mm are considered)*** — position open time

***closing time (only HH:mm are considered)*** — position close time

***symbol*** — traded symbol

***volume transaction*** — position volume

***sell stop*** — stop loss level

***take profit***  — take profit level

***true -> Buy, false -> Sell*** — if "true", only "Buy" positions are opened; if "false", only "Sell" ones

***magic number*** — EA's magic number.
