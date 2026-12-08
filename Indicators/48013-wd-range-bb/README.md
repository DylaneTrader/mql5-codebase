# wd.Range_BB

- **Catégorie** : Indicators
- **Auteur** : [Widy Prasetyo](https://www.mql5.com/en/users/widhie75)
- **Publié** : 2024-01-27T14:48Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/48013
- **Fichiers** : `wd_Multi_SubWindow.mq5`, `wd_Range_BB.mq5`

> Provides Bollinger Bands with calculating the range bandwidth as the difference in pips between the upper and lower Bands. Bollinger Bands appearance and behavior can be tailored by adjusting period, shift, deviation, and applied price, along with color and line style. The 'range/bandwidth information' label can be placed in the specified Sub-Window, allow to customize label positions. Overall, this indicator aids traders in visualizing market flexibility and volatility based on Bollinger Bands width.

## Description

The MT5 custom indicator, named 'wd.Range\_BB,' is designed to display Bollinger Bands with customized colors and line styles on the chart and calculate the range bandwidth. The range bandwidth is the difference in pips between the upper and lower Bollinger Bands.

![](https://c.mql5.com/18/298/wd_Range_BB_v2_24_qon_Chartf__1.jpg)

**Here's how the indicator works:**

Bollinger Bands Settings:

These parameters allow users to customize the appearance and behavior of the Bollinger Bands. User can adjust the period, shift, deviation, and applied price for the Bollinger Bands, as well as the visual aspects such as color and line style.

 

Place the 'range/bandwidth information' label in the specified Sub-Window:

The Sub-Window input parameter specifies the sub-window number where the labels need to be placed.

UpperBB-LowerBB distance information can be placed in the main chart or sub-window. User can also adjust label distances (X and Y-Position).

To place labels in the main chart, simply input '0' in the 'Sub-Window placement' properties.

To place them in a Sub-Window below, input ‘1 or 2 or 3, etc’. User need to attach indicator “wd.Multi\_SubWindow”*{wd.Multi\_SubWindow.mq5 attached}*.

 

![](https://c.mql5.com/18/298/wd_Range_BB_v2_24_hChart_Propertiesf__1.jpg)

Overall, the 'wd.Range\_BB' indicator displays the range bandwidth in a label, and the Bollinger Bands are plotted on the main chart. This indicator can help users visualize the flexibility and volatility of the market based on the width of the Bollinger Bands.
