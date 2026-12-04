# Economic News Window Flag for Pausing Expert Advisors

- **Catégorie** : Experts
- **Auteur** : [Kenichiro Sakamoto](https://www.mql5.com/en/users/app.develop.sk)
- **Publié** : 2026-12-03T08:17Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/80430
- **Fichiers** : `NewsWindowPauseFlag.mq5`

> Utility Expert Advisor that reads the built-in economic calendar and sets a terminal global variable to 1 around important events, so other Expert Advisors can skip new entries during the news.

## Description

This Expert Advisor does not trade. It reads the economic calendar of the terminal every 30 seconds and looks for events of the selected importance for the watched currencies. From a set number of minutes before an event until a set number of minutes after it, the terminal global variable NEWS\_PAUSE is set to 1; at other times it is 0.

Any other Expert Advisor in the same terminal can read the flag with GlobalVariableGet and skip new entries while it is 1. The chart comment shows the state of the flag, the active event and the next matching event with the time left until it. A change of the state is also written to the Experts log.

![](https://c.mql5.com/18/563/cb6_NewsWindowPauseFlag.png)

Fig. 1. The utility on a EURUSD H1 chart with the next event shown

### Input parameters

* **InpMinImportance** - minimum importance of the events: 1 low, 2 moderate, 3 high.
* **InpCurrencies** - comma separated list of currencies whose events are watched, for example USD,EUR,GBP,JPY.
* **InpMinutesBefore** - the window starts this many minutes before the event time.
* **InpMinutesAfter** - the window ends this many minutes after the event time.
* **InpFlagName** - name of the terminal global variable that holds the flag.
* **InpLookAheadHrs** - number of hours searched for the next event shown on the chart.

### Notes

A simple check in another Expert Advisor is: if(GlobalVariableCheck("NEWS\_PAUSE") && GlobalVariableGet("NEWS\_PAUSE")==1.0) return; placed before the entry code. The flag is reset to 0 when the utility is removed from the chart.

Event names are shown by their calendar code, so the text does not depend on the terminal language. The economic calendar is not available in the Strategy Tester; in the tester the utility only shows a message and keeps the flag at 0.
