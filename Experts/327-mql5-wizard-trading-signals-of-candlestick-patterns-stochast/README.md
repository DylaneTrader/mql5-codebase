# MQL5 Wizard - Trading Signals of Candlestick Patterns + Stochastic

- **Catégorie** : Experts
- **Auteur** : [MetaQuotes](https://www.mql5.com/en/users/metaquotes)
- **Publié** : 2013-10-16T12:58Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/327
- **Fichiers** : `expert_cp_stoch.mq5`, `candlepatterns.mqh`, `ccp_stoch_m.mqh`

> Trading signals of candlestick patterns with confirmation by Stochastic indicator.

## Description

### Description:

With [MQL5 Wizard](https://www.metatrader5.com/en/metaeditor/help/mql5_wizard/wizard_ea_generate "https://www.metatrader5.com/en/metaeditor/help/mql5_wizard/wizard_ea_generate"), traders now can [automatically generate Expert Advisor's code](/en/articles/171) based on trading signals' classes, positions tracking and money management. Along with [trading signals' classes](/en/docs/standardlibrary/expertclasses) of the Standard Library, you can develop and test your own trading systems. To do this, just write a [module of trading signals](/en/articles/226).

The book "[The Strategies of the Best Traders in the World](http://www.tora-centre.ru/book/strategy.htm "http://www.tora-centre.ru/book/strategy.htm")" (in Russian) describes indicators and trading strategies for the technical analysis involving MetaStock software package. Along with the conventional trading signals, the book deals with the ones based on the combined use of reversal candlestick patterns with confirmations of [Stochastic](https://www.metatrader5.com/en/terminal/help/indicators/oscillators/so "https://www.metatrader5.com/en/terminal/help/indicators/oscillators/so"), [CCI](https://www.metatrader5.com/en/terminal/help/indicators/oscillators/cci "https://www.metatrader5.com/en/terminal/help/indicators/oscillators/cci"), [MFI](https://www.metatrader5.com/en/terminal/help/indicators/bw_indicators/market_facilitation "https://www.metatrader5.com/en/terminal/help/indicators/bw_indicators/market_facilitation") and [RSI](https://www.metatrader5.com/en/terminal/help/indicators/oscillators/rsi "https://www.metatrader5.com/en/terminal/help/indicators/oscillators/rsi").

Using "reversal" candlestick patterns together with oscillator signals allows reducing the number of false signals and increasing the trading system's efficiency.

In previous publications, we have considered trading signals based on candlestick patterns with confirmation of [Stochastic](https://www.metatrader5.com/en/terminal/help/indicators/oscillators/so "https://www.metatrader5.com/en/terminal/help/indicators/oscillators/so"):

1. [3 Black Crows/3 White Soldiers](/en/code/283)
2. [Dark Cloud Cover/Piercing Line](/en/code/297)
3. [Bullish Engulfing/Bearish Engulfing](/en/code/305)
4. [Bullish Harami/Bearish Harami](/en/code/310)
5. [Hammer/Hanging Man](/en/code/314)
6. [Bullish/Bearish Meeting Lines](/en/code/318)
7. [Morning/Evening Stars](/en/code/301)

In this description, we will consider the results of the combined use of all these models together with [Stochastic](https://www.metatrader5.com/en/terminal/help/indicators/oscillators/so "https://www.metatrader5.com/en/terminal/help/indicators/oscillators/so") indicator signals.

  

**1. Bullish and Bearish Candlestick Models and Their Detection**

[CandlePattern](/en/code/291) class also has the functions for detecting the forming of some of bullish and bearish candlestick patterns (except from Hammer/Hanging Man combination).

The forming of a bearish candlestick pattern is checked by CheckPatternAllBullish() function:

```
//+------------------------------------------------------------------+
//| Checks formation of bullish patterns                             |
//+------------------------------------------------------------------+
bool CCandlePattern::CheckPatternAllBullish()
  {
   return(CheckPatternThreeWhiteSoldiers()  || 
          CheckPatternPiercingLine()       || 
          CheckPatternMorningDoji()        || 
          CheckPatternBullishEngulfing()   || 
          CheckPatternBullishHarami()      || 
          CheckPatternMorningStar()        || 
          CheckPatternBullishMeetingLines());
  }
```

The forming of a bullish candlestick pattern is checked by CheckPatternAllBearish() function:

```
//+------------------------------------------------------------------+
//| Checks formation of bearish patterns                             |
//+------------------------------------------------------------------+
bool CCandlePattern::CheckPatternAllBearish()
  {
   return(CheckPatternThreeBlackCrows()     || 
          CheckPatternDarkCloudCover()     || 
          CheckPatternEveningDoji()        || 
          CheckPatternBearishEngulfing()   || 
          CheckPatternBearishHarami()      || 
          CheckPatternEveningStar()        || 
          CheckPatternBearishMeetingLines());
  }
```

  

**2. Trading Signals Combined with Stochastic Indicator**

Opening a long/short position is performed when one of the bullish/bearish models is formed and there is a confirmation from the [Stochastic oscillator](https://www.metatrader5.com/en/terminal/help/indicators/oscillators/so "https://www.metatrader5.com/en/terminal/help/indicators/oscillators/so"). %D signal line value should be above or below the appropriate critical level (30 and 70).

An exit signal is formed in two cases:

1. When an opposite candlestick pattern is formed (a bearish one for a long position and a bullish one for a short position).
2. According to the subsequent behavior of %D. If %D reaches the level that is opposite to the market (80 in case of a long and 20 in case of a short position) or if %D does not confirm the reversal signal and reaches 20 in case of a long position and 80 in case of a short one.

Checking the market entry and exit conditions is performed in the following methods:

* int CCP\_Stoch::LongCondition() - checking conditions for opening a long position (m\_pattern\_0) and closing a short one (m\_pattern\_1);
* int CCP\_Stoch::ShortCondition() - checking conditions for opening a short position (m\_pattern\_0) and closing a long one (m\_pattern\_1).

  

**2.1. Opening a Long Position and Closing a Short One**

1. The signal for opening a long position is forming a bullish candlestick combination and fulfilling StochSignal(1)<30 condition (the value of [Stochastic](https://www.metatrader5.com/en/terminal/help/indicators/oscillators/so "https://www.metatrader5.com/en/terminal/help/indicators/oscillators/so") indicator's signal line at the last completed bar is less than 30);
2. The signal for closing a short position is forming one of the bullish candlestick patterns or the case when the indicator line crosses the 20-level [Stochastic](https://www.metatrader5.com/en/terminal/help/indicators/oscillators/so "https://www.metatrader5.com/en/terminal/help/indicators/oscillators/so") line (upwards) or the 80-level one (upwards).

```
//+------------------------------------------------------------------+
//| Method of checking if the market models are formed               |
//| Checks conditions for                                            |
//| entry (open short position, m_pattern_0)                         |
//| exit  (close long position, m_pattern_1)                         |
//+------------------------------------------------------------------+
int CCP_Stoch::LongCondition()
  {
   int res=0;
//---- check conditions to open short position
//---- formation of bullish pattern and signal line of Stochastic indicator<30 
   if(CheckPatternAllBullish() && (StochSignal(1)<30)) res=m_pattern_0; // signal to open long position 

//--- check conditions of short position closing
//--- formation of bearish pattern or crossover of the signal line (upward 20, upward 80)
   if(CheckPatternAllBullish() ||
      ((StochSignal(1)>20) && (StochSignal(2)<20)) || 
      ((StochSignal(1)>80) && (StochSignal(2)<80)))    res=m_pattern_1; // signal to close short position
//---
   return(res);
  }
```

  

**2.2. Opening a Short Position** **and Closing a Long One**

1. The signal for opening a short position is forming one of the bearish candlestick patterns and fulfilling StochSignal(1)>70 condition (the value of [Stochastic](https://www.metatrader5.com/en/terminal/help/indicators/oscillators/so "https://www.metatrader5.com/en/terminal/help/indicators/oscillators/so") indicator's signal line at the last completed bar exceeds 70):
2. The signal for closing a long position is forming one of the bearish candlestick patterns or the case when the indicator line crosses the 80-level [Stochastic](https://www.metatrader5.com/en/terminal/help/indicators/oscillators/so "https://www.metatrader5.com/en/terminal/help/indicators/oscillators/so") line (downwards) or the 20-level one (downwards).

```
//+------------------------------------------------------------------+
//| Method of checking if the market models are formed               |
//| Checks conditions for                                            | 
//| entry (open short position, m_pattern_0)                         |
//| exit  (close long position, m_pattern_1)                         |
//+------------------------------------------------------------------+
int CCP_Stoch::ShortCondition()
  {
   int res=0;
//--- check conditions to open short position
//---- formation of bearish pattern and signal line of Stochastic indicator>70
   if(CheckPatternAllBearish() && (StochSignal(1)>70)) res=m_pattern_0; // signal to open short position 

//--- check conditions of long position closing 
//---- formation of bearish pattern or crossover of the signal line (downward 80, downward 20)
   if(CheckPatternAllBearish() || 
      ((StochSignal(1)<80) && (StochSignal(2)>80)) || 
      ((StochSignal(1)<20) && (StochSignal(2)>20)))    res=m_pattern_1; // signal to close long position 
//---
   return(res);
  }
```

  

**2.3. Creating an Expert Advisor Based on Trading Signals of "Candlestick Patterns+Stochastic" Reversal Pattern Using MQL5 Wizard**

CCP\_Stoch class is not included to the Standard Library of trading signals. Therefore, download ccp\_stoch.mqh file (attached) and save it to *\terminal\_folder\Include\Expert\Signal\MySignals* directory to use it. candlepatterns.mqh file should be copied to the same directory as ccp\_stoch.mqh. After that, relaunch MetaEditor to be able to use the file in MQL5 Wizard.

To create a trading robot following this strategy via [MQL5 Wizard](https://www.metatrader5.com/en/metaeditor/help/mql5_wizard/wizard_ea_generate "https://www.metatrader5.com/en/metaeditor/help/mql5_wizard/wizard_ea_generate"), select "**Signals based on Candlestick Patterns+Stochastic**" signal type at the second step:

![Fig. 1. Selecting "Signals based on Candlestick Patterns+Stochastic" trading signals generator in MQL5 Wizard](https://c.mql5.com/18/188/Signal_Module.png "Fig. 1. Selecting \"Signals based on Candlestick Patterns+Stochastic\" trading signals generator in MQL5 Wizard")

Fig. 1. Selecting "Signals based on Candlestick Patterns+Stochastic" trading signals generator in MQL5 Wizard

At the subsequent steps, specify the necessary [trailing stop](/en/docs/standardlibrary/expertclasses/sampletrailingclasses) type and [money management](/en/docs/standardlibrary/expertclasses/samplemmclasses) system. The Expert Advisor's code is generated automatically. Now, it should be compiled to be ready to start testing.

  

**2.4. Testing Results**

Results of the Expert Advisor Testing on historical data (EURUSD H1, testing period: 1.1.2000-02.02.2011, PeriodK=33, PeriodD=37, PeriodSlow=30, MA\_period=25).

This Expert Advisor uses the module for trading the fixed volume of 0.1 lot ([Trading Fixed Lot](/en/docs/standardlibrary/expertclasses/samplemmclasses/cmoneyfixedlot)). Trailing stop is not used ([Trailing not used](/en/docs/standardlibrary/expertclasses/sampletrailingclasses/ctrailingnone)).

![Fig. 2. Results of testing the Expert Advisor based on "Signals based on Candlestick Patterns+Stochastic" trading signals generator](https://c.mql5.com/18/188/CCP_Stoch_M_Test_Results__1.png "Fig. 2. Results of testing the Expert Advisor based on \"Signals based on Candlestick Patterns+Stochastic\" trading signals generator")

Fig. 2. Results of testing the Expert Advisor based on "Signals based on Candlestick Patterns+Stochastic" trading signals generator

The best set of trading system parameters can be found using the MetaTrader 5 [Strategy Tester](https://www.metatrader5.com/en/automated-trading/strategy-tester "https://www.metatrader5.com/en/automated-trading/strategy-tester").

The code of the Expert Advisor created by MQL5 Wizard is attached in expert\_cp\_stoch.mq5 file.
