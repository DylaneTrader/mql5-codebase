# Symbol Trading Hours: broker trade sessions, countdown and off-session bars

- **Catégorie** : Indicators
- **Auteur** : [Felix Kufner](https://www.mql5.com/en/users/carag5746)
- **Publié** : 2026-11-26T21:31Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/80109
- **Fichiers** : `SymbolTradingHours.mq5`

> An indicator that reads the broker's weekly trade-session schedule for the chart symbol and shows whether trading is open, when the next close or open happens and a live countdown to it. It also marks bars that lie completely outside the trade sessions.

## Description

Every symbol in MetaTrader 5 has a weekly trade-session schedule set by the broker (Symbol specification, "Sessions"). This indicator reads that schedule and shows one status line on the chart, for example "EURUSD: trade session OPEN, closes Sat 00:00 in 1d 04:23:01" or "EURUSD: trade session CLOSED, opens Mon 00:05 in 1d 02:00:10". A symbol that trades all week shows "no scheduled close".

![](https://c.mql5.com/18/562/screenshot__1.png)

All times are broker server time, the same time as the bars, so no time zone setting is needed. The indicator also marks with a small dot every bar whose whole period lies outside the trade sessions. These are bars where the broker sent quotes while its schedule says trading is closed, for example pre-market and after-hours quotes on stocks.

**How the schedule is read**

* All sessions of each weekday are read, so a day can have two or more. During a break the line shows CLOSED, and the countdown points to the start of the next session.
* A session whose end is earlier than its start is read as ending the next day.
* Sessions that touch are joined, including the step from Saturday into Sunday. A forex symbol that trades from Monday to Friday without a break counts down to the end of the week, for example "closes Sat 00:00" when the last session ends on Friday at 24:00.
* A bar counts as in session when any part of its period overlaps a session. A D1 bar that opens at 00:00 is in session when the session starts at 00:05.

**Use in an Expert Advisor**

Buffer 0 ("Outside trade session") holds the bar low for bars outside the trade sessions and is empty otherwise; it is the dot on the chart. Buffer 1 ("In trade session") is 1 when the bar overlaps a trade session and 0 otherwise. Read it with iCustom(\_Symbol, \_Period, "SymbolTradingHours") and CopyBuffer(handle, 1, ...). A bar's value depends only on its open time, the timeframe and the schedule, so it does not change after it is written.

**Inputs**

* InpCorner: chart corner for the status line. Default: lower left.
* InpTextColor: colour of the status line. Default: Silver.
* InpFontSize: font size of the status line. Values below 6 are raised to 6. Default: 9.

The colour and the visibility of the dots are set on the standard Colors and Visualization tabs.

**Behaviour worth knowing**

* The status line is updated every second by a timer that uses the trade server time, so the countdown keeps running on a weekend or on a symbol without ticks.
* Right after a terminal start the symbol schedule may not be available yet. The indicator reads it again every second until it arrives, then recalculates all bars.
* If the broker has disabled trading for the symbol, the line says "trading disabled by broker". If the broker defines no sessions at all, the line says so and the message is printed once in the Experts log.
* Several copies on one chart each get their own label. Removing the indicator or changing the timeframe leaves no label behind.

**Known limits**

* MetaTrader 5 only provides a weekly template of the sessions. Holidays and early closes are not part of it, so the line can say OPEN on a holiday.
* Older bars are checked against today's schedule. If the broker changed its hours in the past, for example around a daylight saving change, older dots can be off by that difference.
* On W1 and MN1 every bar counts as in session when the schedule has any session.
