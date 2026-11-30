# Larry Williams XGBoost Onnx

- **Catégorie** : Experts
- **Auteur** : [Taufiqurrachman Assauqi](https://www.mql5.com/en/users/zvickyhac)
- **Publié** : 2026-01-20T00:44Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/68424
- **Fichiers** : `larry_williams_onnx.mq5`

> adoption of Larry William's method using AI Time-Series XGBoost

## Description

**Backtest XAUUSD Time Frame H4 Date Range 24/01/2020 - 03/12/2025**

[![XAUUSD TimeFrame H4](https://c.mql5.com/18/175/screenshoot__1.jpg "XAUUSD TimeFrame H4")](https://c.mql5.com/18/175/screenshoot.jpg "https://c.mql5.com/18/175/screenshoot.jpg")

## 

---

## 📋 User Manual: Larry Williams AI-Filtered EA

This Expert Advisor (EA) combines the classical **Larry Williams Outside Bar** strategy with an **Artificial Intelligence (ONNX)** filter. It uses mechanical price action to find setups and AI to predict the probability of a successful trade.

### 1. File Preparation (Crucial)

For the EA to initialize correctly, you must place your pre-trained machine learning model in the correct directory:

* **Filename:**  larry\_model.onnx  (or the name specified in the inputs).
* **Path:**  MQL5 > Files > larry\_model.onnx
* **Requirement:** The EA will fail to start ( INIT\_FAILED ) if the file is missing from this folder.

  

### 2. Input Parameters

| Parameter | Description |
| --- | --- |
| **InpMagic** | Unique ID for the EA to manage its own trades without interfering with others. |
| **InpLotSize** | The volume of the position to be opened (e.g., 0.5 lots). |
| **InpRR** | **Risk/Reward Ratio**. If set to 1.5, the Take Profit will be 1.5x the distance of the Stop Loss. |
| **InpModelName** | The exact name of your ONNX file in the Files folder. |
| **InpThreshold** | **AI Confidence level (0.0 to 1.0)**. The EA will only trade if the AI probability is higher than this value (e.g., 0.6 = 60%). |
| **InpAtrPeriod** | Period for the Average True Range (ATR) used as one of the AI data features. |

### 3. Trading Logic & Strategy

#### **Phase 1: Mechanical Detection**

At the opening of every new bar, the EA checks for an **Outside Bar** (the current candle's High is higher than the previous, and the Low is lower than the previous).

* **Bullish Signal:** Price closes above the previous bar's High.
* **Bearish Signal:** Price closes below the previous bar's Low.

#### **Phase 2: AI Validation**

If an Outside Bar is detected, the EA extracts **10 Data Features** (Body size, Relative Range, ATR, Volume change, Day of the week, Hour, etc.) and sends them to the larry\_model.onnx model.

* The EA executes a **BUY** if the AI probability for Class 1 (Buy) > InpThreshold .
* The EA executes a **SELL** if the AI probability for Class 2 (Sell) > InpThreshold .

#### **Phase 3: Trade Management**

* **Stop Loss (SL):** Placed at the Low (for Buy) or High (for Sell) of the signal candle.
* **Take Profit (TP):** Calculated automatically based on the InpRR ratio.
* **Frequency:** The EA only allows **one open position at a time**.

### 4. Technical Requirements for the ONNX Model

If you are training the model in Python (Scikit-Learn, PyTorch, etc.), ensure the output matches the EA requirements:

1. **Input Shape:** {1, 10} (10 features).
2. **Output Node 0:** Predicted Label (Long).
3. **Output Node 1:** Probabilities (Float array of 3 classes: [Neutral, Buy, Sell]).
4. **Feature Order:** The data must be fed in the exact order defined in the CalculateFeatures function (Body Size, Rel Range, Bull/Bear flag, ATR, Rel ATR, Day, Hour, Vol Change, Prev Direction).

### 5. How to Deploy & Training self

1. unzip larry\_william.zip
2. run command pip install -r requirements.txt
3. open metatrader 5 first
4. run python download\_csv\_metatrader5.py
5. run python train\_larry\_williams.py
6. run python convert\_onnx\_larry.py
