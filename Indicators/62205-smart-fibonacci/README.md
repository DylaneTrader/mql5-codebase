# Smart Fibonacci

- **Catégorie** : Indicators
- **Auteur** : [Duy Van Nguy](https://www.mql5.com/en/users/wazatrader)
- **Publié** : 2025-08-03T07:31Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/62205
- **Fichiers** : `Smart_Fibonacci.mq5`

> Automatic Fibonacci retracement indicator that intelligently detects market waves and draws Fibonacci levels without manual intervention.

## Description

## Key Features

* **Automatic Wave Detection**: Identifies significant price swings and draws Fibonacci levels automatically
* **23 Fibonacci Levels**: Including retracement (0%, 23.6%, 38.2%, 50%, 61.8%, 76.4%, 88.6%, 100%), extension (127.2%, 138.2%, 161.8%, 200%, 261.8%), and negative levels
* **Multiple Retracements**: Display up to 4 different Fibonacci retracements simultaneously with custom colors
* **Pattern Recognition**: Detects 4 market patterns (uptrend/downtrend continuation, recent upswing/downswing)
* **Body-to-Body Mode**: Special mode for JPY pairs for precise candle body measurements
* **Customizable Display**: Adjustable colors, labels, fonts, and line styles

## Main Parameters

* SF\_ScanBars : Bars to scan for wave analysis (default: 200)
* SF\_RetracementCount : Number of retracements to display (1-4)
* WaveDetectionDepth : Wave detection sensitivity (default: 5)
* WaveDeviationPips : Minimum price movement (default: 3)
* SF\_ShowLabels : Display level labels with prices  
    
   [![](https://c.mql5.com/18/170/5140368561995__1.png)](https://c.mql5.com/18/170/5140368561995.png "https://c.mql5.com/18/170/5140368561995.png")

## Usage

The indicator automatically analyzes price action, detects wave patterns, and draws Fibonacci levels. Works on all timeframes and symbols. Best results on H1 and higher timeframes.

## Compatibility

MT5 Platform | All pairs | All timeframes
