# Exp_ColorJJRSX

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2014-04-18T16:31Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/2220
- **Fichiers** : `exp_colorjjrsx.mq5`, `smoothalgorithms.mqh`, `tradealgorithms.mqh`, `colorjjrsx.mq5`

> This trading system uses the ColorJJRSX oscillator.

## Description

The EA Exp\_ColorJJRSX is based on signals taken from the [ColorJJRSX](/en/code/1594) oscillator. The signal is formed when a bar is closing if indicator direction and the color has changed.

The Expert Advisor requires the compiled file of the indicator ColorJJRSX.ex5. Place it to terminal\_data\_folder\MQL5\Indicators.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **together with position opening**. You can download more variants of the library at the following link: [Trade Algorithms](/en/code/1578).

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Figure 1 The instances of history of deals on the chart.](https://c.mql5.com/18/261/eTesterGraph__1.png "Figure 1 The instances of history of deals on the chart.")

Figure 1. The instances of history of deals on the chart

Testing results for 2013 at USDJPY H4:

![Figure 2. Chart of testing results](https://c.mql5.com/18/261/eTesterGraphReport__1.png "Figure 2. Chart of testing results")

Figure 2. Chart of testing results
