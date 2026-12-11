# InvestorsVsSpeculators

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2018-12-18T19:11Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22594
- **Fichiers** : `InvestorsVsSpeculators.mq5`

> InvestorsVsSpeculators indicator

## Description

Investors vs Speculators displays the ratio of major players' actions (Investors) to the actions of market traders (Speculators).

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

AVG - SMA(VOL, Period)

VOL - tick volume

![](https://c.mql5.com/18/288/InvestorsVsSpeculators__1.png)
