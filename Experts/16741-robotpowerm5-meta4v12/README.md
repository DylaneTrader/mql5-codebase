# RobotPowerM5 meta4V12

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2017-01-19T16:55Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/16741
- **Fichiers** : `RobotPowerM5_meta4V12.mq5`

> Analyzing iBullsPower and iBearsPower indicators on the first bar.

## Description

The Expert Advisor is based on analyzing iBullsPower and iBearsPower indicator readings on the first bar:

//+------------------------------------------------------------------+  
 //|  Calculate indicators' value                                     |  
 //+------------------------------------------------------------------+  
 void calculateIndicators()  
   {  
    bull = iBullsPowerGet(1);  
    bear = iBearsPowerGet(1);  
    Comment("bull+bear= ",bull+bear);  
 //b = 1 \* Point() + iATRGet(1)\*1.5;  
 //s = 1 \* Point() + iATRGet(1)\*1.5;  
    isBuying  = (bull+bear > 0);  
    isSelling = (bull+bear < 0);  
    isClosing = false;  
   }

Testing on EURUSD M5, deposit $100, 2016.06.01-2016.10.31, default parameters:

![RobotPowerM5_meta4V12](https://c.mql5.com/18/279/RobotPowerM5_meta4V12_tester__1.png "RobotPowerM5_meta4V12")
