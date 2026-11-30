# TardioBot

- **Catégorie** : Experts
- **Auteur** : [Lupus Materia](https://www.mql5.com/en/users/princethe)
- **Publié** : 2025-08-20T15:51Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/62857
- **Fichiers** : `TardioBot_V1_05.mq5`

> TardioBot V1.05, named after of a historical figure Giuseppe Tardio, is an Expert Advisor designed for MetaTrader 5 that employs a triangular arbitrage strategy.

## Description

EA Overview

TardioBot V1.05, named after a defiant historical figure, Giuseppe Tardio, is an Expert Advisor designed for MetaTrader 5 that employs a triangular arbitrage strategy. This EA identifies and capitalizes on price discrepancies among three currency pairs to facilitate profitable trading. It continuously monitors bid and ask prices, computes arbitrage ratios, and executes simultaneous trades when opportunities surpass predetermined thresholds, while also considering spreads and commissions.

The functionality of TardioBot includes support for six predefined arbitrage trios, such as EUR/USD, GBP/USD, and EUR/GBP. It dynamically updates price data with precision tailored to each symbol, validates lot sizes across all symbols in the trio, and accounts for individual commissions and spread costs. Additionally, the EA is programmed to close stale trades after a user-defined period, log arbitrage opportunities and trade details to a file, and implement safety checks for equity, margin, and extreme ratios. The supported arbitrage trios encompass combinations like EUR/USD, GBP/USD, and EUR/GBP, as well as GBP/USD, USD/JPY, and GBP/JPY, among others, ensuring a robust framework for effective trading strategies.

  
**Please be aware: This EA is not designed for live trading. Increasing lot sizes could eventually lead to a complete loss of your balance. It is intended for demo and strategy testing only. The code requires significant updates before it is suitable for live trading. Consider it a work in progress and feel free to make improvements.**
