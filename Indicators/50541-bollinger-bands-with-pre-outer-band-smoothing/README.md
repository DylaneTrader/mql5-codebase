# Bollinger Bands with pre outer band smoothing

- **Catégorie** : Indicators
- **Auteur** : [Conor Mcnamara](https://www.mql5.com/en/users/phade)
- **Publié** : 2024-06-29T20:32Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/50541
- **Fichiers** : `Bollinger_Bands_with_pre_Band_Smoothing.mq5`

> Bollinger Bands with controllable outer band smoothing (pre smoothing)

## Description

The premise of this Bollinger Bands indicator is that the outer bands can be individually controlled via smoothing. Changing the smoothing period on the upper band does not have to reflect any change on the lower band, and likewise changing the smoothing period on lower band does not have to reflect any change on the upper band. The idea is to give you ultimate control of smoothing the outer bands.

The PRE smoothed BB makes the standard deviation on separate MAs (and it's based on the original BB calculation).

"Additive outer band smoothing" when set to true means that the smoothing period is added to the Bollinger Bands period that is set. When set to false, it uses its own period which is not related to the period value of the middle line. 

The pre band smoothing is quite simple, it is just adding an extra MA period on an outer band in the Bollinger Bands. It is your stereotypical Bollinger Bands but with added control.

[![](https://c.mql5.com/18/298/5390212423989__3.png)](https://c.mql5.com/18/298/5390212423989__2.png "https://c.mql5.com/18/155/5390212423989.png")
