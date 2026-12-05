# EA_CCIT3

- **Catégorie** : Experts
- **Auteur** : [Alexander Puzikov](https://www.mql5.com/en/users/im_hungry)
- **Publié** : 2012-09-21T11:44Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/992
- **Fichiers** : `ccit3_norecalc_v_3-01.mq5`, `ccit3_simple_v_2-01.mq5`, `ea_ccit3_1-01.mq5`

> The Expert Advisor is based on CCIT3_Simple and CCIT3_noReCalc. Crossing of the indicator's zero line is used for trading activity.

## Description

EA is based on indicator CCIT3\_Simple\_v\_2-01 and CCIT3\_noReCalc\_v\_3-01. Buy position is opened when the zero line is crossed upwards, while sell position is opened when the zero line is crossed downwards. Indicator values ​​for determining the signal are taken from the previous bar.

1. CCIT3\_Simple\_v\_2-01 - the modified indicator CCIT3 1.01, its calculation basis depends on CCI indicator with a ratio calculated from the beginning of history. The indicator has a limit for the number of calculated bars (Max\_bars\_calc).
2. CCIT3\_noReCalc\_v\_3-01 - simplified CCIT3\_Simple\_v\_2-01 - its calculation equation does not consider the ratio recalculated at each bar from the beginning of history. It also has a limit for the number of calculated bars (Max\_bars\_calc).

no\_increaselot\_gbpusd\_2004 - result since 2004 GBPUSD without increasing lots, the initial lot 1.0.Testing was done at the DC Alpari-Demo, by all ticks .

![](https://c.mql5.com/18/188/noIncrease2__1.png)

increaselot\_gbpusd\_2004 - used increase of lots. The limit for the maximum lot = 50.0. Testing was done at the DC Alpari-Demo, by all ticks.

![](https://c.mql5.com/18/188/Increase_Lot___lotLimite_5040__1.png)

The same increase of lots. The limit to the maximum lot = 500.0. Testing was done at the DC MetaQuotes-Demo, by all ticks.

![](https://c.mql5.com/18/188/2_Increase_Lot___lotLimite_50090__1.png)

**Tips:**

All parameters of the Expert Advisor (except indicator settings) are not used in case of 0. The function for setting the maximum allowable volume lot has been implemented into the Expert Advisor in case the limit (by the lot volume) of your dealing center has been exceeded. Basic parameters of the settings:

* SL/TP - placed after opening a position.

* N\_modify\_sltp - the number of times to set sl/tp at unsuccessful attempt.

* trail SL - activated when the profit position >= 0.

* Max\_drawdown - the EA has lot increasing option, which depends on the deposit/max.drawdown ratio.

* Trade\_overturn - reversing the position when changing the signal. If false order will be closed only by sl/tp/trail.

* use\_Simple\_CCIT3 - signals are taken from the indicator CCIT3\_Simple\_v\_2-01.

* use\_noReCalc\_CCIT3 - signals are taken from the indicator CCIT3\_noReCalc\_v\_3-01.

The Expert Advisor can work with one of the selected indicators, which shows good trading results, they can also be used as a filter or a confirmation signal.

This Expert Advisor can be a good starting point for creation of a complex trading robot.
