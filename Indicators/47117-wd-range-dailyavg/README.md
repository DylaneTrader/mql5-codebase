# wd.Range_DailyAvg

- **Catégorie** : Indicators
- **Auteur** : [Widy Prasetyo](https://www.mql5.com/en/users/widhie75)
- **Publié** : 2023-11-06T06:50Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/47117
- **Fichiers** : `wd_Range_DailyAvg.mq5`

> This indicator helps user estimate the potential price movement for the current day, based on 20 days historical data and market trends.

## Description

This MT5 custom indicator, called "wd.Range\_DailyAvg.mq5".   
Basic idea is based on MT4 indicator 'TSR\_Ranges.mq4' by Ogeimais.  
   
It is designed to calculate the 'Average Daily Range' (ADR) based on 20 days of historical upper and lower price data.   
The primary purpose of this indicator is to estimate today's price movements and to help traders identify today potential profit opportunities based on historical price ranges.  
 ![](https://c.mql5.com/18/298/wd_Range_DailyAvg_v2_23_ton_Chart9__1.jpg)

**Here's how the indicator works:**  
  
    Input Parameters:  
        Display Average Range Information:   
        This input parameter controls whether to display the Average Range Information on the upper left chart.  
  
        Today's price zone color :   
        The color of the rectangle that represents the estimated price zone for the day.  
        User also can choose the border style and it's width.  
  
        Estimated today prize zone:   
        This allows user to choose the anchor for the estimated price zone.   
        User can select either 'Room\_up' or 'Room\_down' based on the market trend.

![](https://c.mql5.com/18/298/wd_Range_DailyAvg_v2_23_uInputs_Tabo__1.jpg)

Number inside the rectangle shows the Average Daily Range (ADR). ADR is calculated based on the range of the previous day, averages for 2-day, 5-day, 10-day, and 20-day periods.  
Make sure to check the 'Show object description' option in MT5 Chart Properties.

![](https://c.mql5.com/18/298/Chart_Properties__1.jpg)

If user believes that today's trend is upward and wants to estimate how many pips the price movement might take, user can set the 'Estimated today prize zone' to 'Room\_up.' In this case, the rectangle will determine today's lowest price and set the highest price based on the ADR.  
  
  
Overall, this indicator helps user estimate the potential price movement for the current day based on 20 days historical data and market trends.   
Depending on the selected anchor (Room\_up or Room\_down), it showing potential profit-taking or buying/selling price levels.   
The indicator provides a visual representation of the estimated price zone as a colored rectangle on the chart, making it easier for users to make trading decisions.  
  
  
Version history:  
----------------  
v2.23    : initial release
