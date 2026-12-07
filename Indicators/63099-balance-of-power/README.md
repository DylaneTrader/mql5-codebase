# Balance Of Power

- **Catégorie** : Indicators
- **Auteur** : [HENRIQUE ARAUJO](https://www.mql5.com/en/users/araujo_br)
- **Publié** : 2025-09-27T12:54Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/63099
- **Fichiers** : `Balance_Of_Power.mq5`

> The Balance of Power (BOP) is an indicator originally developed by Igor Livshin in 2001 to measure the balance of power between buyers and sellers during each candle.

## Description

The **Balance of Power (BOP)** is an indicator originally developed by Igor Livshin in 2001 to measure the balance of power between buyers and sellers during each candle.  
 In this version, we've used a **Simple Moving Average (SMA)** to smooth out the calculation, reducing noise and making it clearer to read.

[![](https://c.mql5.com/18/167/Captura_de_tela_2025-08-27_143329__1.png)](https://c.mql5.com/18/167/Captura_de_tela_2025-08-27_143329.png "https://c.mql5.com/18/167/Captura_de_tela_2025-08-27_143329.png") [![](https://c.mql5.com/18/167/3547313764766__1.png)](https://c.mql5.com/18/167/3547313764766.png "https://c.mql5.com/18/167/3547313764766.png")

This indicator visually shows **who is in control of the market**:

* **Buyers (bulls)**, when the close is close to the high;
* **Sellers (bears)**, when the close is close to the low.

The basis of the calculation is:

**BOP = (Close - Open) / (High - Low)**

**BOP > 0** - buyer dominance  
 **BOP < 0** - seller dominance  
 **BOP ≈ 0** - balance or indecision  
 **Extreme zones (e.g. ±0.2)** - can indicate situations of exaggerated strength that tend towards correction
