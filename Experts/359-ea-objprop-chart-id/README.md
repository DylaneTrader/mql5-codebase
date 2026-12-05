# EA_OBJPROP_CHART_ID

- **Catégorie** : Experts
- **Auteur** : [MetaQuotes](https://www.mql5.com/en/users/metaquotes)
- **Publié** : 2011-06-14T12:41Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/359
- **Fichiers** : `ea_objprop_chart_id.mq5`, `subwindow.mq5`

> This Expert Advisor is a demo of working with OBJ_CHART objects as conventional charts. You can set custom color settings, attach indicators etc.

## Description

Do you want to place a Chart objects ([OBJ\_CHART](/en/docs/constants/chartconstants/enum_chart_property#enum_chart_property_integer)) on the chart and use it as conventional chart? It's possible.

The only thing you need is the handle of OBJ\_CHART object. Using the [Chart Operations](/en/docs/chart_operations) you may add and delete indicators ([ChartIndicatorAdd()](/en/docs/chart_operations/chartindicatoradd) and [ChartIndicatorDelete()](/en/docs/chart_operations/chartindicatordelete)), set chart [Period, Symbol](/en/docs/chart_operations/chartsetsymbolperiod) etc.

![EA_OBJPROP_CHART_ID](https://c.mql5.com/18/188/OBJPROP_CHART_ID.png "EA_OBJPROP_CHART_ID")

The EA\_OBJPROP\_CHART\_ID Expert Advisor, does the following actions:

* Adds a [PriceChannel](/en/code/44) indicator, included in the standard package of the client terminal (located in **terminal\_data\_folder**\MQL5\Indicators\Examples);
* Creates a subwindow using Subwindow indicator (copy Subwindow.mq5 to **terminal\_data\_folder**\MQL5\Indicators);
* Creates an object (in the subwindow) of OBJ\_CHART type with chart symbol, but D1 and H4 [timeframes](/en/docs/constants/chartconstants/enum_timeframes);
* For each object of OBJ\_CHART type it adds a Price\_Channel indicator with default parameters and changes background color.

When delete from the chart, it deletes all the indicators created:

```
//+------------------------------------------------------------------+
//| Expert deinitialization function                                 |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
//--- delete objects
//  ObjectDelete(0,D1);
//  ObjectDelete(0,H4);
//--- delete subwindow
   ChartIndicatorDelete(0,subwindow_ID,"Subwindow");
//--- delete PriceChannel indicator from the main window
//--- its short name with default parameters is "Price Channel(22)"
   ChartIndicatorDelete(0,0,"Price Channel(22)");
  }
```
