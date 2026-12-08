# Perfect Seconds Chart

- **Catégorie** : Indicators
- **Auteur** : [Rajesh Kumar Nait](https://www.mql5.com/en/users/rajeshnait)
- **Publié** : 2024-10-03T23:41Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/52527
- **Fichiers** : `Perfect_Seconds_Chart.mq5`

> Perfect Seconds chart indicator allows you to convert minute candles of live data into seconds. 1. Choose any number of seconds to close a bar with accurate time. 2. This is Live OHLC rates based data, It works even if ticks are not available. 3. No external DLL required, it works smoothly on VPS 4. Fast and optimized code 5. Supports Crypto Pairs such as BInance, Kucoin and all other exchanges where Futures live chart can be converted into seconds easily. 6. Support all type of symbols such as Gold and Forex pairs. 7. Options to delete symbol and rates.

## Description

Perfect Seconds chart indicator allows you to convert minute candles of live data into seconds

Remove this line of code from OnInit and OnCalculate in case of you find indicator not working

```

if (ENUM_MQL_INFO_INTEGER(MQL_TESTER)) { return(INIT_SUCCEEDED);  }
```

1. Choose any number of seconds to close a bar with accurate time.  
  
2. This is Live OHLC rates based data, It works even if ticks are not available.  
  
3. No external DLL required, it works smoothly on VPS  
  
4. Fast and optimized code  
  
5. Supports Crypto Pairs such as BInance, Kucoin and all other exchanges where Futures live chart can be converted into seconds easily.  
  
6. Support all type of symbols such as Gold and Forex pairs.  
  
7. Options to delete symbol and rates.

[![](https://c.mql5.com/18/299/4568687682__3.png)](https://c.mql5.com/18/299/4568687682__2.png "https://c.mql5.com/18/156/4568687682.png")
