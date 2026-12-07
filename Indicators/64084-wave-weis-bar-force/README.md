# Wave Weis Bar Force

- **Catégorie** : Indicators
- **Auteur** : [Gustavo Duca De Aguiar](https://www.mql5.com/en/users/gustavoduca)
- **Publié** : 2025-10-25T13:03Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/64084
- **Fichiers** : `WaveWeisBarForce.mq5`

> WaveWeisBarForce is a custom indicator based on Weis Waves logic. It accumulates volume into directional waves (bullish or bearish) and displays them as histograms with intensity levels. Bullish waves: 4 levels of green, from light to Lime. Bearish waves: 4 levels of red, from light to Red. WaveMax (white): shows the bar with the highest volume inside each wave. WaveClimax (yellow): highlights record accumulated volume across waves. This indicator helps traders visualise market pressure by volume accumulation and wave intensity, improving intraday and swing analysis.

## Description

### WaveWeisBarForce - Accumulated wave volume (Weis)

**WaveWeisBarForce** is an indicator that applies the logic of volume waves (Weis) to identify accumulations and changes in market direction.  
 It adds up the volume while the trend remains unchanged. When the direction changes, it starts a new wave and resets the accumulation to zero.  
 Intensity is calculated by levels, according to the ratio between the volume of the current wave and the largest recent accumulation ( *Intensity* window).

---

### Input parameters

* **Volume\_type** - Defines the volume source (tick or real).
* **Intensity** - Bar window used for intensity reference.
* **Bullish Levels (1 to 4)** - Scale of green, from lightest to **LIME**.
* **Bearish Levels (1 to 4)** - Red scale, from lightest to **RED**.

*Example of the input parameters screen:*

 [![](https://c.mql5.com/18/168/Captura_de_Tela_2025-09-24_a7s_8.09.33_PM.png)](https://c.mql5.com/18/168/Captura_de_Tela_2025-09-24_a5s_8.09.33_PM.png "https://c.mql5.com/18/168/Captura_de_Tela_2025-09-24_a5s_8.09.33_PM.png")  
 

---

### Visual interpretation

* **Bullish Levels**

  + Level 1: Very light green (low intensity wave).
  + Level 2: Light green.
  + Level 3: Medium green.
  + Level 4: **LIME** (maximum intensity bullish wave).
* **Bearish Levels**

  + Level 1: Very light red (low intensity wave).
  + Level 2: Light red.
  + Level 3: Medium red.
  + Level 4: **RED** (maximum intensity bearish wave).
* **WaveMax (white)** - Marks the bar with the highest volume within the current wave.
* **WaveClimax (yellow)** - Marks when the current wave's accumulation exceeds the best historical accumulation.

*Example of the indicator applied to the chart:*

 [![](https://c.mql5.com/18/168/Captura_de_Tela_2025-09-24_a0s_8.10.58_PM.png)](https://c.mql5.com/18/168/Captura_de_Tela_2025-09-24_aps_8.10.58_PM.png "https://c.mql5.com/18/168/Captura_de_Tela_2025-09-24_aps_8.10.58_PM.png")  
 

---

### Notes

* Only the current cumulative value is displayed in the legend.
* WaveMax and WaveClimax are hidden by default to keep the reading clean.
* The indicator is suitable for any asset and timeframe, and is especially useful for intraday studies.
