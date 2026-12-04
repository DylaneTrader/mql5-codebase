# Exp_AFIRMA

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2014-05-13T10:34Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/2288
- **Fichiers** : `exp_afirma.mq5`, `tradealgorithms.mqh`, `afirma.mq5`

> The Exp_AFIRMA Expert Advisor is based on the signals of the AFIRMA (Autoregressive Finite Impulse Response Moving Average) indicator.

## Description

The Exp\_AFIRMA Expert Advisor is based on the signals of the [AFIRMA](/en/code/603) (Autoregressive Finite Impulse Response Moving Average) indicator.

The signal is formed when a bar is closing if the direction of the indicator has changed. Be aware that the AFIRMA indicator can be redrawn, so the MA state on closed bars near the current bar during a transaction can significantly differ after some time.

For a correct operation of the EA, place the compiled indicator file AFIRMA.ex5 to terminal\_data\_folder\MQL5\Indicators.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **together with position opening**. You can download more variants of the library at the following link: [Trade Algorithms](/en/code/1578).

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Figure 1 The instances of history of deals on the chart.](https://c.mql5.com/18/261/Exp_AFIRMA_Trade_Signals_MQL5__2.png "Figure 1 The instances of history of deals on the chart.")

Figure 1 The instances of history of deals on the chart.

Testing results for 2013 at USDJPY H4:

![Figure 2. Chart of testing results](https://c.mql5.com/18/261/Expert_Advisor_Exp_AFIRMA_Test_Results_MQL5__2.png "Figure 2. Chart of testing results")

Figure 2. Chart of testing results
