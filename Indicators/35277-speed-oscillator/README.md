# Speed Oscillator

- **Catégorie** : Indicators
- **Auteur** : [Panteleimon Mar Andreadis](https://www.mql5.com/en/users/marco2030)
- **Publié** : 2021-06-20T13:50Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/35277
- **Fichiers** : `SpeedOscillatorv2_2.mq5`

> This oscillator can be used as a handle to judge a Moving Average's trend speed, based on this specific product's past trend history.

## Description

### Description

Measures current bar's Moving Average Speed, in relation to the average of # (averaging period) past bars.

This oscillator can be visually described with [Speed Indicator](/en/code/35255).

---

### Calculations

> **CurrentBar's**  speed / **Mean** speed of past **# bars**

```
         AvgPosBuffer[i] = pos_sum/InpSPeriod;
         AvgNegBuffer[i] = neg_sum/InpSPeriod;

         if(ExtMABuffer[i] - ExtMABuffer[i-1]>0)
         {
            SO[i] = (ExtMABuffer[i]-ExtMABuffer[i-1]) / AvgPosBuffer[i];
         }
         else if(ExtMABuffer[i] - ExtMABuffer[i-1]<0)
         {
            SO[i] = -((ExtMABuffer[i]-ExtMABuffer[i-1]) / AvgNegBuffer[i]); 
         }
         else 
         {
            SO[i] = 0;
         }
```

---

### Example

Moving Average (9)

Averaging Period (120)

![](https://c.mql5.com/18/194/SA-SO__1.png)

###
