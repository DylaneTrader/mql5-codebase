# ZigZag_Oscillator

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2019-02-07T08:48Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23420
- **Fichiers** : `ZigZag.mq5`, `ZigZag_Oscillator.mq5`

> Indicator ZigZag Oscillator

## Description

Indicator ZigZag Oscillator displays in a separate chart window a colored histogram of the Close price distance from the ZigZag pivot point (break).

It has four configurable parameters:

* **ZigZag Depth** - parameter ZigZag Depth
* **ZigZag Deviation** - parameter ZigZag Deviation
* **ZigZag Backstep** - parameter ZigZag Backstep
* **ZigZag pivot point** - pivot point to start calculating the distance from

Calculations:

ZZOsc = 100 \* (Close - LastZZ) / LastZZ

where:

LastZZ - ZigZag price on the pivot point

If the pivot point is equal to zero, then the counting will be started from the nearest left ZigZag break or from the end of its last ray.

![](https://c.mql5.com/18/194/ZigZag_Oscillator0__1.png)

Fig. 1. ZigZag Oscillator + ZigZag, ZigZag pivot point = 0

![](https://c.mql5.com/18/194/ZigZag_Oscillator1__1.png)

Fig. 2. ZigZag Oscillator + ZigZag, ZigZag pivot point = 1

![](https://c.mql5.com/18/194/ZigZag_Oscillator2__1.png)

Fig. 3. ZigZag Oscillator + ZigZag, ZigZag pivot point = 2
