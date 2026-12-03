# RSI and Bollinger Bands

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2017-05-29T16:13Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/18255
- **Fichiers** : `RSI_and_Bollinger_Bands.mq5`

> A trading strategy based on RSI and Bollinger Bands.

## Description

**Author of the idea** — [Anton](/en/users/bfe2006 "Anton (bfe2006)"), **author of the MQL5 code** — [barabashkakvn](/en/users/barabashkakvn).

A trading strategy based on RSI and Bollinger Bands. Bollinger Bands is calculated using the RSI indicator handle. Trailing stop is determined using the SAR indicator (Parabolic SAR).

1. RSI breaks the upper Bollinger Band.
2. The price must be below the fractal level.
3. A buy signal is generated when the price breaks through the fractal level.
4. A position is trailed based on Parabolic values.
5. Canceling a deal — if an order has not yet triggered, and RSI moved below the level of 30, a buy order should be deleted.
