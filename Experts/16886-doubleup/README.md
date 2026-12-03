# DoubleUp с изгибом

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2017-01-19T17:09Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/16886
- **Fichiers** : `DoubleUp2.mq5`

> The Expert Advisor works comparing iCCI and iMACD indicators.

## Description

**Author of the idea** — [Hazem](/en/users/hmmlotfy "Hazem (hmmlotfy)"), **author of the MQL5 code** — [barabashkakvn](/en/users/barabashkakvn).

The main difficulty of the code is comparing iCCI and iMACD values with the "Buy Sell Level" variable. The indicator values may be different several or even dozens of times.

For example, for EURUSD, USDJPY and USDSEK symbols as well as for all period values available in MetaTrader 5:

![iCCI max min](https://c.mql5.com/18/279/iCCI_max_min__1.png "iCCI max min")

![iMACD max min](https://c.mql5.com/18/279/iMACD_max_min__1.png "iMACD max min")

As you can see, iCCI is stable enough in its readings, while iMACD is highly dependent on the symbol price. To solve that, we may multiply iMACD values by a ratio:

void OnTick()  
  {  
//----  
   m\_ext\_lot=NormalizeDouble(m\_account.Balance()/50001.0,2);  
   if(m\_ext\_lot<0.1)  
      m\_ext\_lot=0.1;  
  
   m\_cci=iCCIGet(0);  
   m\_macd=iMACDGet(MAIN\_LINE,0)\*1000000;  
  
   m\_buy\_total=0;  
   m\_sell\_total=0;

![DoubleUp2 Open and Close](https://c.mql5.com/18/279/DoubleUp2_Open_and_Close__1.png "DoubleUp2 Open and Close")

**Tip:** EURUSD M30 is recommended.

Results from 2016.01.08 to 2016.11.06, EURUSD M30, initial deposit — 10 000:

![DoubleUp2 Open and Close tester](https://c.mql5.com/18/279/DoubleUp2_Open_and_Close_tester__1.png "DoubleUp2 Open and Close tester")
