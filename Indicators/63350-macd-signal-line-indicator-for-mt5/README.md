# MACD Signal Line indicator for MT5

- **Catégorie** : Indicators
- **Auteur** : [Ryan L Johnson](https://www.mql5.com/en/users/rjo)
- **Publié** : 2025-09-03T18:52Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/63350
- **Fichiers** : `MACD_Signal_Line.mq5`, `MACD_Signal_Line_color.mq5`

> A stripped-down and colorized (signal line only) version of Metaquotes' MACD indicator from the MT5==>Indicators==>Examples folder.

## Description

The signal line of the MACD (Moving Average Convergence/Divergence) indicator is often used as a momentum filter in auto trading algorithms.

* Enable buy logic only when the signal line is above the 0 level **and** the last "bar" of the signal line closes higher than the previous "bar" of the signal line (this inherently includes upward level crossovers).
* Enable sell logic only when the signal line is below the 0 level **and** the last "bar" of the signal line closes lower than the previous "bar" of the signal line (this inherently includes downward level crossovers).

[![XAUUSDM20](https://c.mql5.com/18/167/XAUUSDM20__1.png "XAUUSDM20")](https://c.mql5.com/18/167/XAUUSDM20.png "https://c.mql5.com/18/167/XAUUSDM20.png")

MACD\_Signal\_Line\_color automatically detects when the conditions (above) are true, and colors the line green to filter-in longs, and red to filter-in shorts:

[![XAUUSDM20b](https://c.mql5.com/18/181/XAUUSDM20b__1.png "XAUUSDM20b")](https://c.mql5.com/18/181/XAUUSDM20b.png "https://c.mql5.com/18/181/XAUUSDM20b.png")
