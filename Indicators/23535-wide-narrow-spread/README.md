# Wide_Narrow_Spread

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2019-02-07T09:00Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23535
- **Fichiers** : `Wide_Narrow_Spread.mq5`

> Indicator Wide/Narrow Spread bar

## Description

Indicator Wide/Narrow Spread bar displays the largest and the smallest bar over the selected period as colored candles.

It has three adjustable parameters:

* **Range** - search range
* **Show wide spread bar** - show the largest bar (Yes/No)
* **Show narrow spread bar** - show the smallest bar (Yes/No)

Calculations:

* If Max = HL,  
  WS = Max/Point and the candle color is blue

* If Min = HL,  
  NS = Min/Point and the candle color is red

where:

HL = High - Low  
Max, Min - the maximum and minimum HL within the Range

![](https://c.mql5.com/18/291/Wide_Narrow_Spread__1.png)
