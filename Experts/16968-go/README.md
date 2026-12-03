# GO

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2017-01-26T09:07Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/16968
- **Fichiers** : `GO.mq5`

> Signals based on four iMA (MA) indicators, by PRICE_OPEN, PRICE_HIGH, PRICE_LOW, PRICE_CLOSE prices. Trades only on hedge accounts.

## Description

**Author of the idea**— [Victor Chebotariov](/en/users/experttrader "Victor Chebotariov (ExpertTrader)"), **author of the MQL5 code** — [barabashkakvn](/en/users/barabashkakvn).

Signals based on four iMA (MA) indicators, by PRICE\_OPEN, PRICE\_HIGH, PRICE\_LOW, PRICE\_CLOSE prices. Trades only on hedge accounts.

Block for determining the signal direction:

double open =iMAGet(handle\_iMA\_open,0);  
   double high =iMAGet(handle\_iMA\_high,0);  
   double low  =iMAGet(handle\_iMA\_low,0);  
   double close=iMAGet(handle\_iMA\_close,0);  
   double GO=((close-open)+(high-open)+(low-open)+(close-low)+(close-high))\*iTickVolume(0);

The number of positions is limited by the parameter

input int               MaxPositions   =5;
