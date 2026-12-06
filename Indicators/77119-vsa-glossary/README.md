# VSA Glossary

- **Catégorie** : Indicators
- **Auteur** : [Asma Batool](https://www.mql5.com/en/users/asma381)
- **Publié** : 2026-09-08T08:55Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/77119
- **Fichiers** : `vsa_candels.mq5`, `VSA_Glossary.mq5`

> Built on Wyckoff Volume Spread Analysis (VSA) principles, it decodes smart money accumulation, distribution, absorption, and trend direction with zero repainting and a strict 2,000-bar performance limit.

## Description

![vsa](https://c.mql5.com/18/184/EURUSDM5.png "vsa")

Key Features1. Main Chart Window (VSA\_Candles.mq5)

* Native Candlestick Color Coding: Direct bar coloring on the main chart based on institutional volume confirmation:

  + Green (SOS): Confirmed Sign of Strength (e.g., Down Thrust / Spring, Selling Climax, Bag Holder, No Supply).
  + Red (SOW): Confirmed Sign of Weakness (e.g., Up Thrust, Buying Climax, Bag Seller, No Demand).
  + Blue (Neutral): Dojis and Spinning Tops showing equilibrium / consolidation.
  + Yellow (Pure Shapes): Classic price action patterns without volume extremes.
* VSA SAR-Style Dynamic Trend Dots: Trailing stop/trend dots that trail like a Parabolic SAR but dynamically flip, tighten, or accelerate based on institutional buying and selling exhaustion.
* Hover Tooltips (Closed Bars Only): Hovering over any signal label displays institutional context (bar time, exact volume vs. MA multiplier, spread, and expected market reaction).
* Left-Side Tower Glossary: A vertical on-chart HUD displaying every pattern's short and full name.

2. Sub window Display (VSA\_Glossary.mq5)

* Dual-Direction Layout:

  + Volume Bars: Color-graded columns rising upward from zero with dark blue High-to-Ultra background fill clouds.
  + Spread Bars: Inverted range lines projecting downward from zero with light ice-blue fill clouds, auto-scaled to volume.
* Baseline Signal Dots: Visual markers plotted along the zero line to indicate signal types at a glance.
* Live Bar Forecaster Badges: Dynamic teal pill tags anchored ~1 inch from the live candle displaying elapsed bar time percentage and projected volume/spread vs. the active Moving Average.
