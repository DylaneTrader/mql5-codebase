# Ondas de wolfe

- **Catégorie** : Indicators
- **Auteur** : [Ismael Santiago Robles Serpa](https://www.mql5.com/en/users/ispatialresourc)
- **Publié** : 2026-11-09T16:38Z
- **Mis à jour** : 2026-11-09T19:10Z
- **Source** : https://www.mql5.com/en/code/79359
- **Fichiers** : `WolfeWaves.mq5`

> This is an indicator that identifies Wolfe waves and plots them

## Description

This Wolfe Wave indicator gives us an idea of trend reversals, and we can generally apply it to 4-hour or daily time frames.

![](https://c.mql5.com/18/561/NVDA_USdDaily__1.png)

We can enable it and configure some settings

[![](https://c.mql5.com/18/561/Untitlfed__1.png)](https://c.mql5.com/18/561/Untitlfed.png "https://c.mql5.com/18/561/Untitlfed.png")

Among these parameters, we can adjust the number of candles a bar needs to be counted... The higher the setting, the larger the patterns and the fewer the signals.

Minimum ATR wave size: Ignores very small waves; a setting of 0 filters nothing, and a setting of 1 requires each wave to measure at least 1 ATR.

The ATR filter period refers to the number of candles used to measure the ATR—only if the previous setting is not 0.

“Candles from the history to analyze” refers to how far back the system reviews the historical data.

THESE ARE THE RULES FOR WOLFE WAVES, AND WE CAN CONFIGURE THEM TO SHOW ONLY BULLISH, ONLY BEARISH, OR BOTH, IF WE WISH

[![](https://c.mql5.com/18/561/UntiFtlfed__1.png)](https://c.mql5.com/18/561/UntiFtlfed.png "https://c.mql5.com/18/561/UntiFtlfed.png")

Clean Pattern (Bulkowski) → Excludes patterns with peaks or troughs that fall outside the pattern.

Require Time Symmetry → The waves must have similar durations.

Symmetry tolerance → How much variation in duration is allowed (1.0 = up to twice as long). This only works if the previous setting is set to true.

Maximum number of candles between point 1 and point 5 → Maximum length the pattern can have.

DRAWING SETTINGS AND COLORS

[![](https://c.mql5.com/18/561/UntiDFFtlfed__1.png)](https://c.mql5.com/18/561/UntiDFFtlfed.png "https://c.mql5.com/18/561/UntiDFFtlfed.png")

ALERTS

[![](https://c.mql5.com/18/561/UntiDSFFtlfed__1.png)](https://c.mql5.com/18/561/UntiDSFFtlfed.png "https://c.mql5.com/18/561/UntiDSFFtlfed.png")
