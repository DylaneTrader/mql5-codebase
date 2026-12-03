# MACDCCI

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2017-01-26T09:29Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/17115
- **Fichiers** : `MACDCCI.mq5`

> Works based on two indicators: iCCI (Commodity Channel Index, CCI) and iMACD (Moving Average Convergence/Divergence, MACD). OnTradeTransaction().

## Description

**Author of the idea** — [Hazem](https://www.mql5.com/en/users/hmmlotfy "Hazem (hmmlotfy)"), **author of the MQL5 code** — [barabashkakvn](https://www.mql5.com/en/users/barabashkakvn "https://www.mql5.com/en/users/barabashkakvn").

Works based on two indicators: iCCI (Commodity Channel Index, CCI) and iMACD (Moving Average Convergence/Divergence, MACD). OnTradeTransaction().

As the CCI and MACD indicators have different scales of measurement, a conversion ratio has been introduced:

input int      macd\_coefficient=10000;       // alignment of cci and macd

The values are aligned here:

void OnTick()  
  {  
//---  
   double cci=iCCIGet(back);  
   double macd=iMACDGet(MAIN\_LINE,back)\*macd\_coefficient;  
   Comment("cci: ",DoubleToString(cci,2),"\n",  
           "macd: ",DoubleToString(macd,Digits()+1),"\n",  
           "buyLevel: ",buyLevel);

The clear information on the obtained values is displayed here right away - for visual inspection.

Also, an interesting idea has been implemented — the EA (in the OnTradeTransaction() function) performs the summation of unprofitable and profitable trades (the "**Number\_of\_losses**" variable). If closed with a loss — "**Number\_of\_losses**" increases by "1"; if closed with profit, "**Number\_of\_losses**" decreases by "1". When opening a position, the lot is calculated as: if "**Number\_of\_losses**">"0" (this means that currently there are more positions closed with loss than with profit) increase the lot by the "**increase**" coefficient. If "**Number\_of\_losses**"<"0" (this means that currently there are more positions closed with profit than with loss) — the lot size is taken from the coefficient:

if(Number\_of\_losses>0.0)  
         ExtLot=InpLot\*MathPow(2,increase);  
      else  
         ExtLot=InpLot;

Testing results on EURUSD,M30 from 2016.06.09 to 2016.12.04, initial deposit - 3000:

![MACDCCI tester](https://c.mql5.com/18/279/MACDCCI_tester__1.png "MACDCCI tester")
