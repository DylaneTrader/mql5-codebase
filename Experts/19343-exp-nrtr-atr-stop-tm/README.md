# Exp_NRTR_ATR_STOP_Tm

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2018-01-22T09:33Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/19343
- **Fichiers** : `Exp_NRTR_ATR_STOP_Tm.mq5`, `TradeAlgorithms.mqh`, `NRTR_ATR_STOP.mq5`

> A trading system based on the NRTR_ATR_STOP indicator signals with the possibility to set a strict trading time interval.

## Description

The Exp\_NRTR\_ATR\_STOP\_Tm Expert Advisor is based on the [NRTR\_ATR\_STOP](/en/code/7038 "NRTR_ATR_STOP - indicator for MetaTrader 5") indicator signals and provides the possibility to set a strict trading time interval.

A signal is formed at the close of a bar, if a large colored star has appeared.

It is possible to specify trading time in input parameters to trade in the specified time interval:

```
input bool   TimeTrade=true;      //Allow trading in the specified interval
input HOURS  StartH=ENUM_HOUR_0;  //Trading start (hours)
input MINUTS StartM=ENUM_MINUT_0; //Trading start (minutes)
input HOURS  EndH=ENUM_HOUR_23;   //Trading end (hours)
input MINUTS EndM=ENUM_MINUT_59;  //Trading end (minutes) 

```

Two variables (hours and minutes) are provided for the operation start time, and two similar variables for the end time.

Default settings enable the Expert Advisor to trade the whole trading session from 0:00, while all positions are closed at 23:59.

If the start time is later than the specified end time, the Expert Advisor will close positions the next day, at the specified time.

For a correct operation of the Expert Advisor, you should add the NRTR\_ATR\_STOP.ex5 compiled indicator file to <terminal\_data\_folder>\MQL5\Indicators.

Default input parameters of the Expert Advisor were used during the tests shown below. Stop Loss and Take Profit were not used during testing.

![Fig.1. Examples of deals on the chart](https://c.mql5.com/18/193/fTesterGraph__1.png "Fig.1. Examples of deals on the chart")

Fig.1. Examples of deals on the chart

Testing results for 2015 on EURJPY H1:

![Fig. 2. Testing results chart](https://c.mql5.com/18/193/kTesterGraphReport__3.png "Fig. 2. Testing results chart")

Fig. 2. Testing results chart
