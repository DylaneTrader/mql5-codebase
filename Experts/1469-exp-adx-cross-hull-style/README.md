# Exp_ADX_Cross_Hull_Style

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2013-01-25T15:25Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/1469
- **Fichiers** : `exp_adx_cross_hull_style.mq5`, `exp_adx_cross_hull_style_.mq5`, `smoothalgorithms.mqh`, `tradealgorithms.mqh`, `adx_cross_hull_style.mq5`, `adx_smoothed.mq5`, `ultraxma.mq5`

> The Expert Advisor is realized on the ADX_Cross_Hull_Style and UltraXMA indicators.

## Description

The Exp\_ADX\_Cross\_Hull\_Style trade system is based on change of the trend displayed by the [ADX\_Cross\_Hull\_Style](/en/code/1454) trend. A signal to perform a deal is formed at bar closing when the next color point of the indicator appears.

To eliminate false triggering of the Expert Advisor against the trend, the Expert Advisor uses trade signals filtering with the help of the [UltraXMA](/en/code/730) trend indicator. The signals to close positions serve as an opposite signals of the ADX\_Cross\_Hull\_Style indicator entry, so the opposite trend signals of the UltraXMA indicator.

Place ADX\_Cross\_Hull\_Style.ex5 and UltraXMA.ex5 compiled file to the terminal\_data\_folder\MQL5\Indicators.

The Exp\_ADX\_Cross\_Hull\_Style\_.mq5 Expert Advisor file is a crippled version of the given trade platform without trade signals filtering.

Default Expert Advisor's input parameters have been used during the tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. The instances of history of deals on the chart.](https://c.mql5.com/18/186/rTesterGraph__1.png "Fig. 1. The instances of history of deals on the chart.")

Fig. 1. The instances of history of deals in the chart.

Testing results for 2011 at XAUUSD H4:

![Fig. 2. Chart of testing results](https://c.mql5.com/18/187/wTesterGraphReport__1.png "Fig. 2. Chart of testing results")

Fig. 2. Chart of testing results
