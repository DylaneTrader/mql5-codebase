# Exp_The_20s_v020

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2014-03-27T10:34Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/2192
- **Fichiers** : `exp_the_20s_v020.mq5`, `tradealgorithms.mqh`, `the_20s_v020.mq5`

> A trading system using The_20s_v020 semaphore arrow indicator.

## Description

A trading system using [The\_20s\_v020](/en/code/2189) semaphore arrow indicator.

A trade decision is made when an arrow of an appropriate color and direction appears.

The Expert Advisor requires the compiled indicator file The\_20s\_v020.ex5. Place it to terminal\_data\_directory\MQL5\Indicators.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **together with position opening**. You can download more variants of the library at the following link: [Trade Algorithms](/en/code/1578).

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Figure 1 Examples of deals on the chart of The_20s_v020](https://c.mql5.com/18/261/jTesterGraph__2.png "Figure 1 Examples of deals on the chart of The_20s_v020")

Figure 1 The instances of history of deals on the chart

Testing results for 2013 at EURJPY H1:

![Figure 2. Chart of testing results](https://c.mql5.com/18/261/Exp_The_20s_v020_Test_Results__2.png "Figure 2. Chart of testing results")

Figure 2. Chart of testing results
