# InvestorsVsSpeculatorsDelta

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2018-12-18T19:11Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22599
- **Fichiers** : `InvestorsVsSpeculatorsDelta.mq5`

> Investors vs Speculators Delta indicator

## Description

Investors vs Speculators Delta - yet another version of [Investors vs Speculators](/en/code/22594) - displays the ratio of major players' actions (Investors) to the actions of market traders (Speculators) as a colored histogram.

It has two configurable parameters:

* **Period** - calculation period
* **AD method** - accumulation/distribution calculation method

+ **Classical MT** - standard as in MetaTrader
+ **Trade Station** - as in Trade Station

Calculation:

Delta = Investors - Speculators

where:

* If VOL > AVG  
  Speculators = PrevSpeculators  
  Investors = PrevInvestors + AD

* otherwise  
  Investors = PrevInvestors  
  Speculators = PrevSpeculators + AD

* If AD method = Classical MT  
  AD = ((Close - Low) - (High - Close)) / (High - Low) \* VOL

* If AD method = Trade Station  
  AD = (Close - Open) / (High - Low) \* VOL

AVG - SUM/Period

VOL - tick volume

SUM - VOL sum with the exception of the current one (starting from PrevVOL) in the Period range

![](https://c.mql5.com/18/288/InvestorsVsSpeculatorsDelta__1.png)
