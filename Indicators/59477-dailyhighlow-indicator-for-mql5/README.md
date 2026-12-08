# DailyHighLow Indicator for MQL5

- **Catégorie** : Indicators
- **Auteur** : [Duy Van Nguy](https://www.mql5.com/en/users/wazatrader)
- **Publié** : 2025-05-17T03:08Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/59477
- **Fichiers** : `DailyHighLow_Indicator.mq5`

> The DailyHighLow indicator is a versatile tool designed for MetaTrader 5 (MQL5) to display high and low price levels on a chart based on a specified timeframe. This indicator is particularly useful for traders who rely on key price levels for decision-making, offering flexibility through customizable timeframes and price calculation methods.

## Description

## Features and Functionality

The indicator plots two lines on the chart: one for the high price and one for the low price, calculated based on user-defined inputs. Its key features include:

* **Customizable Timeframe**: Users can select a timeframe (e.g., daily, hourly) using the TimeFrame input, with a default of PERIOD\_D1 (daily). The indicator ensures the selected timeframe is not smaller than the chart's current timeframe to maintain data accuracy.
* **Price Calculation Options**: The Price input allows users to choose between three modes:

  + **Low/High (DHL\_LOWHIGH)**: Plots the highest and lowest prices of the specified timeframe.
  + **Open/Close (DHL\_OPENCLOSE)**: Plots the maximum of open/close prices and the minimum of open/close prices.
  + **Close/Close (DHL\_CLOSECLOSE)**: Plots the highest and lowest closing prices.
* **Previous Period Option**: The Previous input (default: true) allows users to display the high/low of the previous period, aiding in historical analysis.
* **Visual Customization**: The indicator uses solid silver lines for both high and low plots, with a width of 1, ensuring clear visibility without cluttering the chart.

## How It Works

The indicator operates by initializing two buffers (HighBuffer and LowBuffer) to store and display the high and low price levels. During initialization (OnInit), it sets these buffers and validates the timeframe. The core logic resides in the OnCalculate function, which processes price data for each bar:

1. **Data Preparation**: Arrays for time, open, close, high, and low prices are set as series for reverse indexing.
2. **Timeframe Alignment**: The indicator calculates bar shifts using iBarShift to align data with the selected timeframe.
3. **Price Calculation**:

   * For DHL\_LOWHIGH, it directly fetches the high and low prices using iHigh and iLow.
   * For DHL\_OPENCLOSE and DHL\_CLOSECLOSE, it identifies the highest/lowest open or close prices within the timeframe using iHighest and iLowest.
4. **Previous Period Handling**: If Previous is enabled, calculations shift to the prior period, providing historical context.
5. **Optimization**: The indicator limits calculations to new or updated bars (limit) to ensure efficiency and avoid redundant processing.

## Practical Applications

The **DailyHighLow** indicator is ideal for traders employing strategies based on key price levels, such as:

* **Support and Resistance**: Identifying daily or custom timeframe high/low levels for breakout or reversal strategies.
* **Trend Analysis**: Comparing current price action against previous highs/lows to gauge market direction.
* **Risk Management**: Setting stop-loss or take-profit levels based on significant price points.

[![](https://c.mql5.com/18/162/Afnh_chugp_Maan_hiinh_2025-05-17_lulc_10.04.36.png)](https://c.mql5.com/18/162/A4nh_chucp_Mahn_hi3nh_2025-05-17_lupc_10.04.36.png "https://c.mql5.com/18/162/A4nh_chucp_Mahn_hi3nh_2025-05-17_lupc_10.04.36.png")

## Usage Instructions

1. **Installation**: Add the indicator to your MetaTrader 5 platform by copying the code to the MQL5/Indicators folder and compiling it.
2. **Configuration**:

   * Set the desired TimeFrame (e.g., PERIOD\_D1 for daily levels).
   * Choose a Price mode (DHL\_LOWHIGH, DHL\_OPENCLOSE, or DHL\_CLOSECLOSE) based on your strategy.
   * Enable or disable the Previous option to toggle between current and previous period data.
3. **Chart Application**: Attach the indicator to any chart. It will display two silver lines representing the high and low levels.

[![](https://c.mql5.com/18/162/A0nh_chuzp_Maxn_hi5nh_2025-05-17_luic_10.02.29.png)](https://c.mql5.com/18/162/A6nh_chuup_Macn_hienh_2025-05-17_luhc_10.02.29.png "https://c.mql5.com/18/162/A6nh_chuup_Macn_hienh_2025-05-17_luhc_10.02.29.png")

## Conclusion

The **DailyHighLow** indicator is a simple yet powerful tool for MQL5 traders, offering flexibility in timeframe and price calculation methods. Its lightweight design and efficient processing make it suitable for both novice and experienced traders looking to enhance their technical analysis.

## Feedback

If you have suggestions or encounter issues, please leave a comment on the MQL5 CodeBase page or [contact me](/en/users/wazatrader) through the MQL5 community. Your feedback is valuable for improving this tool!  
  
  
Contact me: [MQL5 Link](/en/users/wazatrader)
