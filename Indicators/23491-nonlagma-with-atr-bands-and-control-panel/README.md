# NonLagMA with ATR Bands and Control Panel

- **Catégorie** : Indicators
- **Auteur** : ?
- **Publié** : 2018-12-06T03:15Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23491
- **Fichiers** : `nonLagMA_LB.mq5`

> This is a re-write of the nonLagMA found elsewhere and includes several uncommonly shown coding options, including a simple control dashboard.

## Description

The control dashboard has features as shown:

* Click "Trend Bar" to turn the indicator on or off.
* Drag and Drop "Non-Lag-MA" to reposition the information display.
* Clicking "Top Band" will display the 'alfa' array and weight variable of the nonLagMA.  This nothing but a curiosity display.
* Clicking anyplace on the chart selects the bar at that chart time to have its indicator values displayed.

![Control Panel](https://c.mql5.com/18/290/NonLagMA_control_Panel__1.png "Control Panel")

An option for defining the indicator buffers (and plots) is to separate the data from the code and feed the data for each buffer to a single code block.  Along with the data arrays, an enum is defined to access the arrays with a human readable index to the proper array entry.

![Buffer Definitions Data](https://c.mql5.com/18/291/Buffer_Data.png "Buffer Definitions Data")

This data is then provided by a for  loop that accesses the arrays and provides the data to the Index setting functions - each of which only have to be entered once:

* for(IndicatorBufferIdx idx=0; idx<k\_end\_indi\_idx; idx++){  // process each buffer using the buffer index enumeration

Likewise, a structure is used to define an array of buffers that can be accessed using the same "IndicatorBufferIdx" enum values throughout the program:

> struct IndiStruct  
>  {  
>    double m\_indi\_buff[];  
>  } indi\_array[k\_end\_indi\_idx];  // create an indicator buffer for the number of defined indicator buffers

like this: indi\_array[k\_ATR\_up\_idx].m\_indi\_buff[shift];

Two classes are defined and used:

1. class AlfaClass performs all the calculations for the nonLagMA values, with the alfa array values and weight value calculated only when the constructor is run.  Making multiple AlfaClass instances with differend period's passed to the constructor would readily support an indicator with multiple moving averages displayed.
2. class InformationDisplayPanel implements all of the functions needed to display the information panel as well as the information panel's interactions with OnChartEvent processing.  It also uses an enumeration to access the data for the panel objects with human readable text in the code.![Information Panel Label Object Data](https://c.mql5.com/18/291/Information_Panel_label_object_data.png "Information Panel Label Object Data")

The OnChartEvent function processes three different events,   

* CHARTEVENT\_CLICK to select a time (chart bar) for indicator data display.
* CHARTEVENT\_OBJECT\_CLICK to detect object clicks and enable turning the indicator on and off.
* CHARTEVENT\_OBJECT\_DRAG to enable moving the information panel.

OnCalculate includes 6 function calls, each of which returns false if there is a failure in its processing and terminates the OnCalcualte function by returning the number of bars that have been previously successfully processed (the value in the static integer last\_prev\_calculated):

* SetCalcuateLimits sets the oldest bar that the indicator should process (starting\_bar), as well as setting the number of bars to get data from the terminal from (in to\_copy).  I moved the call for setting the terminal data handles function (HandlesSet) from the usual OnInit location, to be called from inside of SetCalculateLimits on it's first run to implement automatic re-tries if there were to be an error getting the handles.
* TerminalCalculationsAreComplete checks if the terminal has finished calcualting iMA and iATR data.  On startup, this function almost always returns an error, and the terminal automatically re-runs OnCalculate with a success on the 2nd try.  Check the Experts tab on the terminal for indicator error logs like this:

+ "TerminalCalculationsAreComplete: Not all data of teh MA\_handle is calculated (-1 bars calculated out of 66109). Error: 4806, Requested data not found, 1 times."

* PerformBufferCopies retrieves terminal data ( moving average and atr) for the indicator to use.

+ the moving average from the terminal is a single bar moving average - its only purpose is to get the ENUM\_APPLIED\_PRICE value for each bar, PRICE\_CLOSE by default.  The actual moving average is calculated by the indicator (default is 30 bars).

* RunTheIndicator performs the indicator calculations and subsequent display.  RunTheIndicator is also called from the OnChartEvent function when the indicator is turned off and back on to re-display the indicator.
* ShowBarStatistics - finally, the indicator's information panel is displayed.

I have an MQL4 'twin' to this program that can be used to do a side-by-side comparison of the code blocks and functions that I'd be happy to provide to any one curious to see it.
