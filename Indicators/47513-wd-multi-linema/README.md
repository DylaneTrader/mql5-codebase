# wd.Multi_LineMA

- **Catégorie** : Indicators
- **Auteur** : [Widy Prasetyo](https://www.mql5.com/en/users/widhie75)
- **Publié** : 2023-12-05T05:12Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/47513
- **Fichiers** : `wd_Multi_LineMA.mq5`

> The MT5 custom indicator, named "wd.Multi_LineMA.mq5," is designed to offer traders valuable insights into Moving Average values from a higher timeframe (MTF Multi TimeFrame). It encompasses additional visual features for in-depth analysis, such as the ability to view trails for a specified number of bars and a dynamic MA horizontal price line.

## Description

The MT5 custom indicator, named "wd.Multi\_LineMA.mq5," is designed to offer traders valuable insights into Moving Average values from a higher timeframe (MTF Multi TimeFrame). It encompasses additional visual features for in-depth analysis, such as the ability to view trails for a specified number of bars and a dynamic MA horizontal price line.

![](https://c.mql5.com/18/298/wd_Multi_LineMA__1.jpg)

**Here's how the indicator works:**   
  
MTF Multi-Timeframe Moving Average:  
The indicator computes a Moving Average based on user-defined parameters like period, method, and applied price. If the current timeframe is lower than the specified higher timeframe, it retrieves Moving Average values from the higher timeframe, displaying them on the current chart. Conversely, if the current timeframe is higher than the specified one, it refrains from displaying lower timeframe Moving Average values, opting to show a limited lowerTF plot or hide lowerTF values on the current chart.  
  
Moving Average Trail:  
Featuring a Moving Average trail, the indicator allows users to adjust the trail length for a specific number of bars by changing the value in the properties.  
  
Horizontal Price Line:  
The indicator incorporates a Horizontal Price Line that dynamically moves based on the last value of the Moving Average. This line corresponds to the Moving Average, created at the current bid price level, and updates in real-time with each tick as the Moving Average value changes.  
  
The MTF Multi-Timeframe Moving Average is calculated based on real-time values. For example, on Gold at H4, Date 28 Nov 2023, Time: 04:00, using the 'Custom Moving Average' (MetaTrader 5 built-in indicator), it shows a value of 2013.991. Similarly, using 'wd.Multi\_LineMA,' it reflects an identical value of 2013.991, even when the current chart period is different.

![](https://c.mql5.com/18/298/MTF_Comparation__1.jpg)

The Moving Average Trail proves useful for observing historical movement without cluttering the chart with lines. The Horizontal Price Line facilitates price visibility and aids users in determining support and resistance lines. It serves as a reference point to visualize the current level of the Moving Average on the chart.

![](https://c.mql5.com/18/298/MA_Horizontal_Price_Line__1.gif)

Overall, the indicator efficiently configures necessary parameters, initializes the Multi-Timeframe Moving Average, consistently updates the Horizontal Price Line, and manages the display of MA trails based on the relationship between timeframes. Its most significant advantage lies in enabling users to quickly and effectively identify resistance-support lines based on MA in seconds.
