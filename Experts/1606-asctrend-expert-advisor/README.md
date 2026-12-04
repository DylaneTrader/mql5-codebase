# AscTrend Expert Advisor

- **Catégorie** : Experts
- **Auteur** : [Alain Verleyen](https://www.mql5.com/en/users/angevoyageur)
- **Publié** : 2013-05-21T07:05Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/1606
- **Fichiers** : `asctrendnd.mq5`

> Trading strategy based on ASCTrend indicator as main signal, filtered by NRTR indicator and/or by TrendStrength indicator.

## Description

I have developed this Expert Advisor as an automation example of a manuel trading system. You can find all details in the [topic "Signal Systems"](/en/forum/10741/page14#comment_451396).

[AscTrend](/en/code/491), [NRTR Color Line](/en/code/1698) and [TrendStrengthv2](/en/code/1699) indicators are needed for this Expert Advisor to work.

![EURUSD, H1, MetaQuotes Software Corp., MetaTrader 5, Demo](https://charts.mql5.com/1/593/eurusd-h1-metaquotes-software-corp-asctrendnd-expert-advisor.png "EURUSD, H1, MetaQuotes Software Corp., MetaTrader 5, Demo")

**Features:**

* Only for current symbol and timeframe.
* Stoploss based on ASCTrend signal.
* No takeprofit, exit based on trailing stop.
* Money management not implemented (only fixed volume).
* Very basic error management.

**Known limitations:**

* Don't work with ECN Broker (Market execution type).
* Not intended to operate in conjunction with other Expert Advisors or manual trading.

**How to install:**

* Download Expert Advisor and 3 indicators.
* Place indicators (Asctrend, NRTR Color Line and TrendStrength indicator) to indicators' folder (\MetaTrader 5\MQL5\Indicators).
* Place Expert Advisor to experts folder (\MetaTrader 5\MQL5\Experts).
* Compile indicators and Expert Advisor in MetaEditor, or restart Metatrader.

![](https://c.mql5.com/18/187/AscTrendNDBacktest.png)
