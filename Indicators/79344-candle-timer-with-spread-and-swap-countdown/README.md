# Candle Timer with Spread and Swap Countdown

- **Catégorie** : Indicators
- **Auteur** : [Dragos Mihai Ofrim](https://www.mql5.com/en/users/dragos27)
- **Publié** : 2026-11-09T12:38Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/79344
- **Fichiers** : `CandleTimer.mq5`

> Countdown to the close of the current bar, the live spread in points and the time left until the next server midnight, when brokers roll positions over and charge swap.

## Description

![Candle Timer with Spread and Swap Countdown](https://c.mql5.com/18/561/mt5_codebase__1.png)

A small text block in the chart corner of your choice with three lines:

* **Bar closes in**: time left on the current bar, on any timeframe from M1 to MN1. It changes colour near the close (the last 10% of the bar).
* **Spread**: the current ask minus bid, in points.
* **Swap in**: time left until 00:00 server time, the usual rollover. "(x3)" is added on the day the broker charges triple swap for the symbol.

The block updates every second from a timer, so the countdown keeps running between ticks and on quiet symbols. When no tick has arrived for more than 5 minutes (market closed, weekend), the first line shows the time of the last tick instead of a countdown.

Notes:

* MT5 uses the terminal's estimate of the server clock. MT4 has no such function, so the MT4 version takes the server time from the last tick and keeps it running on the local clock. Until the first new tick after loading, the MT4 times can be off (for example at the weekend).
* Swap is charged at server midnight by most brokers, but check your broker's rollover time.
* The indicator only draws text labels and removes them when it is taken off the chart.

### Inputs

| Input | Default | What it does |
| --- | --- | --- |
| Corner | Right lower | Chart corner for the text block |
| Font size | 10 | Text size |
| Text colour | Silver | Colour of all lines |
| Countdown colour near the bar close | Orange | Colour of the countdown in the last 10% of the bar |
| Show spread | true | Show or hide the spread line |
