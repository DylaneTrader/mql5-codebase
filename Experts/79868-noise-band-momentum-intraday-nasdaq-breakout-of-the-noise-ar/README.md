# Noise Band Momentum - intraday Nasdaq breakout of the noise area (Zarattini 2024 rules)

- **Catégorie** : Experts
- **Auteur** : [Augusto Martin D'anna](https://www.mql5.com/en/users/augustodanna)
- **Publié** : 2026-11-21T18:55Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/79868
- **Fichiers** : `NoiseBandMomentum.mq5`

> Intraday momentum EA for the Nasdaq 100: trades breakouts of a noise band around the New York open (rules of Zarattini, Aziz and Barbon, 2024), exits inside the band or across the session VWAP, flat at 16:00 New York.

## Description

Noise Band Momentum is an intraday momentum Expert Advisor for the Nasdaq 100. It implements the rules published by Carlo Zarattini, Andrew Aziz and Andrea Barbon in "Beat the Market: An Effective Intraday Momentum Strategy for S&P500 ETF (SPY)" (Swiss Finance Institute Research Paper 24-97, 2024).

**How it works**

* Noise: for every minute of the New York session, the average of |close / session open - 1| at that same minute over the last 14 regular sessions.
* Bands: upper = max(open, previous close) x (1 + noise); lower = min(open, previous close) x (1 - noise). Using the previous close adjusts the band for overnight gaps.
* Every 30 minutes from 10:00 to 15:30 New York time, on the close of the last M1 bar: buy above the upper band, sell below the lower band.
* A long is closed when price is back below max(upper band, session VWAP); a short when price is back above min(lower band, session VWAP).
* Always flat at 16:00 New York. No take profit; the stop is optional (the paper has none).

**Inputs**

* Size mode: exposure (notional as % of balance, 100 = 1x without leverage) or fixed lot; maximum lot.
* Emergency stop in % of price (0 = off).
* Lookback (14 sessions), session open, first and last check, minutes between checks, flat time, VWAP trailing on/off. The defaults are the paper's values.
* Broker server clock (New York + 7, Central Europe, UTC or automatic on live accounts), maximum spread, magic number, comment.

**What I found when testing it**

Nasdaq 100, 1-minute data, CFD costs, 1x notional, 2015 to November 2026: 2,880 trades, +3.6 basis points per trade, 40% winners, every calendar year positive (2024: +7.7%, 2025: +8.1%, 2026 to November: +7.7%, data I had not used to check the rules). With the same rules the S&P 500 was weak and the Dow, gold, silver, oil, Bitcoin and eight FX pairs lost money, so this EA is meant for the Nasdaq 100. The EA was checked against the Python backtest on the same data: 303 of 312 entries at the same minute and in the same direction.

![](https://c.mql5.com/18/562/noise_band_equity_750.png)

**Notes**

* Attach it to an M1 chart of your Nasdaq 100 symbol and choose your broker's server clock. The first trades need 14 sessions of M1 history.
* It checks every new M1 bar and uses tick volume for the VWAP (a plain average of the typical price if there is no volume).
* On early-close days (for example the day after Thanksgiving) the market closes before 16:00: close the position by hand or it will be closed at the next open.
* Test it on a demo account first. This is an educational implementation of published research, not financial advice; past results do not guarantee future results.
