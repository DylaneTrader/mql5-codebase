# Total_Power

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2019-01-02T14:28Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22986
- **Fichiers** : `Total_Power.mq5`

> Indicator Total Power

## Description

Total Power is a power indicator. It displays three lines: Bulls power, bears power, and total power.

It has two adjustable parameters:

* **Power period** - power calculation period
* **EMA period** - moving average calculation period

Calculations:

BullPower = BullCount \* 100 / Power period  
BearPower = BearCount \* 100 / Power period  
TotalPower= Abs(BearCount - BullCount) \* 100 / Power period

where:

* If HighPW > MA  
  BullCount = BullCount+1

* If LowPW < MA  
  BearCount = BearCount+1

HighPW, LowPW - High and Low prices within the range of Power period

MA - EMA(Close, Period MA)

![](https://c.mql5.com/18/289/Total_Power__1.png)
