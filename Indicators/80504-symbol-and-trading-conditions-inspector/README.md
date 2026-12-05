# Symbol and Trading Conditions Inspector

- **Catégorie** : Indicators
- **Auteur** : [Luke John Smith](https://www.mql5.com/en/users/market-)
- **Publié** : 2026-12-04T15:09Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/80504
- **Fichiers** : `MQLXpert_Symbol_Trading_Conditions_Inspector.mq5`

> Displays live symbol specifications, broker trading conditions, account information, spread, trading permissions, session status and margin properties directly on the MT5 chart.

## Description

The Symbol and Trading Conditions Inspector is an MQL5 chart indicator designed to display important symbol, broker and account information in one compact dashboard.

It can be used by traders and MQL5 developers to quickly inspect the current trading conditions of any symbol without manually searching through the symbol specification window.

The dashboard displays:

• Symbol, broker and server  
• Account type and leverage  
• Bid and Ask prices  
• Current spread in points  
• Digits and point size  
• Tick size and tick value  
• Contract size  
• Minimum and maximum volume  
• Volume step  
• Stops level and freeze level  
• Symbol trade mode  
• Current trading session status  
• Whether trading is currently allowed  
• Margin calculation mode  
• Margin currency  
• Initial margin  
• Maintenance margin

The indicator automatically refreshes the displayed information using a timer.

Input parameters:

• RefreshSeconds - controls how often the dashboard is refreshed  
• SpreadWarningPoints - changes the spread display colour when the configured threshold is reached  
• ShowDashboard - enables or disables the dashboard  
• KeepDashboardOnTop - keeps the information panel visible above chart objects  
• DashboardX - horizontal dashboard position  
• DashboardY - vertical dashboard position

The indicator does not place, modify or close trades and can be used on any symbol or timeframe supported by the broker.

Some properties, including initial and maintenance margin, are supplied directly by the broker and may display zero when the broker uses dynamic margin calculation instead of fixed symbol values.

![](https://c.mql5.com/18/563/Symbol_Trading_Conditions_Inspector_EURUSD_750.png)

![](https://c.mql5.com/18/563/Symbol_Trading_Conditions_Inspector_XAUUSD_750.png)

![](https://c.mql5.com/18/563/Symbol_Trading_Conditions_Inspector_US30_750.png)
