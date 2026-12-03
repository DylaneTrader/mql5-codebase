# MARE5.1

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2017-03-02T11:50Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/17428
- **Fichiers** : `MARE5_1.mq5`

> The MARE5.1 Expert Advisor is very easy to use. It uses the values of two Moving Averages (SMA) at the close of 0th, 2nd and 5th bar. The EA is configured to work on the M1 timeframe.

## Description

**Author of the idea** — [Collector](/en/users/collector "Collector (Collector)"), **author of the MQL5 code** — [barabashkakvn](/en/users/barabashkakvn).

The MARE5.1 Expert Advisor is very easy to use. It uses the values of two Moving Averages (SMA) at the close of 0th, 2nd and 5th bar. The EA is configured to work on the M1 timeframe.

Input Parameters:

* Lots — entry position volume
* TakeProfit — the Take Profit level
* StopLoss — the Stop Loss level
* MAFastPeriod — averaging period of the first Moving Average
* MASlowPeriod — averaging period of the second Moving Average
* MovingShift — MA shift (the same for both Moving Averages)
* HourTimeOpen and HourTimeClose — time (in hours), an interval inside which position opening is allowed

The OnInit() block contains security time validation:

if((HourTimeOpen<0 || HourTimeClose<0) || (HourTimeOpen>23 || HourTimeClose>23))  
     {  
      return(INIT\_PARAMETERS\_INCORRECT);  
     }  
   if(HourTimeOpen==HourTimeClose)  
     {  
      return(INIT\_PARAMETERS\_INCORRECT);  
     }  
   if(HourTimeOpen>HourTimeClose)  
     {  
      return(INIT\_PARAMETERS\_INCORRECT);  
     }

It means that time in hours cannot be less than "0" or greater than "23", overlapping is not allowed.

![MARE5.1 tester](https://c.mql5.com/18/280/MARE5_1_tester__1.png "MARE5.1 tester")
