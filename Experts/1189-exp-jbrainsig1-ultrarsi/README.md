# Exp_JBrainSig1_UltraRSI

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2012-12-12T12:18Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/1189
- **Fichiers** : `exp_jbrainsig1_ultrarsi.mq5`, `smoothalgorithms.mqh`, `tradealgorithms.mqh`, `jbraintrend1sig.mq5`, `jma.mq5`, `ultrarsi.mq5`

> The Exp_JBrainSig1_UltraRSI Expert Advisor uses the values of JBrainTrend1Sig and UltraRSI indicators to analyze the market state.

## Description

The Exp\_JBrainSig1\_UltraRSI Expert Advisor uses the values of [JBrainTrend1Sig](/en/code/756) and [UltraRSI](/en/code/725) indicators to analyze the market state.

A signal to perform a deal is formed at bar closing if the signal of the JBrainTrend1Sig indicator appears and the cloud color of the UltraRSI indicator coincides with the color of its signal. Analogically the trading signal appears in the moment when the cloud color of the UltraRSI indicator changes and the last signal of the JBrainTrend1Sig indicator coincides with the cloud color. Thus, in this trading system indicators are mutually filtered. This variant of strategy is activated when selecting Composition (simultaneously filtering) by Mode input parameter of the Expert Advisor.

The other two values ​​are JBrainSig1Filter and UltraRSIFilter intended for algorithms in which one of these two indicators is the source of a trading signal and the other is the confirmation signal (signal filter).

Place JBrainTrend1Sig.ex4 and UltraRSI.ex5 compiled files to the terminal\_data\_folder\MQL5\Indicators.

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. The instances of history of deals on the chart.](https://c.mql5.com/18/258/0TesterGraph__3.png "Fig. 1. The instances of history of deals on the chart.")

Fig. 1. The instances of history of deals in the chart.

Testing results for 2011 at NZDUSD H4:

![Fig. 2. Charts of testing results](https://c.mql5.com/18/258/fTesterGraphReport__3.png "Fig. 2. Charts of testing results")

Fig. 2. Chart of testing results
