# Moving Average with alerts on price crossovers

- **Catégorie** : Indicators
- **Auteur** : [Conor Mcnamara](https://www.mql5.com/en/users/phade)
- **Publié** : 2023-07-30T15:19Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/45552
- **Fichiers** : `MACrossAlerter.mq5`, `MACrossAlerterV2.mq5`

> I wanted to build a moving average which would create an alert when the price moves over the line by a user defined amount of points. It creates both bullish and bearish signals depending on the direction of market price moving through the MA. It is designed for slow length moving averages (default is 200-day MA). EDIT: I now added a second version of the indicator which uses Arrow buffers instead of ObjectCreate.

## Description

My goal was to make an indicator that triggers signals when the market price cuts the moving average.

The moving average period length can be user defined (default is 200 length). The amount of points of price movement above and below the MA to be considered a signal; is also user defined in the inputs.

If shorter timeframes are used such as the 2 minute or 5 minute TF, the points number needs to be low (roughly 15 - 20) as price is moving by less points on these timeframes.

If the 1 hour timeframe or higher is used, a points number of 80 or higher should be used to smooth out the signals.

The signals are in essence based on price moving above or below the line, and the purpose of the indicator is to catch such events sooner rather than later.

![](https://c.mql5.com/18/195/5416973991035__1.png)

### Indicator Inputs Explained

| Input | Description |
| --- | --- |
| Moving Average Length | The period length of the moving average line. |
| Audio Alert Sample | The user defined name of the audio sample which should match the name of the actual audio sample (must be placed in data\_folder/MQL5/Files) |
| Enable Audio Alerts | Set to true or false depending on whether the indicator should trigger audio alerts |
| Amount of Points on MA Crossover | This is the user defined amount of points of price movement that should trigger signals for the bars moving over the MA |
