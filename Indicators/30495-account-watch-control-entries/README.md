# Account Watch - Control entries

- **Catégorie** : Indicators
- **Auteur** : ?
- **Publié** : 2020-08-06T01:09Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/30495
- **Fichiers** : `IND_AccountWatch.mq5`, `CreateObjects.mqh`, `Define.mqh`, `Enum.mqh`, `functions.mqh`

> If you can't watch your statistics and your game plan at all time, your emotions will take control and you will start taking ENTRIES such as revenge trade especially when you lose it.

## Description

If you can't watch your statistics and your game plan at all time, your emotions will take control and you will start taking ENTRIES such as revenge trade especially when you lose it. So that is why I wanted to keep an eye on my stats and my game plan at all time, in order to control my emotions.

I came up with this indicator that will allows me to keep an eye on my statistics and my daily target.

[![](https://c.mql5.com/18/194/1__5.png)](https://c.mql5.com/18/194/1__4.png "https://c.mql5.com/18/92/1.png")

This indicator has three input that will allow you to specify:

* **FontColor**: the color of the font,
* **Start Date**: identify the range of date that you want to see its statistics. So you need to set a start date and the indicator will keep calculating your stat since this starting date till now.
* **Daily Target in %:** identify your daily target. For example, if you daily target is 2%, type 2

As you can see in the image above

* **Date Range**: from Start Date till now
* **Target**: represent your daily target in % and will calculate it in amount over your account balance
* **Expectancy**:
* **CLOSED POSITIONS (20)**: 20 trades during this date range
* **Net Profit**: Net profit during this date range [total amount win / total amount lost]
* **% win/loss**: [total number of win / total number of loss]   [% win / % loss]
* **Avg win** / loss: [Avg win / Avg loss]

[![](https://c.mql5.com/18/194/1__7.png)](https://c.mql5.com/18/194/1__6.png "https://c.mql5.com/18/92/1__2.png")
