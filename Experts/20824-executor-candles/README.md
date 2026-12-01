# Executor Candles

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-06-18T10:32Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/20824
- **Fichiers** : `Executor_Candles.mq5`

> Trading on several candlestick patterns. The levels of Take Profit, Stop Loss, and Trailing are separate for BUY and SELL.

## Description

**Idea by**: [Alex](/en/users/executer1 "Alex (Executer1)").

**MQL5 code by**: [Vladimir Karputov](/en/users/barabashkakvn "Vladimir Karputov (barabashkakvn)").

The EA trades on several candlestick patterns. For positions BUY and SELL, there must be the separate settings of Take Profit, Stop Loss, and Trailing. There must not be no more than one position in the market, so the EA can run on both hedging and netting accounts.

Along with determining the patterns, there is one setting (**Off "Main timeframe"**) that can enable/disable determining a trend by bar #1 on **Main timeframe**. An example of how the **Off "Main timeframe"** setting influences for EURUSD,H1:

![Executor Candles, H1, Off Main timeframe true](https://c.mql5.com/18/284/Executor_Candlest_H1a_Off_Main_timeframe__true__1.png "Executor Candles, H1, Off Main timeframe true")

Fig. 1. Parameter "Off "Main timeframe"" == true

![Executor Candles, H1, Off Main timeframe false](https://c.mql5.com/18/284/Executor_Candlesv_H19_Off_Main_timeframe__false__1.png "Executor Candles, H1, Off Main timeframe false")

Fig. 2. Parameter "Off "Main timeframe"" == false

### Input parameters

* **Stop Loss Buy** - Stop Loss for BUY positions;
* **Take Profit Buy** - Take Profit for BUY positions;
* **Trailing Stop Buy** - Trailing for BUY positions;
* **Stop Loss Sell** - Stop Loss for SELL positions;
* **Take Profit Sell** - Take Profit for SELL positions;
* **Trailing Stop Sell** - Trailing for SELL positions;
* **Trailing Step** - trailing step (common for BUY and SELL);
* **Lots** - position volume, permanent (if the value is above zero, then the "Risk" parameter MUST be equal to zero);
* **Risk** - the position volume is calculated automatically, in the risk percents (if the value is above zero, then the "Lots" parameter MUST be equal to zero);
* **Off "Main timeframe"** - disabling parameter "Main timeframe";
* **Main timeframe** - the main timeframe to determine the trend;
* **magic number** - unique identifier for the EA.
