# Chande's DMI - std adaptive with floating levels

- **Catégorie** : Indicators
- **Auteur** : [Mladen Rakic](https://www.mql5.com/en/users/mladen)
- **Publié** : 2019-01-29T12:22Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/24385
- **Fichiers** : `Chandes_dmi_afl1.mq5`

> Chande's DMI - std adaptive with floating levels

## Description

**Theory :**

> > Original definition of the Tushar Chande's and Stanley Kroll's DMI is the following :  
> >
> > The dynamic momentum index is used in technical analysis to determine if a security is overbought or oversold. This indicator, developed by Tushar Chande and Stanley Kroll, is very similar to the relative strength index (RSI). The main difference between the two is that the RSI uses a fixed number of time periods (usually 14), while the dynamic momentum index uses different time periods as volatility changes, typically between five and 30.

> > This version is deviating from it in a number of ways :  
> >
> > * it is using RSX instead of RSI for calculation (thus producing a much smoother result)
> > * it is using standard deviation adapting to calculate that RSX
> > * it is adding floating levels instead of using fixed levels for OB/OS signal. It is similar to the version using discontinued signal lines (originally published here : [Chande's DMI - with DSL)](/en/code/24384) , but the floating levels are different from discontinued signal lines in many things, but the main difference is that DSL, even though it is adapting itself to the values, it basically remains oscillation around some "central" value, while for floating levels there is no such limitation at all

**Usage :**

You can use color changes as signals. Color change can be one of the following :

* color change on slope change
* color change on outer levels cross
* color change on middle level cross. the middle signal line is calculated as the average of upper and lower level, which makes it a good new "zero" line (or 50 line in case of DMI)

![](https://c.mql5.com/18/291/cb__199.png)

[![](https://c.mql5.com/18/291/example__139.png)](https://c.mql5.com/18/291/example__138.png "https://c.mql5.com/18/80/example__24.png")
