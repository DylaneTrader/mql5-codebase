# RSI Custom Smoothing

- **Catégorie** : Indicators
- **Auteur** : [Vladimir Karputov](https://www.mql5.com/en/users/barabashkakvn)
- **Publié** : 2019-01-02T14:31Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23156
- **Fichiers** : `RSI_Custom_Smoothing.mq5`

> The iRSI (Relative Strength Index, RSI) indicator features new settings allowing users to manage the display of levels and main level color and width from an Expert Advisor. Smoothing has been added.

## Description

The following settings are now available as input parameters:

* color of the indicator main line
* width of the indicator main line
* values of the two indicator levels

![RSI Custom Smoothing](https://c.mql5.com/18/290/2018-11-09_13h21_57__1.png "RSI Custom Smoothing")

What is the purpose of the above updates: now, indicator levels and colors can be managed from within the Expert Advisor. This feature is especially useful during visual testing. For example, non-standard levels are set in the EA: 35 and 75. When using the RSI Custom Smoothing in the visual testing mode, the levels of 35 and 75 will be displayed on the chart.

Indicator buffer smoothing has been added. Smoothing is performed though a Simple averaging method with the period of 6.

An example of creating an indicator handle in the EA:

```
//--- create handle of the indicator iRSI
   handle_iCustom=iCustom(m_symbol.Name(),Period(),"RSI Custom Smoothing",Inp_RSI_Period,
                          Inp_RSI_Color,Inp_RSI_Width,Inp_RSI_Level1,Inp_RSI_Level2);
//--- if the handle is not created 
   if(handle_iCustom==INVALID_HANDLE)
     {
      //--- tell about the failure and output the error code 
      PrintFormat("Failed to create handle of the iRSI indicator for the symbol %s/%s, error code %d",
                  m_symbol.Name(),
                  EnumToString(Period()),
                  GetLastError());
      //--- the indicator is stopped early 
      return(INIT_FAILED);
     }
```
