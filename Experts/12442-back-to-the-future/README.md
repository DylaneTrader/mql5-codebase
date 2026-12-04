# Back to the Future

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2015-04-08T15:43Z
- **Mis à jour** : 2026-09-15T12:54Z
- **Source** : https://www.mql5.com/en/code/12442
- **Fichiers** : `backtothefuture.mq5`

> Fundamental analysis using regulators.

## Description

Financial regulators and agencies predict profit of funds. For this purpose they publish various ratings and charts.

An individual can see only one chart - the agency's own quotes. So this chart outlines the "future" of Forex. And we are going to trade using this chart.

**An example (Moody's is ahead of Forex by 75 minutes):**

![Moody's is ahead of Forex by 75 minutes](https://c.mql5.com/18/191/ln0at__1.png "Moody's is ahead of Forex by 75 minutes")

The figure shows that the robot builds two bars of 0.5 points and checks if the price goes outside of these bars. One the price goes outside of the bar, the robot logs the required time and opens a position at this time.

Note: the duration of bars is 75 min, and they show the "future" of Forex.

**Settings**

In order to use the expert you need to set up the terminal: go to **Tools > Options > Expert Advisors** set the options as showed on this screenshot:

![Back To the Future Expert Advisor settings](https://c.mql5.com/18/191/Back_To_The_Future_Expert_Advisor_settings__1.png "Back To the Future Expert Advisor settings")
