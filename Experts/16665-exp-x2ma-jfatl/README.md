# Exp_X2MA_JFatl

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2017-01-19T16:42Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/16665
- **Fichiers** : `exp_x2ma_jfatl.mq5`, `SmoothAlgorithms.mqh`, `TradeAlgorithms.mqh`, `ColorJFatl.mq5`, `ColorJFatl_HTF.mq5`, `ColorX2MA.mq5`, `ColorX2MA_HTF.mq5`

> Exp_X2MA_JFatl trend-following trading system is based on ColorX2MA and ColorJFatl indicator signals.

## Description

Exp\_X2MA\_JFatl trend-following trading system is based on [ColorX2MA](/en/code/465) and [ColorJFatl](/en/code/430) indicator signals. ColorX2MA indicator is used to define the main slow trend direction, while ColorJFatl indicator allows us to define an entry point when a fast trend direction is changing. An entry signal is generated at a bar closure if the following two conditions are met:

1. Fast and slow trend signals coincide;
2. Fast trend has changed its direction.

**EA inputs:**

//+-------------------------------------------------+  
 //| Input parameters of the EA indicator            |  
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
 //| Input parameters of the filter indicator        |  
 //+-------------------------------------------------+  
 input string Filter="SLOW TREND PARAMETERS"; //+============== TREND PARAMETERS ==============+   
 input ENUM\_TIMEFRAMES TimeFrame=PERIOD\_H4; //1 Chart period for a trend  
 input Smooth\_Method MA\_Method1=MODE\_SMA\_; //first smoothing averaging method   
 input uint Length1=12; //first smoothing depth   
 input int Phase1=15; //first smoothing parameter,  
 //---- for JJMA within the range of -100 ... +100 it influences the quality of the transition process;  
 //---- For VIDIA it is a CMO period, for AMA it is a slow average period  
 input Smooth\_Method MA\_Method2=MODE\_JJMA; //second smoothing averaging method   
 input uint Length2=5; //second smoothing depth   
 input int Phase2=15; //second smoothing parameter,  
 //---- for JJMA within the range of -100 ... +100 it influences the quality of the transition process;  
 //---- For VIDIA it is a CMO period, for AMA it is a slow average period  
 input Applied\_price\_ IPC=PRICE\_CLOSE\_;//price constant  
 input uint SignalBar=1; //bar index for getting an entry signal  
 input bool BuyPosClose=true; //Permission to exit long positions by trend  
 input bool SellPosClose=true; //Permission to exit short positions by trend  
 //+-------------------------------------------------+  
 //| Input parameters of the entry indicator         |  
 //+-------------------------------------------------+  
 input string Input="ENTRY PARAMETERS"; //+=============== ENTRY PARAMETERS ===============+   
 input ENUM\_TIMEFRAMES TimeFrame\_=PERIOD\_M30; //2 Chart period for an entry   
 input uint iLength=5; // depth of the JMA smoothing   
 input int iPhase=100; // parameter of the JMA smoothing,  
 //---- that changes within the range -100 ... +100,  
 //---- impacts the transitional process quality;  
 input Applied\_price\_ IPC\_=PRICE\_CLOSE\_;//price constant  
 input uint SignalBar\_=1;//bar index for getting an entry signal  
 input bool BuyPosClose\_=false; //Permission to exit long positions by signal  
 input bool SellPosClose\_=false; //Permission to exit short positions by signal  
 //+-------------------------------------------------+

String variables containing text in the inputs code are included only for better visual display of the EA inputs window.

ColorJFatl\_HTF and ColorX2MA\_HTF indicators in the EA are included only for more convenient trend visualization in the strategy tester. They are not used in other operation modes.

Place ColorX2MA.ex5, ColorX2MA\_HTF.ex5, ColorJFatl.ex5 and ColorJFatl\_HTF.ex5 compiled files to the <terminal\_data\_folder>\MQL5\Indicators for the generated EA correct operation.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **together with position opening**. You can download more variants of the library at the following link: [Trade Algorithms](/en/code/1578).

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. Examples of trades on the chart](https://c.mql5.com/18/278/nTesterGraph__3.png "Fig. 1. Examples of trades on the chart")

Fig. 1. Examples of trades on the chart

Testing results for 2015 on EURJPY, slow trend on H4, entry by fast trend on M30:

![Fig. 2. Testing results chart](https://c.mql5.com/18/278/9TesterGraphReport__3.png "Fig. 2. Testing results chart")

Fig. 2. Testing results chart
