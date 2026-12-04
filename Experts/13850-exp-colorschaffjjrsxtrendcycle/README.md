# Exp_ColorSchaffJJRSXTrendCycle

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2015-11-02T15:14Z
- **Mis à jour** : 2026-09-15T12:54Z
- **Source** : https://www.mql5.com/en/code/13850
- **Fichiers** : `exp_colorschaffjjrsxtrendcycle.mq5`, `smoothalgorithms.mqh`, `tradealgorithms.mqh`, `colorschaffjjrsxtrendcycle.mq5`, `jjrsx.mq5`

> The Exp_ColorSchaffJJRSXTrendCycle Expert Advisor is based on the ColorSchaffJJRSXTrendCycle oscillator change of position relative to the overbought and oversold levels.

## Description

The Exp\_ColorSchaffJJRSXTrendCycle Expert Advisor is based on the [ColorSchaffJJRSXTrendCycle](/en/code/13842) oscillator change of position relative to the overbought and oversold levels. The signal is formed when a bar is closing if there is breakthrough of the zero level.

Place JJRSX.ex5 and ColorSchaffJJRSXTrendCycle.ex5 compiled files to the <terminal\_data\_folder>\MQL5\Indicators.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **together with position opening**. You can download more variants of the library at the following link: [Trade Algorithms](/en/code/1578).

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig.1. Examples of deals on the chart](https://c.mql5.com/18/273/0TesterGraph__3.png "Fig.1. Examples of deals on the chart")

Fig.1. Examples of deals on the chart

Testing results for 2014 on GBPJPY H4:

![Fig.2. Testing results chart](https://c.mql5.com/18/273/yTesterGraphReport_en__1.png "Fig.2. Testing results chart")

Fig.2. Testing results chart
