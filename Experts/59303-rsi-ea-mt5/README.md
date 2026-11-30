# RSI Ea MT5

- **Catégorie** : Experts
- **Auteur** : [Duy Van Nguy](https://www.mql5.com/en/users/wazatrader)
- **Publié** : 2025-05-12T08:11Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/59303
- **Fichiers** : `RSI_EA.mq5`

> Rsi Ea using RSI signals with ATR volatility-based stops, automatic position sizing, scale-out feature, and trading session filter

## Description

## 

### 

## 

**Trading Strategy:**

* RSI-based mean reversion strategy
* Configurable overbought (default 80) and oversold (default 20) thresholds
* Automatic signal detection on RSI crossing threshold levels
* Exits positions when opposite signal appears

**Risk Management:**

* Fixed or percentage-based position sizing
* Risk calculation based on Balance, Equity, or Free Margin
* Configurable lot size limits (min/max)
* Maximum concurrent positions control

**Stop Loss & Take Profit:**

* Fixed SL/TP in points
* Dynamic SL/TP based on ATR volatility
* Adjustable volatility multipliers for SL and TP
* Optional disable (set to 0)  
    
   [![](https://c.mql5.com/18/170/3143113436967__1.png)](https://c.mql5.com/18/170/3143113436967.png "https://c.mql5.com/18/170/3143113436967.png")

**Advanced Features:**

* **Scale-Out**: Partial profit taking at configurable volatility levels
* **Session Filter**: Trade only during specified hours (broker time)
* **Volatility-based sizing**: ATR-based dynamic position management
* Slippage and spread control

**Configuration:**

* Magic number for multi-EA compatibility
* Custom trade comments
* Fully optimizable parameters
* Built-in optimization score (Profit/Drawdown ratio)
