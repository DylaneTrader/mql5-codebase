# Hammer Indicator

- **Catégorie** : Indicators
- **Auteur** : [Rama Destrian Hartadi](https://www.mql5.com/en/users/vilraxq)
- **Publié** : 2024-10-31T01:49Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/53154
- **Fichiers** : `Hammer.mq5`

> The code above is a "Hammer" indicator that detects candlestick hammer formations (bullish and bearish) and inverted hammer formations (bullish and bearish) on a MetaTrader 5 chart. This indicator identifies price reversal patterns by calculating the size and ratio of the candlestick wicks based on adjustable parameters: MaxRatioShortWick, MinRatioLongWick, and MinCandleSize. When a pattern is detected, the indicator displays a colored arrow near the candles lowest or highest price according to the patterns direction. The code also includes functions to create and delete objects automatically when the indicator is initialized or stopped.

## Description

The Hammer Indicator identifies key candlestick formations, specifically green and red hammers as well as inverted hammers, on a MetaTrader 5 chart. It is designed to highlight potential reversal points in price by analyzing the candlestick structure on each bar. A hammer is generally characterized by a small body and a long lower wick, indicating potential buying pressure after a downtrend. The inverted hammer, in contrast, has a long upper wick and may suggest a possible reversal following an uptrend.

This indicator calculates the size and ratio of candlestick wicks and bodies to detect these patterns, using three main customizable parameters:

* **MaxRatioShortWick**: Sets the maximum ratio for the short wick relative to the full candlestick, filtering for patterns with minimal top wicks.
* **MinRatioLongWick**: Defines the minimum ratio for the long wick, ensuring that the detected patterns have significant wick lengths compared to the candlestick body.
* **MinCandleSize**: Specifies the minimum size of the candlestick required to qualify as a hammer or inverted hammer pattern.

Once a pattern is identified, the indicator will display an arrow in a designated color (green or red) on the chart, placed near the highest or lowest price of the candlestick, depending on the direction of the pattern. The functions within the code handle the creation and positioning of these graphical objects, as well as cleaning up the objects when the indicator is removed from the chart.

This indicator is suitable for traders looking to spot potential reversals, and its parameters can be tailored to suit different timeframes and market conditions. It is a versatile tool that can complement various trading strategies by providing early visual cues for potential price changes.

 [![Hammer Indicator](https://c.mql5.com/18/299/Cuplikan_layar_2024-10-31_074410__3.png "Hammer Indicator")](https://c.mql5.com/18/299/Cuplikan_layar_2024-10-31_074410__2.png "https://c.mql5.com/18/157/Cuplikan_layar_2024-10-31_074410.png")
