# Exp_X2MA_Digit_DM_361

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2017-01-19T16:45Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/16681
- **Fichiers** : `exp_x2ma_digit_dm_361.mq5`, `SmoothAlgorithms.mqh`, `TradeAlgorithms.mqh`, `ColorDM_361.mq5`, `ColorDM_361_HTF.mq5`, `ColorX2MA_Digit.mq5`, `ColorX2MA_Digit_HTF.mq5`

> Exp_X2MA_Digit_DM_361 trend-following trading system is based on ColorX2MA_Digit and ColorDM_361 indicator signals.

## Description

Exp\_X2MA\_Digit\_DM\_361 trend-following trading system is based on [ColorX2MA\_Digit](/en/code/15696) and [ColorDM\_361](/en/code/1897) indicator signals. ColorX2MA\_Digit indicator is used to define the main slow trend direction, while ColorDM\_361 indicator allows us to define an entry point when a fast trend direction is changing. An entry signal is generated at a bar closure if the following two conditions are met:

1. Fast and slow trend signals coincide;
2. Fast trend has changed its direction.

**EA inputs:**

//+-------------------------------------------------+  
 //| Input parameters of the EA indicator            |  
 //+-------------------------------------------------+  
 input string Trade="Trade management"; //+============== TRADE MANAGEMENT ==============+   
 input double MM=0.1; //Share of a deposit in a deal  
 input MarginMode MMMode=LOT; //lot value detection method  
 input uint StopLoss\_=1000; //stop loss in points  
 input uint TakeProfit\_=2000; //take profit in points  
 input string MustTrade="Trading permissions"; //+============== TRADING PERMISSIONS ==============+   
 input int Deviation\_=10; //max price deviation in points  
 input bool BuyPosOpen=true; //Permission to enter a long position  
 input bool SellPosOpen=true; //Permission to enter a short position  
 //+-------------------------------------------------+  
 //| Input parameters of the filter indicator        |  
 //+-------------------------------------------------+  
 input string Filter="SLOW TREND PARAMETERS"; //+============== TREND PARAMETERS ==============+   
 input ENUM\_TIMEFRAMES TimeFrame=PERIOD\_H4; //1 Chart period for a trend  
 input Smooth\_Method MA\_Method1=MODE\_SMA\_; //first smoothing averaging method   
 input int Length1=12; //First smoothing depth   
 input int Phase1=15; //First smoothing parameter,  
 //for JJMA, it varies within the range -100 ... +100 and influences on the quality of the transient period;  
 // For VIDIA, it is a CMO period, for AMA, it is a slow moving average period  
 input Smooth\_Method MA\_Method2=MODE\_JJMA; //second smoothing averaging method   
 input int Length2= 5; //Second smoothing depth   
 input int Phase2=15; //second smoothing parameter,  
 //for JJMA, it varies within the range -100 ... +100 and influences on the quality of the transient period;  
 // For VIDIA, it is a CMO period, for AMA, it is a slow moving average period  
 input Applied\_price\_ IPC=PRICE\_CLOSE\_;//Price constant  
 input uint Digit=2; //number of digits to round to  
 input uint SignalBar=1; //bar index for getting an entry signal  
 input bool BuyPosClose=true; //Permission to exit long positions by trend  
 input bool SellPosClose=true; //Permission to exit short positions by trend  
 //+-------------------------------------------------+  
 //| Input parameters of the entry indicator         |  
 //+-------------------------------------------------+  
 input string Input="ENTRY PARAMETERS"; //+=============== ENTRY PARAMETERS ===============+   
 input ENUM\_TIMEFRAMES TimeFrame\_=PERIOD\_M30; //2 Chart period for an entry   
 input Applied\_price\_ IPC\_=PRICE\_CLOSE\_; //price constant  
 input uint SignalBar\_=1;//bar index for getting an entry signal  
 input bool BuyPosClose\_=false; //Permission to exit long positions by signal  
 input bool SellPosClose\_=false; //Permission to exit short positions by signal  
 //+-------------------------------------------------+  
 int TimeShiftSec,TimeShiftSec\_;  
 //---- Declaration of integer variables for the indicator handles  
 int InpInd\_Handle,InpInd\_Handle\_;  
 //---- declaration of the integer variables for the start of data calculation  
 int min\_rates\_total,min\_rates\_total\_;

String variables containing text in the inputs code are included only for better visual display of the EA inputs window.

ColorDM\_361\_HTF and ColorX2MA\_Digit\_HTF indicators in the EA are included only for more convenient trend visualization in the strategy tester. They are not used in other operation modes.

Place ColorX2MA\_Digit.ex5, ColorX2MA\_Digit\_HTF.ex5, ColorDM\_361.ex5 and ColorDM\_361\_HTF.ex5 compiled files to the <terminal\_data\_folder>\MQL5\Indicators for the generated EA correct operation.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **together with position opening**. You can download more variants of the library at the following link: [Trade Algorithms](/en/code/1578).

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. Examples of trades on the chart](https://c.mql5.com/18/278/xTesterGraph__2.png "Fig. 1. Examples of trades on the chart")

Fig. 1. Examples of trades on the chart

Test results for 2015 on GBPUSD, slow trend on H4, entry by fast trend on M30:

![Fig. 2. Testing results chart](https://c.mql5.com/18/278/bTesterGraphReport__1.png "Fig. 2. Testing results chart")

Fig. 2. Testing results chart
