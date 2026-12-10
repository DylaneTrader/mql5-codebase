# BTF_BB

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2019-01-02T14:42Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23311
- **Fichiers** : `BTF_BB.mq5`

> The Bigger Time Frame Bollinger Bands indicator

## Description

Bigger Time Frame Bollinger Bands displays Bolinger Bands indicator data of a higher timeframe on the current one.

The indicator has nine adjustable parameters:

* **BB period** - Bollinger Bands calculation period
* **BB deviation** - Bollinger Bands deviation value
* **BB applied price** - Bollinger Bands calculation price
* **BB timeframe** - displayed Bollinger Bands timeframe
* **Drawing mode** - indicator drawing type

+ **Steps** - as a ladder
+ **Slope** - inclined lines connecting two neighboring bars of the calculation timeframe

* **Show middle lines** - show the Bollinger Bands middle line (Yes/No)
* **Show alerts** - whether to enable alerts (Yes/No)
* **Send mails** - whether to notify by email (Yes/No)
* **Send push-notifications** - whether to send push notifications (Yes/No)

*Signals are generated when the current Close price moves beyond the upper and lower Bollinger Bands*

![](https://c.mql5.com/18/290/BTF_BB_step__1.png)

Fig.1. Bigger Time Frame Bollinger Bands, H4 data on the H1 chart, Drawing mode = Steps

![](https://c.mql5.com/18/290/BTF_BB_slope__1.png)

Fig.2. Bigger Time Frame Bollinger Bands, H4 data on the H1 chart, Drawing mode = Slope

![](https://c.mql5.com/18/290/BTF_BB_stepH8__1.png)

Fig.3. Bigger Time Frame Bollinger Bands, H8 data on the H1 chart, Drawing mode = Steps

![](https://c.mql5.com/18/290/BTF_BB_slopeH8__1.png)

Fig.4. Bigger Time Frame Bollinger Bands, H8 data on the H1 chart, Drawing mode = Slope
