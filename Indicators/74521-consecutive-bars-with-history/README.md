# Consecutive Bars (with history)

- **Catégorie** : Indicators
- **Auteur** : [Ryan L Johnson](https://www.mql5.com/en/users/rjo)
- **Publié** : 2026-07-01T02:02Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/74521
- **Fichiers** : `Consecutive_Bars_v1_50.mq5`

> An oscillator that shows 4 line studies: 1 for consecutive up bars, 1 for consecutive down bars, 1 for the average consecutive up bars, and 1 for the average consecutive down bars.

## Description

I have repeatedly seen traders clamoring for an indicator that counts consecutive up and down candles (bars) in the Forum. Clearly, many traders use, or want to use, that indicator. Although I've seen various options for MT4, options for MT5 appear to be limited. The consecutive bar counting indicators that I found merely show the current count of consecutive bars that print in the current price direction. Therefore, I coded this Consecutive\_Bars indicator for MT5.

The main benefit of this indicator is that you can set a level at the most frequently appearing "false swing" count─thereby filtering those false swings out of your trading. The blue line study shows up bars, and the red line study shows down bars. Upon 1 bar printing in the opposite direction of the count, the line studies (respectively) return to the 0 level.

The indicator has been updated to version 1.50 which includes 2 moving averages for determining where price has exceeded the average count of consecutive up bars, and where price has exceeded the average count of consecutive down bars, respectively. Indicator flicker and a stack overflow error has been fixed in version as well. Zero values are ignored by the moving average calculations. It's more sensible to exclude the bars that are not up bars from the average consecutive up bars number, and the same for down bars. General efficiency improved as well.

[![XAUUSDH1](https://c.mql5.com/18/181/XAUUSDH1__5.png "XAUUSDH1")](https://c.mql5.com/18/181/XAUUSDH1__4.png "https://c.mql5.com/18/181/XAUUSDH1__4.png")
