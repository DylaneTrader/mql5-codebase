# ytg_ADX_V1

- **Catégorie** : Experts
- **Auteur** : [Iurii Tokman](https://www.mql5.com/en/users/satop)
- **Publié** : 2010-09-28T16:24Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/197
- **Fichiers** : `ytg_adx_v1_en.mq5`

> It uses the values of ADX indicator for trading.

## Description

The Expert Advisor is designed to trade in [MetaTrader 5](https://www.metatrader5.com/ "https://www.metatrader5.com/") client terminal at any currency pairs and any timeframes.

The trading strategy is the following:

* when trading it checks the values of the [ADX indicator](https://www.metatrader5.com/en/terminal/help/indicators/trend_indicators/admi "https://www.metatrader5.com/en/terminal/help/indicators/trend_indicators/admi").
* to open BUY position, the +DI line should cross the specified level from below to above;
* to open SELL position, the -DI line should cross the specified level from above to below.

**Input parameters:**

* TimeFrames = 0; - ADX indicator timeframe;
* shift = 1; - ADX indicator shift;
* adx\_period = 28; - ADX indicator period;
* MAGIC = 2899; - EA magic number;
* Lots = 0.1; - position volume;
* SL = 500; - stop loss;
* TP = 500; - take profit;
* dev = 30; - slippage;
* level\_p = 5; - level of +DI and ADX crossing for BUY operation;
* level\_m = 5; - level of -DI and ADX crossing for SELL operation;

![ytg_ADX_V1](https://c.mql5.com/18/255/ReportTester-671253__4.png "ytg_ADX_V1")
