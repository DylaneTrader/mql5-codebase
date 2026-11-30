# Sniper Gold Hybrid Recovery EA

- **Catégorie** : Experts
- **Auteur** : [Waseem Shahrukh](https://www.mql5.com/en/users/shahrukhktk)
- **Publié** : 2026-08-26T18:08Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/76605
- **Fichiers** : `Sniper_Gold_Hybrid_Recovery_EA.mq5`

> XAUUSD M15 basket recovery EA with adaptive ATR spacing, LL/LH structure validation, dynamic RSI gating, crash detection, news filter, and smart trade trimming.

## Description

The EA uses RSI filtering, ATR based recovery spacing, market structure checks, basket level profit management, crash pause protection, and optional news filtering. It is designed to manage recovery entries with configurable risk controls and dashboard monitoring.

Main features:

1. Fixed lot or balance based compounding lot calculation
2. ATR based adaptive recovery distance
3. RSI entry filter with normal, high ATR, and extreme ATR modes
4. Structure checks using LL/LH and support conditions
5. Basket profit target and recovery basket trailing
6. Smart trimming option for basket management
7. Spread, slippage, equity loss, and crash movement protections
8. News filter using MQL5 calendar, CSV file, or both
9. On chart dashboard with current recovery and status information
10. Fully configurable inputs including magic number, lot settings, ATR/RSI settings, recovery distance, target profit, trailing, news filter, and dashboard position

![](https://c.mql5.com/18/183/Sniper_Gold_Hybrid_Recovery_EA_CodeBase_750x422.png)

Recommended chart:  
XAUUSD, M15

Important note:  
This EA is provided as trading software. It does not guarantee profit, win rate, drawdown level, or account growth. Always test in Strategy Tester and on a demo account before using it on a live account.
