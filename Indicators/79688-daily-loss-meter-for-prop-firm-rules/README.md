# Daily Loss Meter for Prop Firm Rules

- **Catégorie** : Indicators
- **Auteur** : [Abderrazak Abderrahmani](https://www.mql5.com/en/users/zizou007)
- **Publié** : 2026-11-17T03:39Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/79688
- **Fichiers** : `DailyLossMeter.mq5`

> Shows on the chart how much of today's prop-firm daily loss limit is used. Counts closed P/L (with commission and swap) and floating P/L since the daily reset, and shows the loss so far, the money left and the equity floor. The base can be balance, equity, or the higher of the two at the reset. Colour warnings at 50% and 80%, with alerts. Display only: never trades.

## Description

Daily Loss Meter shows on the chart how much of today's daily loss limit you have used. It is built for traders on funded or prop-firm accounts, where breaking the daily loss rule ends the account. The panel counts closed P/L (including commission and swap) and floating P/L since the daily reset. It shows the loss so far, the money left before the limit and the equity floor your account must stay above.

![Daily Loss Meter in the OK state](https://c.mql5.com/18/561/daily-loss-meter-ok-state__1.png "Daily Loss Meter in the OK state")

The limit can be set as a percentage of the base or as a fixed amount. The base is the balance, the equity, or the higher of the two at the daily reset, matching how different prop firms measure the rule. Set the reset hour in server time to match your firm. Equity at the reset is recorded while the indicator is running; until it has been recorded, the panel uses the balance and says so.

![](https://c.mql5.com/18/561/daily-loss-meter-caution-state__1.png)

The progress bar turns from green to orange at 50% and red at 80% of the limit. One alert fires at the warning level and one at the limit, with optional push notifications. The meter covers the whole account across all symbols and EAs, and deposits made today are not counted as P/L.

![Daily Loss Meter in the warning state](https://c.mql5.com/18/561/daily-loss-meter-warning-state__1.png "Daily Loss Meter in the warning state")

**Inputs**

| Input | Default | What it does |
| --- | --- | --- |
| Daily loss limit, % of base | 5.0 | Limit as a share of the base |
| Fixed daily loss limit in account currency | 0 | Fixed limit amount; 0 uses the % above |
| Base for the limit | Balance at the daily reset | Balance, equity, or the higher of the two at the reset |
| Daily reset hour, server time | 0 | Server hour when the trading day starts |
| Orange from this % of the limit | 50 | Caution level |
| Red and alert from this % of the limit | 80 | Warning level and alert |
| Pop-up alerts | true | Alert at the warning level and at the limit |
| Push notifications to MetaTrader mobile | false | Same alerts sent to your phone |
| Panel corner, offsets, font size, colours | Top left | Position and look of the panel |

The indicator is display only. It never opens, modifies or closes trades.
