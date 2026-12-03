# Breakdown signaling

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2017-05-29T14:09Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/18024
- **Fichiers** : `exp_breakout_signals.mq5`

> A semi-automated Expert Advisor which signals of breakouts of specified horizontal levels.

## Description

The Expert Advisor tracks the breakout of horizontal lines and generates a signal after the completion of the breaking candlestick.

![Breakdown signaling](https://c.mql5.com/18/281/Breakdown_signaling__1.png "Breakdown signaling")

### Operation Principles

* The Expert Advisor does not create any objects! It only tracks the state of existing horizontal lines;
* For the EA to start tracking the existing line, this line should have an appropriate prefix (make sure it is correctly set at the beginning of the name!);
* Line adding mode allows you to select whether to track all newly added lines or choose for each line separately;
* The Expert Advisor uses the following types of alerts: sound, popup, push-notifications and email notifications (two latter types require an appropriate configuration of the terminal);
* The Expert Advisor parameter allows you to delete/leave all tracked lines after removing the EA from the chart.
