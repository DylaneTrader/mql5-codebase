# PriceChanges

- **Catégorie** : Indicators
- **Auteur** : [fxsaber](https://www.mql5.com/en/users/fxsaber)
- **Publié** : 2025-04-10T09:28Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/49132
- **Fichiers** : `Chart.mqh`, `Error.mqh`, `PriceChange.mqh`, `PriceChanges.mqh`, `TwoVLines.mqh`, `PriceChanges.mq5`

> changing character prices on an interval

## Description

This multi-symbol indicator shows the price changes of symbols from the Market Watch between two dates defined by vertical lines.

This provides a convenient opportunity to evaluate what and how much has moved/moves to better/faster represent the market situation as a whole.

![](https://c.mql5.com/18/161/5751228654596.png)

### Management.

The dates are supposed to be managed with the mouse. And display - through the keyboard by following keys.

```
#define  KEYCODE_KEY_C          67 // |C| - KEY_C
#define  KEYCODE_NUMPAD_0       96 // |0| - NUMPAD_0
#define  KEYCODE_OPEN_BRACKET  219 // |[| - OPEN_BRACKET
#define  KEYCODE_CLOSE_BRACKET 221 // |]| - CLOSE_BRACKET
```

That allows you to quickly switch between the corresponding symbols. Convenience can be felt only by launching and trying it.

### Features.

The indicator restarts itself at startup. And self-starts when it changes the symbol.
