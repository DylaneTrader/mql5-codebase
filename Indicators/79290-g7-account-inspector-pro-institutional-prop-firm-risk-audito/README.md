# G7 Account Inspector Pro - Institutional Prop Firm Risk Auditor and Performance HUD

- **Catégorie** : Indicators
- **Auteur** : [Sophea Khin](https://www.mql5.com/en/users/khinsophea)
- **Publié** : 2026-11-08T03:52Z
- **Mis à jour** : 2026-11-20T07:04Z
- **Source** : https://www.mql5.com/en/code/79290
- **Fichiers** : `G7_Account_Inspector_Pro.mq5`

> Institutional on-chart account inspector, behavioral signature analyzer, EA vs manual breakdown, and prop firm drawdown auditor with 1-click HUD.

## Description

[![Dashboard 1](https://c.mql5.com/18/561/Screenshot_2026-11-08_104529__1.png "Dashboard 1")](https://c.mql5.com/18/561/Screenshot_2026-11-08_104529.png "https://c.mql5.com/18/561/Screenshot_2026-11-08_104529.png")[![dashboard inspector full](https://c.mql5.com/18/561/Screenshot_2026-11-08_104551__1.png "dashboard inspector full")](https://c.mql5.com/18/561/Screenshot_2026-11-08_104551.png "https://c.mql5.com/18/561/Screenshot_2026-11-08_104551.png")

**G7 Account Inspector Pro - On-Chart Account Diagnostic Suite**

G7 Account Inspector Pro is an analytical dashboard and risk auditing utility designed natively for MetaTrader 5.

Whether you are trading prop firm challenges, running automated Expert Advisors, or managing discretionary portfolios, G7 Account Inspector Pro provides real-time clarity on your trading performance, risk posture, and execution habits.

**Key Highlights and Features**

* Interactive 1-Click HUD: Switch between a compact floating pill and a full 3-column dashboard with a single click.
* Dynamic Account Health Score (0-100): Evaluates Profit Factor, Maximum Drawdown, Win Rate, and Return-to-Risk ratio with letter grades (A+ to D).
* Account Behavioral Signature: Real-time visual progress bars measuring Algorithmic vs Manual Execution Ratio (%), Grid Multi-Layer Exposure Index, Scalping Velocity and Turnaround Rate, Lot Sizing Deviation and Multiplier Index, and Overnight and Weekend Holding Exposure.
* EA vs Manual Performance Breakdown: Separates trades executed by automated robots (DEAL\_MAGIC > 0) from discretionary manual executions to identify where profits originate.
* Prop Firm Rule Compliance Auditor: Continuously tracks daily and total peak drawdown against customizable daily and maximum loss thresholds.
* One-Click CSV Export: Exports historical performance audits into the MQL5/Files/ directory.
* Lightweight Performance: Built with direct chart primitives for smooth frame rates without chart freezing.

**Input Parameters**

* InpStartExpanded: Choose whether the dashboard loads in full view (true) or compact pill view (false).
* InpCorner: Anchor corner on your chart (CORNER\_LEFT\_UPPER, CORNER\_RIGHT\_UPPER, etc.).
* InpPanelX / InpPanelY: Pixel offsets for exact HUD placement.
* InpPropMaxDailyLoss: Daily drawdown limit in percent (Default: 4.0%).
* InpPropMaxTotalLoss: Maximum total drawdown limit in percent (Default: 10.0%).
* InpHistoryDays: Number of historical trading days to evaluate (Default: 90 days).
