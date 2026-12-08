# Time To Close v1.01 - MT5

- **Catégorie** : Indicators
- **Auteur** : [Tautvydas Vaitkus](https://www.mql5.com/en/users/tauv)
- **Publié** : 2025-03-01T03:09Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/56559
- **Fichiers** : `TimeToClose-v1_01.mq5`

> Time to candle Close. Dynamic text colours. Optimised for back-testing.

## Description

### Time To Close MT5

**TimeToClose-v1.01** is a chart indicator that displays real-time countdown to candle close with adaptive visual integration. I tried to make it simple, then polish it so it would work out of the box. Key features:

1. **Dynamic Color Adaptation:** Text colour automatically matches your theme by the candle border colour or candle body colour based on candle direction (bullish/bearish/doji), maintaining visual consistency with your chart theme.
2. **Strategy Tester Optimization**: Uses **MQL\_VISUAL\_MODE** detection to disable rendering in non-visual back-tests through **EnableTextInVisualBacktest** parameter, conserving system resources during optimisation.
3. **Multi-Timeframe Support**: Automatically adjusts display format using **PeriodSeconds()** calculations for all time-frames from 1-minute to monthly
4. **Customizable Display**: Configurable through:  
    - **TextFirstSeparator**/**TestSecondSeparator** for spacing  
    - **FontSize** and **TextAnchorPoint** positioning  
    - Optional **DateTime** display via **ShowTimeDate** parameter (disabled by default)

The indicator uses **EventSetMillisecondTimer(1000)** for precise 1-second updates while maintaining minimal CPU footprint through **OnCalculate()** optimisations. Visual elements are automatically removed during EA termination and refreshed after parameter changes.

**How to use it:**

1. Download
2. Compile in MetaEditor5
3. Run

**Black and White example:**

![](https://c.mql5.com/18/159/5554333328016.png)

![](https://c.mql5.com/18/159/3556519092821.png)

**Colour example:**

![](https://c.mql5.com/18/159/3409024469004.png)

![](https://c.mql5.com/18/159/1475666520351.png)

Let me know if you find any bugs, optimisation ideas, or if you find it useful. Have a wonderful day!
