# MACD signal

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2017-01-26T09:25Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/17080
- **Fichiers** : `MACD_signal.mq5`

> The Expert Advisor uses signals from the indicators: ATR, MACD.

## Description

**Author of the idea** — [Collector](/en/users/collector "Collector (Collector)"), **author of the MQL5 code** — [barabashkakvn](/en/users/barabashkakvn). 

Uses signals from the indicators: ATR, MACD.

Block of getting the indicators:

Range=iATRGet(1);  
   rr=Range\*LEVEL;  
   Delta=iMACDGet(MAIN\_LINE,0)-iMACDGet(SIGNAL\_LINE,0);  
   Delta1=iMACDGet(MAIN\_LINE,1)-iMACDGet(SIGNAL\_LINE,1);

Open Buy if:

if(Delta>rr && Delta1<rr)

Open Sell if:

if(Delta<-rr && Delta1>-rr)
