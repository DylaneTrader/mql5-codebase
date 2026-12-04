# Exp_PA_Oscillator

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2016-01-20T10:02Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/14344
- **Fichiers** : `exp_pa_oscillator.mq5`, `smoothalgorithms.mqh`, `tradealgorithms.mqh`, `pa_oscillator.mq5`

> Trading system based on the signals of the PA_Oscillator indicator.

## Description

Trading system based on the signals of the [PA\_Oscillator](/en/code/14332) indicator. The signal is formed when a bar is closing if there is breakthrough of the zero level by the indicator, and if the histogram changes its color.

This Expert Advisor requires the compiled indicator file PA\_Oscillator.ex5 in order to run. Place it to <terminal\_data\_folder>\MQL5\Indicators.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **together with position opening**. You can download more variants of the library at the following link: [Trade Algorithms](/en/code/1578).

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. Trade examples on the chart](https://c.mql5.com/18/274/6TesterGraph__1.png "Fig. 1. Trade examples on the chart")

Fig. 1. Trade examples on the chart

Testing results for 2014 on USDJPY H8:

![Fig. 2. Chart of testing results](https://c.mql5.com/18/274/wTesterGraphReport__2.png "Fig. 2. Chart of testing results")

Fig. 2. Chart of testing results
