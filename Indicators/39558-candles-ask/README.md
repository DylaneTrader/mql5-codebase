# Candles Ask

- **Catégorie** : Indicators
- **Auteur** : [Vladimir Karputov](https://www.mql5.com/en/users/barabashkakvn)
- **Publié** : 2022-05-30T19:51Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/39558
- **Fichiers** : `Candles_Ask.mq5`

> The indicator displays the 'Ask' line -> a spread is added to the 'Close' price

## Description

### Indicator

The 'Ask' line is formed as the 'Close' price + the value from the '***spread***' array (we take the array from OnCalculate)

```
int OnCalculate(const int rates_total,
                const int prev_calculated,
                const datetime &time[],
                const double &open[],
                const double &high[],
                const double &low[],
                const double &close[],
                const long &tick_volume[],
                const long &volume[],
                const int &spread[])
```

![Candles Ask](https://c.mql5.com/18/296/Candles_Ask__1.png "Candles Ask")

Pic. 1. Candles Ask
