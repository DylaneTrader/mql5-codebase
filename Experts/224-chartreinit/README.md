# ChartReinit

- **Catégorie** : Experts
- **Auteur** : [Vladimir Gomonov](https://www.mql5.com/en/users/metadriver)
- **Publié** : 2010-11-29T12:07Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/224
- **Fichiers** : `reinitchart.mq5`, `reinitclass.mqh`

> Chart reinitialization with recalculation of all chart indicators.

## Description

The Expert Advisor adds a button to the bottom right corner of each chart. After press of the button it reinitializes all charts of the chart symbol.

The chart reinitialization is implemented by termporary change of the chart timeframe.

This way is simple and doesn't has side effects, because it doesn't redraw (and recalculate) the temporary chart window.

**Input parameters:**

```
//--- input parameters
input string   SampleText="Recalculate";      // Button text
input color    SampleTextColor=NavajoWhite;   // Text color
input color    SampleBackColor=SlateGray;     // Button background
```

![ReInitChart Expert Advisor](https://c.mql5.com/18/255/ReInitChart__2.jpg "ReInitChart Expert Advisor")
