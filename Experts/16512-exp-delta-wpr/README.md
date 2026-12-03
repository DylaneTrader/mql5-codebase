# Exp_Delta_WPR

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2017-01-18T10:02Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/16512
- **Fichiers** : `Exp_Delta_WPR.mq5`, `TradeAlgorithms.mqh`, `Delta_WPR.mq5`

> The Exp_Delta_WPR Expert Advisor is based on the Delta_WPR indicator color change.

## Description

The Exp\_Delta\_WPR Expert Advisor is based on the [Delta\_WPR](/en/code/16499) indicator color change. A signal to perform a deal is formed at the close of a bar if the color of the indicator histogram changes to trend blue or orange.

This Expert Advisor requires the compiled indicator file Delta\_WPR.ex5 in order to run. Place it to terminal\_data\_folder\MQL5\Indicators.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **together with position opening**. You can download more variants of the library at the following link: [Trade Algorithms](/en/code/1578).

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig1. Examples of deals on the chart](https://c.mql5.com/18/278/9TesterGraph__1.png "Fig1. Examples of deals on the chart")

Fig1. Examples of deals on the chart

Testing results for 2015 at GBPUSD H4:

![Fig.2. Chart of testing results](https://c.mql5.com/18/278/vTesterGraphReport__5.png "Fig.2. Chart of testing results")

Fig.2. Chart of testing results
