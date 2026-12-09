# CCI Color

- **Catégorie** : Indicators
- **Auteur** : [Vladimir Karputov](https://www.mql5.com/en/users/barabashkakvn)
- **Publié** : 2022-04-14T18:20Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/39003
- **Fichiers** : `CCI_Color.mq5`

> iCCI (Commodity Channel Index, CCI) indicator as a colored line

## Description

### The idea of the indicator

The principle of coloring the iCCI indicator line:

```
      //--- zero crossing
      if(CCI_Buffer[i-1]<0.0 && CCI_Buffer[i]>=0.0)
         CCC_Colors[i]=1.0;
      if(CCI_Buffer[i-1]>0.0 && CCI_Buffer[i]<=0.0)
         CCC_Colors[i]=0.0;
      //---
      if(CCI_Buffer[i]>=0.0)
         CCC_Colors[i]=1.0;
      else
         CCC_Colors[i]=0.0;
```

![CCI Color](https://c.mql5.com/18/295/CCI_Color__1.png "CCI Color")

Rice. 1. Two iMA Formula

Remember: Oscillator signals must be confirmed with a trend indicator
