# Fractals - adjustable period and prices

- **Catégorie** : Indicators
- **Auteur** : ?
- **Publié** : 2023-09-21T10:47Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/46512
- **Fichiers** : `Fractal_adjustable.mq5`

> Fractals - adjustable period and prices for MT5

## Description

MQL5 version of MQL4 indicator :

[https://www.mql5.com/en/code/25473](/en/code/25473)

One of the "classics" but with a twist - unlike the built in fractals indicator, this one allows you to :

* adjust the fractals period (the built in fractal indicator is using period 5)
* chose prices for high and low (might be useful in some cases - in extreme whipsaw market conditions, for example)

PS: also, the way how fractals are calculated does not prevent having fractal up and fractal down at the same bar and that is a correct way how it should be calculated. Limiting it to just one fractal per bar is introducing a bias that has no mathematical cause

[![](https://c.mql5.com/18/298/1112964120158__3.png)](https://c.mql5.com/18/298/1112964120158__2.png "https://c.mql5.com/18/152/1112964120158.png")
