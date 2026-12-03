# Kijun Sen Robot

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2017-03-02T12:03Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/17462
- **Fichiers** : `Kijun_Sen_Robot.mq5`

> The Expert Advisor uses the following indicators: Ichimoku, MA, SAR. Optimized for currency pairs: GBPUSD and EURUSD with the M30 timeframe. The full description is available in the code.

## Description

**Author of the idea** — [John Smith](/en/users/scriptor "John Smith (Scriptor)"), **author of the MQL5 code** — [barabashkakvn](/en/users/barabashkakvn).

The Expert Advisor uses the following indicators: Ichimoku, MA, SAR. Optimized for currency pairs: GBPUSD and EURUSD with the M30 timeframe. The full description is available in comments to the code.

Trading is limited to specified hours only:

double longentry       =0.0;  
double shortentry      =0.0;  
int daystart           =7; /\* 5AM GMT \*/  
int dayend             =19;/\* 5PM GMT \*/  
int MAdir              =NEUTRAL;  
int precision          =4;
