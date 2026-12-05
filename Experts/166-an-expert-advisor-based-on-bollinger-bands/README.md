# An Expert Advisor, based on Bollinger Bands ®

- **Catégorie** : Experts
- **Auteur** : [Andrey Kornishkin](https://www.mql5.com/en/users/am2)
- **Publié** : 2010-08-12T17:20Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/166
- **Fichiers** : `bolbands.mq5`

> This Expert Advisor is based on Bollinger Bands. It uses trend-following strategy and Bollinger Bands indicator.

## Description

This Expert Advisor is based on Bollinger Bands. It uses trend-following strategy (DEMA) and [Bollinger Bands ®](https://www.metatrader5.com/en/terminal/help/indicators/trend_indicators/bb "https://www.metatrader5.com/en/terminal/help/indicators/trend_indicators/bb") indicator.

It shows a stable profit in Strategy Tester during last 17 years (EURUSD M30).

**The Strategy:**

* **Open long position:** DEМА is growing up and white (bull) candle crossed the Lower Bollinger Band from below to above.
* **Open short position:** DEМА is falling down and black (bear) candle crossed the Upper Bollinger Band from above to below.
* **Close long position:** Black candle crossed the Upper Bollinger Band from above to below.
* **Close short position:** White (bull) candle crossed the Lower Bollinger Band from below to above.

![An Expert Advisor, based on Bollinger Bands](https://c.mql5.com/18/187/Results0.png "An Expert Advisor, based on Bollinger Bands")

![An Expert Advisor, based on Bollinger Bands](https://c.mql5.com/18/187/Results1.png "An Expert Advisor, based on Bollinger Bands")

**Input parameters:**

* bands\_period - [Bollinger Bands](https://www.metatrader5.com/en/terminal/help/indicators/trend_indicators/bb "https://www.metatrader5.com/en/terminal/help/indicators/trend_indicators/bb") period;
* dema\_period- [DEMA](https://www.metatrader5.com/en/terminal/help/indicators/trend_indicators/dema "https://www.metatrader5.com/en/terminal/help/indicators/trend_indicators/dema") period;
* bands\_shift- Bands shift;
* deviation- Standard deviation;
* Lot - Trade volume (in lots).

**Recommendations:**

Use this Expert Advisor as a base of your own strategy only.
