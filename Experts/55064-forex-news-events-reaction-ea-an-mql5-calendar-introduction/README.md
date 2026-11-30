# Forex news events reaction EA: An mql5 calendar introduction.

- **Catégorie** : Experts
- **Auteur** : [Peter Mueller](https://www.mql5.com/en/users/mullerp04)
- **Publié** : 2025-01-21T15:30Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/55064
- **Fichiers** : `FetchNews.mq5`

> An MQL5 Expert Advisor that reacts to high-impact forex news events using the MQL5 Calendar. It identifies news related to inflation (CPI/PPI) and interest rate decisions, placing breakout trades with pending orders. Ideal for traders looking to automate news-based strategies. (This is just a starting point)

## Description

This Expert Advisor (EA) demonstrates how to use the MQL5 Calendar to create an automated trading system that reacts to high-impact forex news events. The main goal of this code is educational: to teach traders and developers how to interact with the MQL5 Calendar to identify and trade around significant economic news releases, such as inflation data (CPI/PPI) or interest rate decisions.  
The EA uses the MQL5 Calendar functions to identify upcoming news events relevant to the symbol being traded. If a high-impact event is detected for the base or quote currency, the EA implements a breakout trading strategy by placing pending orders (Buy Stop and Sell Stop) above and below the current price. This approach aims to capture price movements driven by volatility from news releases.    
   
  
 The EA provides several customizable inputs to adjust its behavior:  

1. Type: The user can select whether the EA should operate in trading mode, or alerts should be sent instead whenever a high impact news event is in the near future.

2. Magic: Specifies the Magic number of the orders, if trading mode is selected.
3. TPPoints: Take Profit points, only relevant if trading mode is selected.
4. SLPoints: Stop Loss points, only relevant if trading mode is selected.
5. Volume: The Volume used for the pending orders, only relevant if trading mode is selected.

If you'd like to understand the code or the news in general and want to better understand how the calendar is structured in mql5, make sure to watch the youtube video I've made about it:
