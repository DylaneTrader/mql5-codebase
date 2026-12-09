# CCI (mimic)

- **Catégorie** : Indicators
- **Auteur** : [Mladen Rakic](https://www.mql5.com/en/users/mladen)
- **Publié** : 2021-11-11T09:55Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/37102
- **Fichiers** : `Cci_smimicn.mq5`

> CCI (mimic)

## Description

This indicator is one of the series of "experiments"

* even though it is named CCI, it is not actually CCI
* the calculating method is changed significantly compared to original CCI which make the usage as it is usual for classical version (via fixed levels) obsolete
* for that reason a sort of dynamic levels are added (a sort of Donchian channel levels added)
* basic types of averages can be used :

+ for main calculation
+ for price smoothing (as a possible method of signals filtering without significant lag addition)

![](https://c.mql5.com/18/295/Capture_cb__22.png)

[![](https://c.mql5.com/18/295/Capture__45.png)](https://c.mql5.com/18/295/Capture__44.png "https://c.mql5.com/18/101/Capture__2.png")

**Recommendations:**

* You can use the color changes as signals

**Comparison :**

* An example why is it still called CCI.
* Upper is this indicator, lower is the classical CCI.
* Regardless of the completely different values produced, the relative values / slopes are very similar

[![](https://c.mql5.com/18/295/Capture_c1k__1.png)](https://c.mql5.com/18/295/Capture_51m__1.png "https://c.mql5.com/18/101/Capture_51m.PNG")
