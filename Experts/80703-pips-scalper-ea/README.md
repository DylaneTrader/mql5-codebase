# Pips Scalper EA

- **Catégorie** : Experts
- **Auteur** : [Deepak](https://www.mql5.com/en/users/deepak89kumar)
- **Publié** : 2026-12-07T16:58Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/80703
- **Fichiers** : `Pip_Scalper_EA_Ready.mq5`

> Pips Scalper EA is a price-action breakout and Stop-and-Reverse (SAR) scalping Expert Advisor for MetaTrader 5. Instead of relying on lagging indicators, it places symmetrical BuyStop and SellStop orders around the current price and manages exits and reversals dynamically in USD. Once an order triggers and floating profit reaches the specified USD trigger, the EA automatically trails the opposite pending stop order behind price using a real-time USD-to-price conversion based on symbol tick value and lot size. If the market reverses and activates the trailing stop order, the older position closes automatically on the next tickcompleting a seamless reversal cycle. Ideal for XAUUSD, indices, and major forex pairs.

## Description

### [Pips Scalper EA](https://c.mql5.com/18/563/Pip_Scalper_EA__1.png "https://c.mql5.com/18/563/Pip_Scalper_EA__1.png")

### Pips Scalper EA — USD-Based Trailing Breakout & Stop-and-Reverse Expert Advisor

**Pips Scalper EA** is a lightweight, price-action breakout and **Stop-and-Reverse (SAR)** scalping Expert Advisor for MetaTrader 5. Rather than relying on lagging technical indicators or standard position stop-loss modifications, the EA manages market entries, profit protection, and trend reversals using symmetrical pending stop orders ( BuyStop and SellStop ) combined with a dynamic **USD-denominated trailing mechanism**.

  

The EA automatically converts your desired dollar profit trigger and trailing distance into exact price gaps based on the active symbol's tick size, tick value, and lot volume—making risk and profit targets intuitive across different instruments.

### How It Works

1. **Initial Breakout Bracket** When there are no active positions or pending orders for the current symbol and Magic Number, the EA places two pending stop orders simultaneously:

   * **BuyStop:** Placed above the current Ask price ( Ask + InpInitialDistancePrice ).
   * **SellStop:** Placed below the current Bid price ( Bid - InpInitialDistancePrice ).
2. **Order Activation & Continuous Protection**

   * When price breaks out and triggers one of the pending orders (for example, a BUY position opens), any duplicate same-direction stop order is removed.
   * The opposite pending order ( SellStop ) remains active on the chart, acting simultaneously as a protective exit and a reverse entry trigger.
   * **Auto-Restoration:** If the opposite pending stop order is missing at any point, the EA automatically restores it—either at the initial price distance (before the profit trigger is reached) or at the trailing USD distance (after the profit trigger is active).
3. **USD-Based Pending Order Trailing**

   * The EA continuously monitors the floating profit (in account currency/USD) of the active position.
   * Once floating profit reaches or exceeds **InpProfitTriggerUSD** , the EA calculates the exact price equivalent of **InpTrailDistanceUSD**  using SYMBOL\_TRADE\_TICK\_SIZE , SYMBOL\_TRADE\_TICK\_VALUE , and InpLotSize .
   * **For a BUY position:** The pending SellStop order trails upward below the current Bid ( Bid - TrailGap ), locking in unrealized gains without ever moving backward.
   * **For a SELL position:** The pending BuyStop order trails downward above the current Ask ( Ask + TrailGap ), locking in unrealized gains without ever moving backward.
4. **Automated Stop-and-Reverse (SAR)**

   * When the market reverses and hits the trailing opposite pending stop order, a new position opens in the opposite direction.
   * On the very next tick, the built-in ManageReversals() routine detects both active positions for the symbol and Magic Number, identifies the older position by open time, and closes it automatically—completing a seamless reversal cycle.

### Key Features

* **USD-Based Profit Trigger & Trailing:** Set profit thresholds and trailing distances directly in USD rather than manually calculating points or ticks.
* **Pending-Order Trailing Architecture:** Trails the opposite stop order to function as both a trailing stop-loss and an instant reversal entry.
* **Self-Healing Order Management:** Automatically recreates missing opposite stop orders so the active position is never left unprotected.
* **Clean, Low-Latency Execution:** Built with the standard MQL5 CTrade library with zero heavy indicator buffers, ensuring fast tick-by-tick execution.
* **Multi-Chart Ready:** Uses a configurable InpMagicNumber so it can run independently alongside other EAs or across multiple charts.

[![Pips Scalper EA Input](https://c.mql5.com/18/563/Pip_Scalper_EA_Input__2.png "Pips Scalper EA Input")](https://c.mql5.com/18/563/Pip_Scalper_EA_Input__1.png "https://c.mql5.com/18/563/Pip_Scalper_EA_Input__1.png")

### Input Parameters

| **Parameter** | **Default Value** | **Description** |
| --- | --- | --- |
| **InpLotSize** | 0.01 | Fixed trade volume (in lots) used for all pending stop orders. |
| **InpInitialDistancePrice** | 1.0 | Distance in **absolute price units** from the current Ask/Bid to place initial BuyStop and SellStop orders. |
| **InpProfitTriggerUSD** | 1.0 | Floating profit threshold (in USD) required before trailing begins. |
| **InpTrailDistanceUSD** | 0.50 | Trailing distance (in USD) maintained behind the current Bid/Ask once the profit trigger is reached. |
| **InpMagicNumber** | 112233 | Unique identifier used to isolate and manage trades opened by this EA. |

### Important Setup & Usage Notes

* **Adjusting InpInitialDistancePrice per Symbol:** Because InpInitialDistancePrice is measured in **absolute price units** rather than points:

  + A default value of 1.0 represents a $1.00 move on **Gold (XAUUSD)** or **Indices**.
  + For standard 5-digit **Forex pairs** (such as EURUSD or GBPUSD), adjust this parameter to an appropriate price gap (for example, 0.0010 for 10 pips or 0.0015 for 15 pips).
* **Account Mode (Hedging Recommended):** During a reversal, the opposite stop order triggers before the older position is closed by ManageReversals() . A **Hedging** account mode is recommended for smooth execution.
* **Broker StopLevel & Spread:** Ensure that InpInitialDistancePrice and the price equivalent of InpTrailDistanceUSD are greater than your broker's minimum Stops Level and current spread to prevent order modification errors ( ERR\_TRADE\_INVALID\_STOPS ).
* **Risk Disclaimer:** Always test the Expert Advisor on a **Demo Account** first to verify symbol tick values, spread behavior, and broker execution conditions before deploying on a live account.
