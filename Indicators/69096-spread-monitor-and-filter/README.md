# Spread Monitor and Filter

- **Catégorie** : Indicators
- **Auteur** : ?
- **Publié** : 2026-02-22T19:02Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/69096
- **Fichiers** : `SpreadMonitor.mqh`, `SpreadMonitorDemo.mq5`

> This library provides real-time spread monitoring and statistical diagnostics for MetaTrader 5 symbols. It tracks spread evolution using a lightweight circular buffer and computes running metrics such as average, minimum, maximum, and standard deviation. The library classifies current spread conditions into informational states (low, normal, high, extreme) and offers helper methods to query spread behavior and stability. Optional notifications can be enabled to signal unfavorable market conditions. The library is purely analytical: it does not place trades, manage orders, or modify account state, and is intended to be used as a supporting tool inside Expert Advisors or indicators.

## Description

![](https://c.mql5.com/18/177/SpreadMonitorDemo_Screenshot.png)//+------------------------------------------------------------------+

//|                                            SpreadMonitorDemo.mq5 |

//|                                        Copyright 2026, Algosphere |

//|                                      https://algosphere-quant.com |

//+------------------------------------------------------------------+

#property copyright "Copyright 2026, Algosphere"

#property link      "https://algosphere-quant.com"

#property version   "1.00"

#property description "Demo indicator for SpreadMonitor Library"

#property description "Displays real-time spread statistics and alerts"

#property indicator\_chart\_window

#property indicator\_buffers 1

#property indicator\_plots   0

//+------------------------------------------------------------------+

//| Includes                                                         |

//+------------------------------------------------------------------+

#include "SpreadMonitor.mqh"

//+------------------------------------------------------------------+

//| Input parameters                                                 |

//+------------------------------------------------------------------+

input group              "=== Display Settings ==="

input int                InpPanelX=10;              // Panel X Position

input int                InpPanelY=30;              // Panel Y Position

input color              InpBackgroundColor=C'32,32,32';  // Background Color

input color              InpTextColor=clrWhite;    // Text Color

input group              "=== Spread Thresholds (Pips) ==="

input double             InpLowThreshold=1.0;      // Low Spread Threshold

input double             InpNormalThreshold=2.0;   // Normal Spread Threshold

input double             InpHighThreshold=5.0;     // High Spread Threshold

input group              "=== Filter Settings ==="

input double             InpMaxSpread=3.0;         // Maximum Acceptable Spread

input int                InpHistorySize=500;       // History Size (samples)

input group              "=== Alert Settings ==="

input bool               InpAlertOnHigh=true;      // Alert on High Spread

input bool               InpAlertOnExtreme=true;   // Alert on Extreme Spread

//+------------------------------------------------------------------+

//| Defines                                                          |

//+------------------------------------------------------------------+

#define PREFIX           "SPM\_"

#define PANEL\_WIDTH      200

#define PANEL\_HEIGHT     230

#define ROW\_SPACING      18

//+------------------------------------------------------------------+

//| Global variables                                                 |

//+------------------------------------------------------------------+

CSpreadMonitor           g\_spread\_monitor;

double                   g\_spread\_buffer[];

ENUM\_SPREAD\_CONDITION    g\_last\_condition=SPREAD\_LOW;

datetime                 g\_last\_alert\_time=0;

//+------------------------------------------------------------------+

//| Custom indicator initialization function                         |

//+------------------------------------------------------------------+

int OnInit()

{

//--- Initialize spread monitor

if(!g\_spread\_monitor.Init(\_Symbol,InpHistorySize,

InpLowThreshold,InpNormalThreshold,InpHighThreshold))

{

Print("Error: Failed to initialize SpreadMonitor");

return(INIT\_FAILED);

}

//--- Set indicator buffer (not plotted, just for data storage)

SetIndexBuffer(0,g\_spread\_buffer,INDICATOR\_CALCULATIONS);

//--- Create panel

CreatePanel();

//--- Initial update

g\_spread\_monitor.Update();

UpdatePanel();

//--- Set timer for frequent updates

EventSetMillisecondTimer(250);

return(INIT\_SUCCEEDED);

}

//+------------------------------------------------------------------+

//| Custom indicator deinitialization function                       |

//+------------------------------------------------------------------+

void OnDeinit(const int reason)

{

EventKillTimer();

ObjectsDeleteAll(0,PREFIX);

}

//+------------------------------------------------------------------+

//| Timer function - updates spread display                          |

//+------------------------------------------------------------------+

void OnTimer()

{

//--- Record spread sample

g\_spread\_monitor.Update();

//--- Update display

UpdatePanel();

//--- Check for alerts

CheckAlerts();

}

//+------------------------------------------------------------------+

//| Custom indicator iteration function                              |

//+------------------------------------------------------------------+

int OnCalculate(const int rates\_total,

const int prev\_calculated,

const datetime &time[],

const double &open[],

const double &high[],

const double &low[],

const double &close[],

const long &tick\_volume[],

const long &volume[],

const int &spread[])

{

//--- Store current spread

if(rates\_total>0)

g\_spread\_buffer[rates\_total-1]=g\_spread\_monitor.GetCurrentSpread();

return(rates\_total);

}

//+------------------------------------------------------------------+

//| Check and trigger alerts                                         |

//+------------------------------------------------------------------+

void CheckAlerts()

{

ENUM\_SPREAD\_CONDITION current\_condition=g\_spread\_monitor.GetSpreadCondition();

//--- Only alert on condition change to avoid spam

if(current\_condition==g\_last\_condition)

return;

//--- Check if enough time passed since last alert (30 seconds)

if(TimeCurrent()-g\_last\_alert\_time<30)

return;

//--- Alert on high spread

if(InpAlertOnHigh && current\_condition==SPREAD\_HIGH && g\_last\_condition<SPREAD\_HIGH)

{

Alert(\_Symbol," - HIGH SPREAD: ",DoubleToString(g\_spread\_monitor.GetCurrentSpread(),1)," pips");

g\_last\_alert\_time=TimeCurrent();

}

//--- Alert on extreme spread

if(InpAlertOnExtreme && current\_condition==SPREAD\_EXTREME && g\_last\_condition<SPREAD\_EXTREME)

{

Alert(\_Symbol," - EXTREME SPREAD: ",DoubleToString(g\_spread\_monitor.GetCurrentSpread(),1)," pips!");

g\_last\_alert\_time=TimeCurrent();

}

g\_last\_condition=current\_condition;

}

//+------------------------------------------------------------------+

//| Create information panel                                         |

//+------------------------------------------------------------------+

void CreatePanel()

{

int x=InpPanelX;

int y=InpPanelY;

//--- Background

CreateRectangleLabel(PREFIX+"Background",x,y,PANEL\_WIDTH,PANEL\_HEIGHT,

InpBackgroundColor,C'60,60,60');

//--- Title

CreateTextLabel(PREFIX+"Title",x+10,y+8,"SPREAD MONITOR",

InpTextColor,11,"Arial Bold");

//--- Symbol

CreateTextLabel(PREFIX+"Symbol",x+PANEL\_WIDTH-60,y+10,\_Symbol,

clrDodgerBlue,9,"Arial");

//--- Separator

CreateRectangleLabel(PREFIX+"Sep1",x+10,y+30,PANEL\_WIDTH-20,1,

clrDimGray,clrDimGray);

int row\_y=y+40;

//--- Current spread (large display)

CreateTextLabel(PREFIX+"LblCurrent",x+15,row\_y,"Current:",clrGray,9,"Arial");

CreateTextLabel(PREFIX+"ValCurrent",x+80,row\_y,"0.0",clrLime,14,"Arial Bold");

CreateTextLabel(PREFIX+"UnitCurrent",x+130,row\_y,"pips",clrGray,9,"Arial");

row\_y+=24;

//--- Condition

CreateTextLabel(PREFIX+"LblCondition",x+15,row\_y,"Status:",clrGray,9,"Arial");

CreateTextLabel(PREFIX+"ValCondition",x+80,row\_y,"LOW",clrLime,10,"Arial Bold");

row\_y+=ROW\_SPACING+5;

//--- Separator

CreateRectangleLabel(PREFIX+"Sep2",x+10,row\_y,PANEL\_WIDTH-20,1,

clrDimGray,clrDimGray);

row\_y+=10;

//--- Statistics section

CreateTextLabel(PREFIX+"LblStats",x+15,row\_y,"Statistics",clrWhite,9,"Arial Bold");

row\_y+=ROW\_SPACING;

CreateTextLabel(PREFIX+"LblAvg",x+15,row\_y,"Average:",clrGray,9,"Arial");

CreateTextLabel(PREFIX+"ValAvg",x+100,row\_y,"0.0 pips",InpTextColor,9,"Arial");

row\_y+=ROW\_SPACING;

CreateTextLabel(PREFIX+"LblMin",x+15,row\_y,"Minimum:",clrGray,9,"Arial");

CreateTextLabel(PREFIX+"ValMin",x+100,row\_y,"0.0 pips",clrLime,9,"Arial");

row\_y+=ROW\_SPACING;

CreateTextLabel(PREFIX+"LblMax",x+15,row\_y,"Maximum:",clrGray,9,"Arial");

CreateTextLabel(PREFIX+"ValMax",x+100,row\_y,"0.0 pips",clrOrange,9,"Arial");

row\_y+=ROW\_SPACING;

//--- Separator

CreateRectangleLabel(PREFIX+"Sep3",x+10,row\_y+5,PANEL\_WIDTH-20,1,

clrDimGray,clrDimGray);

row\_y+=15;

//--- Filter status

CreateTextLabel(PREFIX+"LblFilter",x+15,row\_y,"Trade Filter:",clrGray,9,"Arial");

CreateTextLabel(PREFIX+"ValFilter",x+100,row\_y,"ALLOW",clrLime,9,"Arial Bold");

row\_y+=ROW\_SPACING;

//--- Samples

CreateTextLabel(PREFIX+"LblSamples",x+15,row\_y,"Samples:",clrGray,9,"Arial");

CreateTextLabel(PREFIX+"ValSamples",x+100,row\_y,"0",clrGray,9,"Arial");

ChartRedraw();

}

//+------------------------------------------------------------------+

//| Update panel values                                              |

//+------------------------------------------------------------------+

void UpdatePanel()

{

//--- Get statistics

SSpreadStats stats=g\_spread\_monitor.GetStatistics();

//--- Update current spread

ObjectSetString(0,PREFIX+"ValCurrent",OBJPROP\_TEXT,

DoubleToString(stats.current,1));

ObjectSetInteger(0,PREFIX+"ValCurrent",OBJPROP\_COLOR,

g\_spread\_monitor.GetConditionColor(stats.condition));

//--- Update condition

ObjectSetString(0,PREFIX+"ValCondition",OBJPROP\_TEXT,

g\_spread\_monitor.GetConditionName(stats.condition));

ObjectSetInteger(0,PREFIX+"ValCondition",OBJPROP\_COLOR,

g\_spread\_monitor.GetConditionColor(stats.condition));

//--- Update statistics

ObjectSetString(0,PREFIX+"ValAvg",OBJPROP\_TEXT,

DoubleToString(stats.average,1)+" pips");

ObjectSetString(0,PREFIX+"ValMin",OBJPROP\_TEXT,

DoubleToString(stats.minimum,1)+" pips");

ObjectSetString(0,PREFIX+"ValMax",OBJPROP\_TEXT,

DoubleToString(stats.maximum,1)+" pips");

//--- Update filter status

bool acceptable=g\_spread\_monitor.IsSpreadAcceptable(InpMaxSpread);

ObjectSetString(0,PREFIX+"ValFilter",OBJPROP\_TEXT,

acceptable ? "ALLOW" : "BLOCK");

ObjectSetInteger(0,PREFIX+"ValFilter",OBJPROP\_COLOR,

acceptable ? clrLime : clrRed);

//--- Update samples count

ObjectSetString(0,PREFIX+"ValSamples",OBJPROP\_TEXT,

IntegerToString(stats.sample\_count));

ChartRedraw();

}

//+------------------------------------------------------------------+

//| Create text label                                                |

//+------------------------------------------------------------------+

void CreateTextLabel(const string name,

const int x,

const int y,

const string text,

const color clr,

const int font\_size,

const string font\_name)

{

if(ObjectFind(0,name)>=0)

ObjectDelete(0,name);

if(!ObjectCreate(0,name,OBJ\_LABEL,0,0,0))

return;

ObjectSetInteger(0,name,OBJPROP\_XDISTANCE,x);

ObjectSetInteger(0,name,OBJPROP\_YDISTANCE,y);

ObjectSetInteger(0,name,OBJPROP\_CORNER,CORNER\_LEFT\_UPPER);

ObjectSetString(0,name,OBJPROP\_TEXT,text);

ObjectSetInteger(0,name,OBJPROP\_COLOR,clr);

ObjectSetInteger(0,name,OBJPROP\_FONTSIZE,font\_size);

ObjectSetString(0,name,OBJPROP\_FONT,font\_name);

ObjectSetInteger(0,name,OBJPROP\_SELECTABLE,false);

ObjectSetInteger(0,name,OBJPROP\_HIDDEN,true);

}

//+------------------------------------------------------------------+

//| Create rectangle label                                           |

//+------------------------------------------------------------------+

void CreateRectangleLabel(const string name,

const int x,

const int y,

const int width,

const int height,

const color bg\_color,

const color border\_color)

{

if(ObjectFind(0,name)>=0)

ObjectDelete(0,name);

if(!ObjectCreate(0,name,OBJ\_RECTANGLE\_LABEL,0,0,0))

return;

ObjectSetInteger(0,name,OBJPROP\_XDISTANCE,x);

ObjectSetInteger(0,name,OBJPROP\_YDISTANCE,y);

ObjectSetInteger(0,name,OBJPROP\_XSIZE,width);

ObjectSetInteger(0,name,OBJPROP\_YSIZE,height);

ObjectSetInteger(0,name,OBJPROP\_CORNER,CORNER\_LEFT\_UPPER);

ObjectSetInteger(0,name,OBJPROP\_BGCOLOR,bg\_color);

ObjectSetInteger(0,name,OBJPROP\_BORDER\_COLOR,border\_color);

ObjectSetInteger(0,name,OBJPROP\_BORDER\_TYPE,BORDER\_FLAT);

ObjectSetInteger(0,name,OBJPROP\_SELECTABLE,false);

ObjectSetInteger(0,name,OBJPROP\_HIDDEN,true);

}

//+------------------------------------------------------------------+
