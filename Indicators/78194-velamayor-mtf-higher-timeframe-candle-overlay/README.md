# VelaMayor MTF - Higher Timeframe Candle Overlay

- **Catégorie** : Indicators
- **Auteur** : [Juan Luis De Frutos Blanco](https://www.mql5.com/en/users/febrero59)
- **Publié** : 2026-10-09T06:36Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/78194
- **Fichiers** : `VelaMayor.mq5`

> Overlay higher timeframe candles directly onto your lower timeframe charts with customizable body fills, independent borders, and precise wicks. Effortlessly spot macro bias, session openings, and liquidity ranges without switching screens. Ultra-lightweight engine featuring separated box bounds and rock-solid chart change auto-recovery.

## Description

[![Vela type 1 ](https://c.mql5.com/18/559/Vela1__1.jpg "Vela type 1 ")](https://c.mql5.com/18/559/Vela1.jpg "https://c.mql5.com/18/559/Vela1.jpg")

**VelaMayor MTF** is a powerful multi-timeframe visualization indicator for MetaTrader 5, engineered for traders practicing Multi-Timeframe Analysis, Smart Money Concepts (SMC), Price Action, and ICT strategies.

Instead of flipping between multiple charts, **VelaMayor** projects the last **X candles of any higher timeframe** (e.g. H1, H4, D1) directly onto your execution timeframe (e.g. M1, M5, M15).

[![Vela type 2](https://c.mql5.com/18/559/Vela2__1.jpg "Vela type 2")](https://c.mql5.com/18/559/Vela2.jpg "https://c.mql5.com/18/559/Vela2.jpg")

1. **Dual-Layer Rendering (Independent Borders & Fills)**: Choose separate colors for candle bodies and candle outlines for maximum contrast on both light and dark chart themes.
2. **True Period Separation ( Separate Boxes )**: Unlike typical indicators that stretch full-interval blocks across the screen, VelaMayor bounds the box strictly to the inner candles formed within that timeframe, leaving natural breathing space between periods.
3. **Centered High/Low Wicks**: Cleanly detached upper and lower wicks that respect body boundaries and keep chart readability crisp.
4. **Zero-Lag Real-Time Candle 0**: Live bar updating tick by tick with instant price expansion.
5. **Timeframe Change Auto-Recovery**: Built-in background timer and chart-event listeners ensure all boxes and wicks reappear reliably whenever you switch timeframes or reconnect.
6. **Optional Features**: Full High-to-Low range envelope and floating info labels with OHLC values and point ranges.

 [![Vela type 3](https://c.mql5.com/18/559/Vela3__1.jpg "Vela type 3")](https://c.mql5.com/18/559/Vela3.jpg "https://c.mql5.com/18/559/Vela3.jpg")
